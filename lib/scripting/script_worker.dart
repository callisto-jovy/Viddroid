// The code which runs in the isolate of the scripts, see ScriptHost.
//
// The bindings and the position of compile errors are not part of dart_eval's
// public libraries, the generated code imports them as well.
// ignore_for_file: implementation_imports
import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:dart_eval/dart_eval.dart';
import 'package:dart_eval/dart_eval_bridge.dart';
import 'package:dart_eval/src/eval/compiler/errors.dart';
import 'package:dart_eval/src/eval/runtime/runtime.dart' show RuntimeException;
import 'package:dart_eval/src/eval/utils/wrap_helper.dart';
import 'package:dart_eval/stdlib/core.dart' show $String, $null;
import 'package:viddroid/eval_plugin.dart';
import 'package:viddroid/scripting/api.dart';
import 'package:viddroid/util/capsules/link.eval.dart';
import 'package:viddroid/util/capsules/search.eval.dart';

class ScriptException implements Exception {
  final String message;

  const ScriptException(this.message);

  @override
  String toString() => message;
}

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

/// The bindings only cover declarations, not the exports of api.dart.
const String _apiExports = '''
export 'package:viddroid/extractor/extractor.dart';
export 'package:viddroid/provider/provider.dart';
export 'package:viddroid/util/capsules/fetch.dart';
export 'package:viddroid/util/capsules/link.dart';
export 'package:viddroid/util/capsules/media.dart';
export 'package:viddroid/util/capsules/search.dart';
export 'package:viddroid/util/capsules/subtitle.dart';
''';

/// dart_eval passes maps to scripts without their type arguments, which does not
/// match the parameter of an extractor. So this runs next to the script.
const String _callLibrary = 'package:viddroid/scripting/call.dart';
const String _callSource = '''
import '$_apiLibrary';
Stream<LinkResponse> extract(Extractor extractor, String url, Map? headers) =>
    extractor.extract(url,
        headers: headers == null ? null : Map<String, String>.from(headers));
''';

/// Entry point of the isolate, which talks to the app through [app].
void runScriptWorker(SendPort app) => _ScriptWorker(app).run();

class _ScriptWorker {
  final SendPort _app;

  /// The bytecode of all scripts, and the object each of them created.
  final Map<String, Uint8List> _programs = {};
  final Map<String, $Bridge> _scripts = {};

  final Map<int, StreamSubscription<Object?>> _calls = {};
  final Map<int, Completer<Object?>> _requests = {};
  int _nextRequest = 0;

  /// What a script may print per call.
  static const int _maxLines = 500;
  static const int _maxLineLength = 2000;

  _ScriptWorker(this._app);

  void run() {
    final ReceivePort port = ReceivePort()..listen(_onMessage);
    _app.send(port.sendPort);
  }

  void _onMessage(Object? message) {
    final List<Object?> parts = message as List<Object?>;
    switch (parts[0]) {
      case 'ping':
        _app.send(['pong']);
      case 'program':
        _programs[parts[1] as String] = parts[2] as Uint8List;
      case 'call':
        _call(parts[1] as int, parts[2] as String, parts[3] as String,
            parts[4] as List<Object?>);
      case 'cancel':
        _calls.remove(parts[1])?.cancel();
      case 'reply':
        final Completer<Object?> request = _requests.remove(parts[1])!;
        parts[3] == null
            ? request.complete(parts[2])
            : request.completeError(ScriptException(parts[3] as String));
    }
  }

  /// Runs everything that belongs to the call in a zone of its own, so that
  /// requests, prints and forgotten errors can be attributed to the script.
  void _call(int id, String script, String method, List<Object?> args) {
    // A script which prints in an endless loop must not flood the app.
    int lines = 0;
    void printLine(String line) {
      if (++lines > _maxLines) return;
      if (lines == _maxLines) line = '(further lines are left out)';
      if (line.length > _maxLineLength) {
        line = '${line.substring(0, _maxLineLength)}...';
      }
      _app.send(['print', script, line]);
    }

    runZonedGuarded(
      () {
        _calls[id] = _invoke(script, method, args).listen(
            (result) => _app.send(['event', id, result]),
            onError: (Object error, StackTrace trace) => _app
                .send(['error', id, ..._describeError(error, trace, script)]),
            onDone: () {
              _calls.remove(id);
              _app.send(['done', id]);
            });
      },
      (error, trace) => _app
          .send(['uncaught', script, ..._describeError(error, trace, script)]),
      zoneValues: {
        AppRequest: (String method, List<Object?> args) {
          final int request = _nextRequest++;
          final Completer<Object?> completer =
              _requests[request] = Completer<Object?>();
          _app.send([
            'request',
            request,
            id,
            method,
            [for (final Object? arg in args) _export(arg)]
          ]);
          return completer.future;
        }
      },
      zoneSpecification:
          ZoneSpecification(print: (_, __, ___, line) => printLine(line)),
    );
  }

