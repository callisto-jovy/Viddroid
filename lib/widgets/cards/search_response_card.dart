import 'package:material_ui/material_ui.dart';
import 'package:viddroid/constants.dart';
import 'package:viddroid/provider/providers.dart';
import 'package:viddroid/util/capsules/fetch.dart';
import 'package:viddroid/util/capsules/search.dart';
import 'package:viddroid/views/watchable_view.dart';
import 'package:viddroid/widgets/cards/media_card.dart';
import 'package:viddroid/widgets/cards/poster.dart';
import 'package:viddroid/widgets/snackbars.dart';

class SearchResponseCard extends StatefulWidget {
  final SearchResponse _searchResponse;

  const SearchResponseCard(this._searchResponse, {super.key});

  @override
  State<SearchResponseCard> createState() => _SearchResponseCardState();
}

class _SearchResponseCardState extends State<SearchResponseCard> {
  bool _opening = false;

  Future<void> _open() async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      final FetchResponse response =
          await Providers().fetch(widget._searchResponse);
      if (!mounted) return;
      Navigator.push(context,
          MaterialPageRoute(builder: (context) => WatchableView(response)));
    } catch (e, s) {
      logger.e('Could not load the details', error: e, stackTrace: s);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(errorSnackbar(e.toString()));
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MediaCard(
      onPressed: _open,
      child: Stack(
        fit: StackFit.expand,
        children: [
          TitledPoster(
              url: widget._searchResponse.thumbnail,
              title: widget._searchResponse.title),
          if (_opening)
            const ColoredBox(
              color: Colors.black54,
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
