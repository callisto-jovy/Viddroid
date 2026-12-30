import 'package:material_ui/material_ui.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:shimmer/shimmer.dart';
import 'package:viddroid/util/capsules/media.dart';
import 'package:viddroid/util/capsules/search.dart';
import 'package:viddroid/util/extensions/iterable_extension.dart';
import 'package:viddroid/widgets/cards/search_response_card.dart';
import 'package:viddroid/widgets/search_state.dart';
import 'package:viddroid/widgets/text_search_field_widget.dart';

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

const EdgeInsets _contentPadding = EdgeInsets.fromLTRB(24, 8, 24, 32);

const SliverGridDelegate _posterGrid = SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 190,
  childAspectRatio: 2 / 3,
  crossAxisSpacing: 16,
  mainAxisSpacing: 16,
);

class _SearchViewState extends State<SearchView> with SearchState {
  final List<TvType> _selectedTypes = [TvType.movie, TvType.tv];

  static const Map<TvType, String> _typeLabels = {
    TvType.movie: 'Movies',
    TvType.tv: 'TV shows',
    TvType.anime: 'Anime',
  };

  Widget _buildTypeChips() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final TvType type in TvType.values)
            FilterChip(
              label: Text(_typeLabels[type]!),
              labelStyle: TextStyle(
                fontWeight: FontWeight.w600,
                color: _selectedTypes.contains(type)
                    ? Colors.black
                    : Theme.of(context).colorScheme.onSurface,
              ),
              selected: _selectedTypes.contains(type),
              onSelected: (selected) => setState(() {
                selected
                    ? _selectedTypes.add(type)
                    : _selectedTypes.remove(type);
              }),
            ),
          //TODO: More options
        ],
      ),
    );
  }

  Widget _buildResults() {
    return CustomScrollView(
      primary: false,
      slivers: [
        for (final String provider in results.map((e) => e.apiName).unique())
          _buildProviderSection(provider,
              results.where((element) => element.apiName == provider).toList()),
      ],
    );
  }

  Widget _buildProviderSection(
      String provider, List<SearchResponse> responses) {
    return SliverStickyHeader(
      header: Container(
        color: Theme.of(context).scaffoldBackgroundColor,
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
        alignment: Alignment.centerLeft,
        child: Text(
          provider,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
      ),
      sliver: SliverPadding(
        padding: _contentPadding,
        sliver: SliverGrid(
          gridDelegate: _posterGrid,
          delegate: SliverChildBuilderDelegate(
            (context, index) => SearchResponseCard(responses[index]),
            childCount: responses.length,
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerPlaceholder() {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Shimmer.fromColors(
      baseColor: colors.surfaceContainerHigh,
      highlightColor: colors.surfaceContainerHighest,
      child: GridView.builder(
        padding: _contentPadding,
        itemCount: 24,
        physics: const NeverScrollableScrollPhysics(),
        itemBuilder: (context, i) => const Card(),
        gridDelegate: _posterGrid,
      ),
    );
  }

  Widget _buildBody() {
    if (results.isNotEmpty) return _buildResults();
    if (searching) return _buildShimmerPlaceholder();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          emptyMessage,
          textAlign: TextAlign.center,
          style: TextStyle(
              fontSize: 16,
              color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            child: TextSearchField(
              controller: searchController,
              onSubmitted: (text) => search(text, _selectedTypes),
              formFieldKey: formFieldKey,
            ),
          ),
          _buildTypeChips(),
          Expanded(
            child: _buildBody(),
          ),
        ],
      ),
    );
  }
}
