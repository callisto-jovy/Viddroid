import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:viddroid/android_tv/tv_card.dart';
import 'package:viddroid/android_tv/watchable_view_android.dart';
import 'package:viddroid/constants.dart';
import 'package:viddroid/provider/providers.dart';
import 'package:viddroid/util/capsules/fetch.dart';
import 'package:viddroid/util/capsules/media.dart';
import 'package:viddroid/util/capsules/search.dart';
import 'package:viddroid/util/extensions/iterable_extension.dart';
import 'package:viddroid/widgets/search_state.dart';
import 'package:viddroid/widgets/snackbars.dart';
import 'package:viddroid/widgets/text_search_field_widget.dart';

class AndroidSearchView extends StatefulWidget {
  const AndroidSearchView({super.key});

  @override
  State<AndroidSearchView> createState() => _AndroidSearchViewState();
}

class _AndroidSearchViewState extends State<AndroidSearchView>
    with SearchState {
  bool _opening = false;

  Future<void> _open(SearchResponse searchResponse) async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      final FetchResponse response = await Providers().fetch(searchResponse);
      if (!mounted) return;
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => AndroidWatchableView(response)));
    } catch (e, s) {
      logger.e('Could not load the details', error: e, stackTrace: s);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(errorSnackbar(e.toString()));
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  Widget _buildCard(SearchResponse response, {required bool autofocus}) {
    return SizedBox(
      width: 150,
      child: TvCard(
        autofocus: autofocus,
        onPressed: () => _open(response),
        child: Column(
          children: [
            Expanded(
              child: response.thumbnail == null
                  ? const Icon(Icons.question_mark_rounded)
                  : CachedNetworkImage(
                      imageUrl: response.thumbnail!,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorWidget: (context, url, error) =>
                          const Icon(Icons.error),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(response.title,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResults() {
    if (results.isEmpty) {
      return Center(
        child: searching
            ? const CircularProgressIndicator()
            : Text(formFieldKey.currentState?.value?.isNotEmpty ?? false
                ? 'No results.'
                : 'Search for movies, shows and anime.'),
      );
    }

    final List<String> providers = results.map((e) => e.apiName).unique();
    return ListView.builder(
      // A new search needs new cards, otherwise the first one would not autofocus.
      key: ObjectKey(results),
      itemCount: providers.length,
      itemBuilder: (context, row) {
        final List<SearchResponse> responses = results
            .where((element) => element.apiName == providers[row])
            .toList();
        return TvRow(
          title: providers[row],
          height: 260,
          itemCount: responses.length,
          itemBuilder: (_, index) =>
              _buildCard(responses[index], autofocus: row == 0 && index == 0),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  tvPadding - 10, 16, tvPadding - 10, 0),
              child: TextSearchField(
                controller: searchController,
                onSubmitted: (text) => search(text, TvType.values),
                formFieldKey: formFieldKey,
              ),
            ),
            if (_opening) const LinearProgressIndicator(),
            Expanded(child: _buildResults()),
          ],
        ),
      ),
    );
  }
}
