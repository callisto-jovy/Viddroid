import 'dart:async';
import 'dart:convert';
import 'dart:isolate';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:dart_eval/dart_eval.dart';
import 'package:dart_eval/dart_eval_bridge.dart';
import 'package:dart_eval/stdlib/core.dart' show $Future, $Object, $String;
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html;
import 'package:viddroid/constants.dart';

class ScriptException implements Exception {
  final String message;

  const ScriptException(this.message);

  @override
  String toString() => message;
}

/// Answers a request of the script, [args] and the result are JSON values.
typedef ScriptRequestHandler = Future<Object?> Function(
    String method, List<dynamic> args);

/// The files of this app which are compiled together with every script, as
/// paths inside of lib/. They are bundled as assets, see pubspec.yaml.
const List<String> scriptApiFiles = [
  'scripting/api.dart',
  'scripting/codec.dart',
  'provider/provider.dart',
  'extractor/extractor.dart',
  'util/capsules/fetch.dart',
  'util/capsules/link.dart',
  'util/capsules/media.dart',
  'util/capsules/search.dart',
  'util/capsules/subtitle.dart',
];

const String _apiLibrary = 'package:viddroid/scripting/api.dart';
const String _scriptLibrary = 'package:script/main.dart';

/// Everything a script may import. dart_eval leaves parts of dart:io (such as
/// the environment variables) and dart:isolate open without any permission, so
/// they must be out of reach.
const Set<String> _allowedImports = {
  'dart:async',
  'dart:collection',
  'dart:convert',
  'dart:core',
  'dart:math',
  'dart:typed_data',
  _apiLibrary,
};

/// Runs one script in an isolate of its own, so that a script which never
/// returns can be killed and does not block the app.
class ScriptRunner {
  final String _script;
  final Map<String, String> _apiSources;
  final ScriptRequestHandler _onRequest;

  /// How long the script may compute without a sign of life. Time spent
  /// waiting for the app, i.e. for the network, does not count.
  final Duration silenceLimit;

  /// Bounds scripts which call each other or yield links forever.
  static const int _maxCalls = 64;
  static const int _maxMessagesPerCall = 5000;

  final Map<int, StreamController<dynamic>> _calls = {};
  final Map<int, int> _messages = {};
  int _nextCall = 0;
  int _openRequests = 0;

  /// Non-null while an isolate exists. A killed isolate leaves null behind and
  /// the next call starts a new one.
  _Worker? _worker;
  Timer? _watchdog;

  /// [apiSources] maps [scriptApiFiles] to their content.
  ScriptRunner(this._script, this._apiSources, this._onRequest,
      {this.silenceLimit = const Duration(seconds: 30)});

  /// Runs a method of the script, see `invokeScript` in api.dart.
  Stream<dynamic> call(String method, [List<Object?> args = const []]) {
    final int id = _nextCall++;
    late final StreamController<dynamic> controller;
    controller = StreamController<dynamic>(onListen: () {
      if (_calls.length >= _maxCalls) {
        controller.addError(
            const ScriptException('The script has too many unfinished calls'));
        controller.close();
        return;
      }
      _calls[id] = controller;
      _messages[id] = 0;
      final _Worker worker = _worker ??= _start();
      worker.send(['call', id, method, jsonEncode(args)]);
      _feedWatchdog();
    }, onCancel: () {
      if (_calls.containsKey(id)) {
        _forget(id);
        _worker?.send(['cancel', id]);
      }
    });
    return controller.stream;
  }

  /// Stops the script and fails its unfinished calls with [reason].
  void kill([String reason = 'The script was stopped']) {
    _worker?.kill();
    _worker = null;
    _openRequests = 0;
    final List<StreamController<dynamic>> calls = _calls.values.toList();
    _calls.clear();
    _messages.clear();
    _feedWatchdog();
    for (final StreamController<dynamic> call in calls) {
      call.addError(ScriptException(reason));
      call.close();
    }
  }

