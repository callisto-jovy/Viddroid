import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:logger/logger.dart';
import 'package:viddroid/constants.dart';
import 'package:viddroid/scripting/script_log.dart';
import 'package:viddroid/scripting/script_worker.dart';

export 'package:viddroid/scripting/script_worker.dart' show ScriptException;

/// Does something for a script which cannot do it itself.
typedef ScriptRequestHandler = Future<Object?> Function(
    String method, List<Object?> args);

/// Runs all scripts in one isolate, which is replaced if a script blocks it.
///
/// dart_eval cannot interrupt a script, so an endless loop would freeze the app
/// for good if the scripts ran in its own isolate.
class ScriptHost {
  final ScriptRequestHandler _onRequest;

  /// How long the isolate may be busy before it is replaced. It is checked twice
  /// in this time, so half of it can be enough.
  final Duration blockLimit;

  /// How long a script may take until the (next) result of a call.
  final Duration callLimit;

  /// Bounds extractors which call each other, and endless streams.
  static const int _maxCalls = 64;
  static const int _maxResults = 5000;

  /// Bytecode by script, so that a new isolate does not have to compile.
  final Map<String, Uint8List> _programs = {};
  final Map<int, _Call> _calls = {};
  int _nextCall = 0;

  _Worker? _worker;
  Timer? _pinger;
  bool _ponged = true;

  ScriptHost(this._onRequest,
      {this.blockLimit = const Duration(seconds: 30),
      this.callLimit = const Duration(minutes: 2)});

  /// Compiles [source] and returns a description of the object it creates.
  Future<Map<String, Object?>> load(String script, String source) async {
    _programs[script] =
        await call(script, 'compile', [source]).first as Uint8List;
    return await call(script, 'describe').first as Map<String, Object?>;
  }

  /// Runs a method of [script], errors are [ScriptException]s.
  Stream<Object?> call(String script, String method,
      [List<Object?> args = const []]) {
    final int id = _nextCall++;
    late final StreamController<Object?> controller;
    controller = StreamController<Object?>(
        onListen: () {
          if (_calls.length >= _maxCalls) {
            controller.addError(const ScriptException(
                'The scripts have too many unfinished calls'));
            controller.close();
            return;
          }
          _calls[id] = _Call(script, controller);
          (_worker ??= _start()).send(['call', id, script, method, args]);
          _pinger ??= Timer.periodic(blockLimit ~/ 2, (_) => _ping());
        },
        onCancel: () => _cancel(id));
    return controller.stream.timeout(callLimit, onTimeout: (sink) {
      sink.addError(ScriptException(
          '$script did not answer for ${callLimit.inSeconds} seconds'));
      sink.close();
    });
  }

  /// The same as [call] for the methods of a loaded script, whose developer finds
  /// the errors in the [ScriptLog].
  Stream<Object?> run(String script, String method, List<Object?> args) =>
      call(script, method, args).handleError((Object error, StackTrace trace) {
        ScriptLog().add(script, Level.error, '$method: $error',
            error is ScriptException ? trace.toString().trim() : '');
        Error.throwWithStackTrace(error, trace);
      });

  /// Forgets all scripts, their unfinished calls fail.
  void clear() {
    _programs.clear();
    _stop((_) => 'The script was stopped');
  }

  _Worker _start() {
    _ponged = true;
    final _Worker worker = _Worker();
    worker.start((message) {
      if (identical(worker, _worker)) _onMessage(message);
    });
    _programs.forEach(
        (script, program) => worker.send(['program', script, program]));
    return worker;
  }

  void _stop(String Function(_Call call) reason) {
    _worker?.kill();
    _worker = null;
    final List<_Call> calls = _calls.values.toList();
    _calls.clear();
    _stopPinger();
    for (final _Call call in calls) {
      call.results.addError(ScriptException(reason(call)));
      call.results.close();
    }
  }

  void _ping() {
    if (!_ponged) {
      final Set<String> suspects = _calls.values.map((e) => e.script).toSet();
      logger.e('The scripts are blocked, possible causes: $suspects');
      _stop((call) => suspects.length == 1
          ? '${call.script} did not respond for too long'
          : 'One of these scripts did not respond for too long: '
              '${suspects.join(', ')}');
      return;
    }
    _ponged = false;
    _worker?.send(['ping']);
  }

  void _stopPinger() {
    _pinger?.cancel();
    _pinger = null;
    _ponged = true;
  }

  void _cancel(int id) {
    if (_calls.remove(id) == null) return;
    _worker?.send(['cancel', id]);
    if (_calls.isEmpty) _stopPinger();
  }

  void _onMessage(List<Object?> message) {
    switch (message[0]) {
      case 'pong':
        _ponged = true;
      case 'print':
        logger.i('${message[1]}: ${message[2]}');
        ScriptLog().add(message[1] as String, Level.info, message[2] as String);
      case 'uncaught':
        // Such as a failed future that the script did not await.
        logger.w('Uncaught error in ${message[1]}: ${message[2]}',
            stackTrace: StackTrace.fromString(message[3] as String));
        ScriptLog().add(message[1] as String, Level.warning,
            'Uncaught error: ${message[2]}', message[3] as String);
      case 'failed':
        _stop((_) => message[1] as String);
      case 'request':
        _answer(_worker!, message);
      case 'event':
        final _Call? call = _calls[message[1]];
        if (call == null) return;
        if (++call.count > _maxResults) {
          call.results.addError(
              ScriptException('${call.script} returned too many results'));
          _cancel(message[1] as int);
          call.results.close();
        } else {
          call.results.add(message[2]);
        }
      case 'error':
        _calls[message[1]]?.results.addError(
            ScriptException(message[2] as String),
            StackTrace.fromString(message[3] as String));
      case 'done':
        _calls.remove(message[1])?.results.close();
        if (_calls.isEmpty) _stopPinger();
    }
  }

  Future<void> _answer(_Worker worker, List<Object?> request) async {
    final Object? id = request[1];
    try {
      // Ends scripts which go on after they were cancelled.
      if (!_calls.containsKey(request[2])) {
        throw const ScriptException('The call is over');
      }
      worker.send([
        'reply',
        id,
        await _onRequest(request[3] as String, request[4] as List<Object?>),
        null
      ]);
    } catch (e) {
      worker.send(['reply', id, null, e.toString()]);
    }
  }
}

class _Call {
  final String script;
  final StreamController<Object?> results;
  int count = 0;

  _Call(this.script, this.results);
}

/// The app's side of the isolate. Messages are queued until it is ready.
class _Worker {
  final ReceivePort _port = ReceivePort();
  final List<List<Object?>> _queue = [];
  Isolate? _isolate;
  SendPort? _sendPort;
  bool _killed = false;

  Future<void> start(void Function(List<Object?> message) onMessage) async {
    _port.listen((message) {
      if (message is SendPort) {
        _sendPort = message;
        _queue.forEach(message.send);
        _queue.clear();
      } else if (message == null) {
        onMessage(['failed', 'The scripts exited unexpectedly']);
      } else {
        onMessage(message as List<Object?>);
      }
    });
    try {
      final Isolate isolate = await Isolate.spawn(
          runScriptWorker, _port.sendPort,
          onExit: _port.sendPort, debugName: 'scripts');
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
