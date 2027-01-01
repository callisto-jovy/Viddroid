import 'package:material_ui/material_ui.dart';
import 'package:viddroid/provider/provider.dart';
import 'package:viddroid/provider/providers.dart';
import 'package:viddroid/util/setting/settings.dart';

class ProviderSelectionView extends StatefulWidget {
  const ProviderSelectionView({super.key});

  @override
  State<ProviderSelectionView> createState() => _ProviderSelectionViewState();
}

class _ProviderSelectionViewState extends State<ProviderSelectionView> {
  final List<SiteProvider> _selectedProviders = [];

  @override
  void initState() {
    Future.microtask(() async {
      _selectedProviders.addAll(await Settings().getSelectedProviders());
      setState(() {});
    });
    super.initState();
  }

  @override
  void dispose() {
    Settings().saveSelectedProviders(_selectedProviders);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Providers'),
      ),
      body: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(30),
        children: Providers()
            .siteProviders
            .map((e) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  // The ink must be above the card, otherwise the focus is invisible.
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        if (_selectedProviders.contains(e)) {
                          _selectedProviders.remove(e);
                        } else {
                          _selectedProviders.add(e);
                        }
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(e.name,
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600)),
                              const SizedBox(height: 2),
                              Text(e.mainUrl,
                                  style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant)),
                            ],
                          ),
                          Icon(
                            _selectedProviders.contains(e)
                                ? Icons.check_circle
                                : Icons.circle_outlined,
                            semanticLabel: _selectedProviders.contains(e)
                                ? 'Selected'
                                : 'Not selected',
                            color: _selectedProviders.contains(e)
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                          )
                        ],
                      ),
                    ),
                  ),
                ))
            .toList(),
      ),
    );
  }
}
