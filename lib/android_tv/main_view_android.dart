import 'package:material_ui/material_ui.dart';
import 'package:viddroid/android_tv/search_view_android.dart';
import 'package:viddroid/android_tv/tv_card.dart';
import 'package:viddroid/views/settings_view.dart';
import 'package:viddroid/widgets/cards/media_card.dart';

class AndroidMainView extends StatelessWidget {
  final String title;

  const AndroidMainView({super.key, required this.title});

  Widget _buildTile(
      BuildContext context, IconData icon, String label, Widget route,
      {bool autofocus = false}) {
    return SizedBox(
      width: 220,
      height: 140,
      child: MediaCard(
        autofocus: autofocus,
        onPressed: () =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => route)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40),
            const SizedBox(height: 12),
            Text(label,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(tvPadding),
          child: Column(
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 44,
                      letterSpacing: -0.5,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 40),
              Wrap(
                spacing: 24,
                runSpacing: 24,
                children: [
                  _buildTile(context, Icons.search, 'Search',
                      const AndroidSearchView(),
                      autofocus: true),
                  _buildTile(context, Icons.settings, 'Settings',
                      const SettingsView()),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
