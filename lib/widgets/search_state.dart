import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:viddroid/constants.dart';
import 'package:viddroid/provider/providers.dart';
import 'package:viddroid/util/capsules/media.dart';
import 'package:viddroid/util/capsules/search.dart';
import 'package:viddroid/widgets/snackbars.dart';

/// Search logic shared by the desktop and the Android TV search view.
mixin SearchState<T extends StatefulWidget> on State<T> {
  final TextEditingController searchController = TextEditingController();
  final GlobalKey<FormFieldState> formFieldKey = GlobalKey<FormFieldState>();

  /// Every search creates a new list, so its identity tells searches apart.
  List<SearchResponse> results = [];
  bool searching = false;
  StreamSubscription<List<SearchResponse>>? _subscription;

  /// Set by the first finished search, there is nothing to report before that.
  bool _searched = false;

  String get emptyMessage => _searched
      ? 'No results. Try another title or select more providers in the settings.'
      : 'Search for movies, shows and anime.';

  @override
  void dispose() {
    _subscription?.cancel();
    searchController.dispose();
    super.dispose();
  }

  void search(String text, List<TvType> types) {
    // Results of a previous, still running search must not overwrite the new ones.
    _subscription?.cancel();
    setState(() => searching = true);
    final List<SearchResponse> responses = [];
    _subscription = Providers().search(text, types).listen(
          (event) => setState(() => results = responses..addAll(event)),
          onError: (error, stackTrace) {
            logger.e('Search failed', error: error, stackTrace: stackTrace);
            if (!mounted) return;
            ScaffoldMessenger.of(context)
                .showSnackBar(errorSnackbar(error.toString()));
          },
          onDone: () => setState(() {
            results = responses;
            searching = false;
            _searched = true;
          }),
        );
  }
}
