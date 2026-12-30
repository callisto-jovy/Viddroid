import 'package:material_ui/material_ui.dart';
import 'package:viddroid/util/watchable/watchable.dart';

class WatchablesList extends StatelessWidget {
  //TODO: Display the bookmarked media
  // ignore: unused_field
  final List<Watchable> _list;
  final VoidCallback onSearch;

  const WatchablesList(this._list, {super.key, required this.onSearch});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            const Text(
              'What do you want to watch?',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 40,
                  height: 1.1,
                  letterSpacing: -0.5,
                  fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Text(
              'Find movies, shows and anime. Bookmarked media will be displayed here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 16,
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: onSearch,
              icon: const Icon(Icons.search),
              label: const Text('Search'),
            ),
          ],
        ),
      ),
    );
  }
}
