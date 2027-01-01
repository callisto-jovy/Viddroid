import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

class ScriptMessage {
  final DateTime time = DateTime.now();
  final Level level;
  final String text;

  /// The functions of the script which led to an error, can be empty.
  final String trace;

  ScriptMessage(this.level, this.text, this.trace);
}

/// The latest messages of each script, for its developer. In contrast to the
/// [Logger] of the app, this also works in release builds.
class ScriptLog extends ChangeNotifier {
  static final ScriptLog _instance = ScriptLog._ctor();

  ScriptLog._ctor();

  factory ScriptLog() => _instance;

  static const int maxMessages = 200;

  final Map<String, List<ScriptMessage>> _messages = {};

  /// The messages of [script], the newest one comes last.
  List<ScriptMessage> messages(String script) =>
      List.unmodifiable(_messages[script] ?? const []);

  void add(String script, Level level, String text, [String trace = '']) {
    final List<ScriptMessage> messages = _messages[script] ??= [];
    if (messages.length >= maxMessages) messages.removeAt(0);
    messages.add(ScriptMessage(level, text, trace));
    notifyListeners();
  }

  /// Forgets all scripts which are not in [scripts].
  void keep(Iterable<String> scripts) {
    final Set<String> kept = scripts.toSet();
    _messages.removeWhere((script, _) => !kept.contains(script));
    notifyListeners();
  }
}
