import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:viddroid/scripting/scripts.dart';
import 'package:viddroid/util/setting/settings.dart';
import 'package:viddroid/views/script_log_view.dart';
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
  final TextEditingController _urlController = TextEditingController();

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    Scripts().folder().then((folder) {
      if (mounted) setState(() => _folder = folder.path);
    }).catchError((Object e) {
      if (mounted) setState(() => _folder = 'Not available: $e');
    });
  }

  /// Returns whether [action] succeeded, otherwise the error is shown.
  Future<bool> _run(Future<void> Function() action) async {
    if (_loading) return false;
    setState(() => _loading = true);
    try {
      await action();
      return true;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(errorSnackbar(e.toString()));
      }
      return false;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _import(String url) async {
    if (url.trim().isEmpty) return;
    if (await _run(() => Scripts().importRepository(url)) && mounted) {
      _urlController.clear();
      ScaffoldMessenger.of(context)
          .showSnackBar(successSnackbar('The scripts have been imported'));
    }
  }

  Future<void> _remove(String url) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove the repository?'),
        content: Text('The scripts from $url will be deleted.'),
        actions: [
          TextButton(
              autofocus: true,
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Remove')),
        ],
      ),
    );
    if (confirmed == true) await _run(() => Scripts().removeRepository(url));
  }

  void _openLog(ScriptStatus status) => Navigator.push(
      context,
      MaterialPageRoute<void>(
          builder: (context) => ScriptLogView(status.fileName)));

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
          required VoidCallback onTap}) =>
      Card(
        margin: const EdgeInsets.only(bottom: 10),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: Icon(icon, color: color),
          title: Text(title),
          subtitle: Text(subtitle),
          onTap: onTap,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final Map<String, String> repositories = Scripts().repositories;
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
              onTap: () => _run(Scripts().load)),
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: const Icon(Icons.cloud_download),
              title: TextField(
                controller: _urlController,
                enabled: !_loading,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                    labelText: 'Import from a git repository',
                    hintText: 'https://...'),
                onSubmitted: _import,
              ),
            ),
          ),
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            clipBehavior: Clip.antiAlias,
            child: SwitchListTile(
              secondary: const Icon(Icons.update),
              title: const Text('Update on every start'),
              subtitle: const Text(
                  'Runs new versions from the repositories without asking.'),
              value: Settings().get(Settings.updateScripts, false) as bool,
              onChanged: (value) => setState(
                  () => Settings().saveSetting(Settings.updateScripts, value)),
            ),
          ),
          if (repositories.isNotEmpty)
            _buildTile(
                icon: Icons.sync,
                title: 'Update repositories',
                subtitle: 'Looks for new versions now.',
                onTap: () => _run(Scripts().updateRepositories)),
          for (final MapEntry<String, String> repository
              in repositories.entries)
            _buildTile(
                icon: Icons.source,
                title: repository.key,
                subtitle: Scripts().updateErrors[repository.key] ??
                    'Version ${repository.value.substring(0, 7)}, '
                        'select to remove',
                color: Scripts().updateErrors.containsKey(repository.key)
                    ? Theme.of(context).colorScheme.error
                    : null,
                onTap: () => _remove(repository.key)),
          for (final ScriptStatus status in Scripts().statuses)
            status.error == null
                ? _buildTile(
                    icon: Icons.check_circle,
                    title: status.name!,
                    subtitle: '${status.kind} from ${status.fileName}, '
                        'select to see its messages',
                    onTap: () => _openLog(status))
                : _buildTile(
                    icon: Icons.error,
                    color: Theme.of(context).colorScheme.error,
                    title: status.fileName,
                    subtitle: status.error!,
                    onTap: () => _openLog(status)),
        ],
      ),
    );
  }
}
