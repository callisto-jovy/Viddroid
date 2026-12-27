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

class _SearchViewState extends State<SearchView> with SearchState {
  final List<TvType> _selectedTypes = [TvType.movie, TvType.tv];

  Widget _buildTypeChips() {
    return Row(
      children: [
        for (final TvType type in TvType.values)
          Flexible(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: FilterChip(
                label: Text(type.name),
                selected: _selectedTypes.contains(type),
                onSelected: (selected) => setState(() {
                  selected
                      ? _selectedTypes.add(type)
                      : _selectedTypes.remove(type);
                }),
              ),
            ),
          ),
        //TODO: More options
      ],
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
        padding: const EdgeInsets.all(10),
        alignment: Alignment.centerLeft,
        margin: const EdgeInsets.only(left: 10),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Theme.of(context).colorScheme.secondaryContainer),
        child: Text(
          provider,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
      ),
      sliver: SliverPadding(
        padding: const EdgeInsets.all(20),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 30,
            mainAxisSpacing: 30,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) =>
                GridTile(child: SearchResponseCard(responses[index])),
            childCount: responses.length,
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerPlaceholder() {
    return Shimmer.fromColors(
      baseColor: Colors.black12,
      highlightColor: Colors.grey.shade800,
      period: const Duration(milliseconds: 2500),
      child: GridView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: 8,
        //It is not possible to show more 8 items
        physics: const NeverScrollableScrollPhysics(),
        itemBuilder: (context, i) => const Card(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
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
        children: [
          TextSearchField(
            controller: searchController,
            onSubmitted: (text) => search(text, _selectedTypes),
            formFieldKey: formFieldKey,
          ),
          _buildTypeChips(),
          Expanded(
            child:
                results.isEmpty ? _buildShimmerPlaceholder() : _buildResults(),
          ),
        ],
      ),
    );
  }
}