  _Worker _start() {
    final _Worker worker = _Worker();
    worker.start(_script, _apiSources, (message) {
      if (identical(worker, _worker)) _onMessage(worker, message);
    });
    return worker;
  }

  void _forget(int id) {
    _calls.remove(id);
    _messages.remove(id);
    _feedWatchdog();
  }

  void _feedWatchdog() {
    _watchdog?.cancel();
    _watchdog = _calls.isEmpty || _openRequests > 0
        ? null
        : Timer(
            silenceLimit,
            () => kill('The script did not respond for '
                '${silenceLimit.inSeconds} seconds'));
  }

  void _onMessage(_Worker worker, List<Object?> message) {
    final Object? type = message[0];
    if (type == 'failed') {
      kill(message[1] as String);
      return;
    }
    // Such as a failed future that the script did not await.
    if (type == 'uncaught') {
      logger.w('Uncaught error in a script: ${message[1]}');
      return;
    }

    final int id = message[1] as int;
    final StreamController<dynamic>? call = _calls[id];
    if (type == 'request') {
      _answer(worker, id, message[2] as String, message[3] as String);
    } else if (call != null) {
      if (type == 'event') {
        call.add(jsonDecode(message[2] as String));
      } else if (type == 'error') {
        call.addError(ScriptException(message[2] as String));
      } else if (type == 'done') {
        _forget(id);
        call.close();
        return;
      }
    }

    // Requests do not belong to a call, so all of them are charged.
    for (final int key in _messages.keys.toList()) {
      if (type == 'request' || key == id) {
        _messages[key] = _messages[key]! + 1;
        if (_messages[key]! > _maxMessagesPerCall) {
          kill('The script sent too many results or requests');
          return;
        }
      }
    }
    _feedWatchdog();
  }

  Future<void> _answer(
      _Worker worker, int id, String method, String args) async {
    _openRequests++;
    List<Object?> reply;
    try {
      final Object? result =
          await _onRequest(method, jsonDecode(args) as List<dynamic>);
      reply = ['reply', id, jsonEncode(result), null];
    } catch (e) {
      reply = ['reply', id, null, e.toString()];
    }
    // The isolate which asked may have been killed in the meantime.
    if (identical(worker, _worker)) {
      _openRequests--;
      worker.send(reply);
      _feedWatchdog();
    }
  }
}

/// The app's side of the isolate. Messages are queued until it is ready.
class _Worker {
  final ReceivePort _port = ReceivePort();
  final List<List<Object?>> _queue = [];
  Isolate? _isolate;
  SendPort? _sendPort;
  bool _killed = false;

  Future<void> start(String script, Map<String, String> apiSources,
      void Function(List<Object?> message) onMessage) async {
    _port.listen((message) {
      if (message is SendPort) {
        _sendPort = message;
        _queue.forEach(message.send);
        _queue.clear();
      } else if (message == null) {
        onMessage(['failed', 'The script exited unexpectedly']);
      } else {
        onMessage(message as List<Object?>);
      }
    });
    try {
      final Isolate isolate = await Isolate.spawn(
          _runIsolate, [_port.sendPort, script, apiSources],
          onExit: _port.sendPort, debugName: 'script');
      _isolate = isolate;
      if (_killed) isolate.kill(priority: Isolate.immediate);
    } catch (e) {
      onMessage(['failed', e.toString()]);
    }
  }

  void send(List<Object?> message) {
    final SendPort? sendPort = _sendPort;
    sendPort == null ? _queue.add(message) : sendPort.send(message);
  }

  void kill() {
    _killed = true;
    _isolate?.kill(priority: Isolate.immediate);
    _port.close();
  }
}