  Stream<Object?> _invoke(
      String script, String method, List<Object?> args) async* {
    if (method == 'compile') {
      yield _programs[script] = _compile(args[0] as String);
      return;
    }
    final $Bridge target = _scripts[script] ??= _create(_programs[script]!);
    // The generated methods cannot be called, as they return a Future<Object?>
    // and a Stream<Object?> where more specific types are declared.
    switch (method) {
      case 'describe':
        yield _describe(target);
      case 'search':
        yield [
          for (final Object? response in await target
              .$_invoke('search', [$String(args[0] as String)]) as List)
            _export(response) as SearchResponse
        ];
      case 'fetch':
        yield _export(await target.$_invoke(
                'fetch', [$SearchResponse.wrap(args[0] as SearchResponse)]))
            as FetchResponse;
      case 'load':
        final LoadRequest request = args[0] as LoadRequest;
        yield* _links(target.$_invoke('load', [
          request is TvLoadRequest
              ? $TvLoadRequest.wrap(request)
              : $MovieLoadRequest.wrap(MovieLoadRequest(
                  request.data, request.type, request.apiName,
                  headers: request.headers))
        ]));
      case 'extract':
        final Map<String, String>? headers = args[1] as Map<String, String>?;
        yield* _links(Runtime.bridgeData[target]!.runtime
            .executeLib(_callLibrary, 'extract', arguments: {
          'extractor': target,
          'url': $String(args[0] as String),
          'headers': headers == null
              ? const $null()
              : wrapMap(headers,
                  (key, value) => MapEntry($String(key), $String(value)))
        }));
    }
  }

  static Stream<LinkResponse> _links(Object? links) =>
      (links as Stream<Object?>).map((link) => _export(link) as LinkResponse);

  static Uint8List _compile(String source) {
    _checkImports(source);
    final Compiler compiler = Compiler()
      ..addPlugin(ViddroidPlugin())
      ..addSource(DartSource(_apiLibrary, _apiExports))
      ..addSource(DartSource(_callLibrary, _callSource))
      ..entrypoints.add(_callLibrary);
    return Uint8List.fromList(compiler.compile({
      'script': {'main.dart': source}
    }).write());
  }

  /// No permissions are granted to the script.
  static $Bridge _create(Uint8List program) {
    final Runtime runtime = Runtime(program.buffer)
      ..addPlugin(ViddroidPlugin());
    final Object? script = runtime.executeLib(_scriptLibrary, 'create');
    if (script is SiteProvider || script is Extractor) return script as $Bridge;
    throw const ScriptException(
        'create() must return a SiteProvider or an Extractor');
  }

  static Map<String, Object?> _describe(Object script) => script is SiteProvider
      ? {
          'kind': 'provider',
          'name': script.name,
          'mainUrl': script.mainUrl,
          'types': script.types.toList(),
          'language': script.language,
        }
      : {
          'kind': 'extractor',
          'name': (script as Extractor).name,
          'mainUrl': script.mainUrl,
          'url': script.url,
          'altUrls': script.altUrls?.toList(),
        };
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

/// The plain value of something that comes out of a script.
Object? _export(Object? value) {
  final Object? plain = value is $Value ? value.$reified : value;
  if (plain is Map<String, String>) return Map<String, String>.of(plain);
  if (plain is Map) {
    return {
      for (final MapEntry<Object?, Object?> entry in plain.entries)
        _export(entry.key): _export(entry.value)
    };
  }
  if (plain is List) return plain.map(_export).toList();
  return plain;
}

/// The message for the user and the part of the stack trace that lies in the
/// script. Both name the file instead of the internal library.
List<String> _describeError(Object error, StackTrace trace, String script) {
  Object? cause = error;
  if (cause is RuntimeException) {
    trace = cause.stackTrace;
    cause = cause.caughtException;
  }
  if (cause is $Value) cause = cause.$reified;

  String message = cause.toString();
  if (cause is CompileError) {
    message = cause.message;
    final AstNode? node = cause.node;
    final AstNode? root = node?.root;
    if (node != null && root is CompilationUnit) {
      final location = root.lineInfo.getLocation(node.offset);
      message += ' at $script:${location.lineNumber}:${location.columnNumber}';
    }
  }
  final String guestTrace = trace
      .toString()
      .split('\n')
      .where((line) => line.contains(_scriptLibrary))
      .join('\n');
  return [
    for (final String text in [message, guestTrace])
      text.replaceAll(_scriptLibrary, script)
  ];
}
