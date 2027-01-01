import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Horizontal inset which keeps content clear of the overscan area of a TV.
const double tvPadding = 48;

/// Horizontal list of cards with an optional title.
class TvRow extends StatelessWidget {
  final String? title;
  final double height;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  const TvRow(
      {super.key,
      this.title,
      required this.height,
      required this.itemCount,
      required this.itemBuilder});

  /// Without this, left / right at the end of a row would jump into another row.
  KeyEventResult _stopAtEnds(FocusNode row, KeyEvent event) {
    final bool left = event.logicalKey == LogicalKeyboardKey.arrowLeft;
    if (!left && event.logicalKey != LogicalKeyboardKey.arrowRight) {
      return KeyEventResult.ignored;
    }
    final double current = FocusManager.instance.primaryFocus!.rect.center.dx;
    final bool hasNeighbour = row.traversalDescendants.any((node) =>
        left ? node.rect.center.dx < current : node.rect.center.dx > current);
    return hasNeighbour ? KeyEventResult.ignored : KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(tvPadding, 16, tvPadding, 0),
            child: Text(title!,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          ),
        Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: _stopAtEnds,
          child: SizedBox(
            height: height,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                  horizontal: tvPadding, vertical: 12),
              itemCount: itemCount,
              itemBuilder: itemBuilder,
              separatorBuilder: (context, index) => const SizedBox(width: 20),
            ),
          ),
        ),
      ],
    );
  }
}
