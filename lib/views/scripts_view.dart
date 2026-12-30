import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:viddroid/scripting/scripts.dart';
import 'package:viddroid/widgets/snackbars.dart';

/// Shows where custom scripts go and what became of each of them.
class ScriptsView extends StatefulWidget {
  const ScriptsView({super.key});

  @override
  State<ScriptsView> createState() => _ScriptsViewState();
}

class _ScriptsViewState extends State<ScriptsView> {
  String? _folder;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    Scripts().folder().then((folder) {
      if (mounted) setState(() => _folder = folder.path);
    }).catchError((Object e) {
      if (mounted) setState(() => _folder = 'Not available: $e');
    });
  }

  Future<void> _reload() async {
    if (_loading) return;
    setState(() => _loading = true);
    await Scripts().load();
    if (mounted) setState(() => _loading = false);
  }

  void _copyFolder() {
    Clipboard.setData(ClipboardData(text: _folder ?? ''));
    ScaffoldMessenger.of(context)
        .showSnackBar(successSnackbar('The path has been copied'));
  }

  Widget _buildTile(
          {required IconData icon,
          required String title,
          required String subtitle,
          Color? color,
          VoidCallback? onTap}) =>
      Card(
        margin: const EdgeInsets.only(bottom: 10),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: Icon(icon, color: color),
          title: Text(title),
          subtitle: Text(subtitle),
          // Only tiles with a callback get the focus, and the D-pad scrolls by
          // moving the focus.
          onTap: onTap ?? () {},
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Custom scripts')),
      body: ListView(
        padding: const EdgeInsets.all(30),
        children: [
          _buildTile(
              icon: Icons.folder,
              title: 'Scripts folder',
              subtitle: _folder ?? '',
              onTap: _copyFolder),
          _buildTile(
              icon: Icons.refresh,
              title: 'Reload scripts',
              subtitle: _loading
                  ? 'Loading...'
                  : 'New providers must be selected in the settings.',
              onTap: _reload),
          for (final ScriptStatus status in Scripts().statuses)
            status.error == null
                ? _buildTile(
                    icon: Icons.check_circle,
                    title: status.name!,
                    subtitle: '${status.kind} from ${status.fileName}')
                : _buildTile(
                    icon: Icons.error,
                    color: Theme.of(context).colorScheme.error,
                    title: status.fileName,
                    subtitle: status.error!),
        ],
      ),
    );
  }
}
