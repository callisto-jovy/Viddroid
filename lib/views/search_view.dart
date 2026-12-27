import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:shimmer/shimmer.dart';
import 'package:viddroid/constants.dart';
import 'package:viddroid/provider/providers.dart';
import 'package:viddroid/util/capsules/media.dart';
import 'package:viddroid/util/capsules/search.dart';
import 'package:viddroid/util/extensions/iterable_extension.dart';
import 'package:viddroid/widgets/cards/search_response_card.dart';
import 'package:viddroid/widgets/snackbars.dart';
import 'package:viddroid/widgets/text_search_field_widget.dart';

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  static final Map<LogicalKeyboardKey, TraversalDirection> _dpadDirections = {
    LogicalKeyboardKey.arrowLeft: TraversalDirection.left,
    LogicalKeyboardKey.arrowRight: TraversalDirection.right,
    LogicalKeyboardKey.arrowUp: TraversalDirection.up,
    LogicalKeyboardKey.arrowDown: TraversalDirection.down,
  };

  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<FormFieldState> _formFieldKey = GlobalKey<FormFieldState>();

  // Mobile / TV has no filter chips and therefore always searches everything.
  final List<TvType> _selectedTypes =
      isMobile ? [...TvType.values] : [TvType.movie, TvType.tv];

  List<SearchResponse> _results = [];
  StreamSubscription<List<SearchResponse>>? _searchSubscription;

  @override
  void dispose() {
    _searchSubscription?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _search(String text) {
    // Results of a previous, still running search must not overwrite the new ones.
    _searchSubscription?.cancel();
    final List<SearchResponse> responses = [];
    _searchSubscription = Providers().search(text, _selectedTypes).listen(
      (event) => setState(() => _results = responses..addAll(event)),
      onError: (error, stackTrace) {
        logger.e('Search failed', error: error, stackTrace: stackTrace);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(errorSnackbar(error.toString()));
      },
    );
  }

  /// Lets the D-pad leave the text field, which would otherwise consume the arrow keys.
  KeyEventResult _handleDpad(FocusNode node, KeyEvent event) {
    final TraversalDirection? direction = _dpadDirections[event.logicalKey];
    if (direction != null) {
      FocusManager.instance.primaryFocus!.focusInDirection(direction);
    }
    return KeyEventResult.handled;
  }

  Widget _buildSearchField() {
    final Widget field = TextSearchField(
      controller: _searchController,
      onSubmitted: _search,
      formFieldKey: _formFieldKey,
    );
    return isMobile
        ? Focus(canRequestFocus: false, onKeyEvent: _handleDpad, child: field)
        : field;
  }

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
                  selected ? _selectedTypes.add(type) : _selectedTypes.remove(type);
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
        for (final String provider in _results.map((e) => e.apiName).unique())
          _buildProviderSection(
              provider, _results.where((element) => element.apiName == provider).toList()),
      ],
    );
  }

  Widget _buildProviderSection(String provider, List<SearchResponse> responses) {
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
            (context, index) => GridTile(child: SearchResponseCard(responses[index])),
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
          _buildSearchField(),
          if (!isMobile) _buildTypeChips(),
          Expanded(
            child: _results.isEmpty ? _buildShimmerPlaceholder() : _buildResults(),
          ),
        ],
      ),
    );
  }
}