/// Throws if [script] refers to any library outside of [_allowedImports].
void _checkImports(String script) {
  final CompilationUnit unit =
      parseString(content: script, throwIfDiagnostics: false).unit;
  for (final Directive directive in unit.directives) {
    if (directive is LibraryDirective) continue;
    if (directive is NamespaceDirective &&
        directive.configurations.isEmpty &&
        _allowedImports.contains(directive.uri.stringValue)) {
      continue;
    }
    throw ScriptException('Scripts must not use: $directive');
  }
}

/// dart_eval boxes some of the values which leave a script.
Object? _unbox(Object? value) => value is $Value ? value.$reified : value;

/// Entry point of the isolate.
void _runIsolate(List<Object?> init) => runZonedGuarded(() => _runScript(init),
    (e, _) => (init[0] as SendPort).send(['uncaught', _unbox(e).toString()]));

void _runScript(List<Object?> init) {
  final SendPort app = init[0] as SendPort;
  final ReceivePort port = ReceivePort();
  final Map<int, Completer<$Value?>> requests = {};
  final Map<int, StreamSubscription<dynamic>> calls = {};
  int nextRequest = 0;

  final Runtime runtime;
  final Object? script;
  try {
    _checkImports(init[1] as String);
    final Compiler compiler = Compiler()..entrypoints.add(_apiLibrary);
    // No permissions are granted.
    runtime = Runtime.ofProgram(compiler.compile({
      'viddroid': {
        for (final MapEntry<String, String> file
            in (init[2] as Map<String, String>).entries)
          // The app's language version, dart_eval would use the latest one.
          file.key: '// @dart=2.17\n${file.value}'
      },
      'script': {'main.dart': init[1] as String},
    }));
    runtime.addTypeAutowrapper(
        (value) => value is dom.Element ? $Object(value) : null);
    runtime.executeLib(_apiLibrary, 'connectHost', arguments: {
      'request': (String method, String args) {
        final int id = nextRequest++;
        app.send(['request', id, method, args]);
        return $Future.wrap((requests[id] = Completer()).future);
      },
      'html': _html,
    });
    script = runtime.executeLib(_scriptLibrary, 'create');
  } catch (e) {
    app.send(['failed', _unbox(e).toString()]);
    // The port is never opened, so the isolate ends here.
    port.close();
    return;
  }

  port.listen((message) {
    final List<Object?> parts = message as List<Object?>;
    final int id = parts[1] as int;
    if (parts[0] == 'reply') {
      final Completer<$Value?> request = requests.remove(id)!;
      parts[3] == null
          ? request.complete($String(parts[2] as String))
          : request.completeError(ScriptException(parts[3] as String));
    } else if (parts[0] == 'cancel') {
      calls.remove(id)?.cancel();
    } else {
      final Stream<dynamic> results = runtime.executeLib(
          _apiLibrary, 'invokeScript', arguments: {
        'script': script,
        'method': parts[2],
        'args': parts[3]
      }) as Stream<dynamic>;
      calls[id] = results.listen(
          (result) => app.send(['event', id, _unbox(result)]),
          onError: (Object e) => app.send(['error', id, _unbox(e).toString()]),
          onDone: () {
            calls.remove(id);
            app.send(['done', id]);
          });
    }
  });
  app.send(port.sendPort);
}

/// The HTML functions of api.dart, which run in the script's isolate.
Object? _html(String operation, Object node, String? selector) {
  if (operation == 'parse') {
    return html.parse(node as String).documentElement;
  }
  final dom.Element element = node as dom.Element;
  switch (operation) {
    case 'querySelector':
      return element.querySelector(selector!);
    case 'querySelectorAll':
      return element.querySelectorAll(selector!);
    case 'children':
      return element.children.toList();
    case 'attributes':
      return {
        for (final MapEntry<Object, String> attribute
            in element.attributes.entries)
          attribute.key.toString(): attribute.value
      };
    case 'text':
      return element.text;
    case 'innerHtml':
      return element.innerHtml;
    case 'outerHtml':
      return element.outerHtml;
  }
  throw ArgumentError.value(operation, 'operation');
}
