import 'package:material_ui/material_ui.dart';
import 'package:viddroid/views/search_view.dart';
import 'package:viddroid/views/settings_view.dart';
import 'package:viddroid/widgets/watchables_list_widget.dart';

class MainView extends StatelessWidget {
  final String title;

  const MainView({super.key, required this.title});

  void _pushView(BuildContext context, Widget view) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => view));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            onPressed: () => _pushView(context, const SearchView()),
            icon: const Icon(Icons.search_sharp),
            tooltip: 'Search for media.',
          ),
          IconButton(
            onPressed: () => _pushView(context, const SettingsView()),
            icon: const Icon(Icons.settings),
            tooltip: 'Settings.',
          ),
        ],
      ),
      body: WatchablesList(
        List.empty(),
        onSearch: () => _pushView(context, const SearchView()),
      ),
    );
  }
}
