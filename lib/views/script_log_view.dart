import 'package:flutter/services.dart';
import 'package:logger/logger.dart';
import 'package:material_ui/material_ui.dart';
import 'package:viddroid/scripting/script_log.dart';
import 'package:viddroid/widgets/snackbars.dart';

/// Shows the latest messages of a script, for its developer.
class ScriptLogView extends StatelessWidget {
  final String script;

  const ScriptLogView(this.script, {super.key});

  Widget _buildMessage(BuildContext context, ScriptMessage message,
      {required bool autofocus}) {
    final bool isProblem = message.level >= Level.warning;
    final String text = message.trace.isEmpty
        ? message.text
        : '${message.text}\n${message.trace}';
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        autofocus: autofocus,
        leading: Icon(isProblem ? Icons.error : Icons.notes,
            color: isProblem ? Theme.of(context).colorScheme.error : null),
        title: Text(text, style: const TextStyle(fontFamily: 'monospace')),
        subtitle: Text(message.time.toString().substring(0, 19)),
        // Also makes the message focusable, the D-pad scrolls by that.
        onTap: () {
          Clipboard.setData(ClipboardData(text: text));
          ScaffoldMessenger.of(context)
              .showSnackBar(successSnackbar('The message has been copied'));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(script)),
      body: ListenableBuilder(
        listenable: ScriptLog(),
        builder: (context, _) {
          final List<ScriptMessage> messages =
              ScriptLog().messages(script).reversed.toList();
          if (messages.isEmpty) {
            return const Center(child: Text('No messages yet'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(30),
            itemCount: messages.length,
            itemBuilder: (context, index) =>
                _buildMessage(context, messages[index], autofocus: index == 0),
          );
        },
      ),
    );
  }
}
