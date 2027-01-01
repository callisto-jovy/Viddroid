import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Horizontal inset which keeps content clear of the overscan area of a TV.
const double tvPadding = 48;

/// Pressable surface with a focus highlight that is visible from across the room.
class TvCard extends StatefulWidget {
  final Widget child;
  final VoidCallback onPressed;
  final bool autofocus;

  const TvCard(
      {super.key,
      required this.child,
      required this.onPressed,
      this.autofocus = false});

  @override
  State<TvCard> createState() => _TvCardState();
}

class _TvCardState extends State<TvCard> {
  bool _focused = false;

  void _onFocusChange(bool focused) {
    setState(() => _focused = focused);
    if (focused) {
      // Centered, so the neighbours are always built and reachable with the D-pad.
      Scrollable.ensureVisible(context,
          alignment: 0.5, duration: const Duration(milliseconds: 150));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return AnimatedScale(
      scale: _focused ? 1.05 : 1,
      duration: const Duration(milliseconds: 150),
      child: Material(
        color: _focused ? colors.primaryContainer : colors.surfaceContainerHigh,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: _focused
              ? BorderSide(color: colors.primary, width: 4)
              : BorderSide.none,
        ),
        child: InkWell(
          autofocus: widget.autofocus,
          onTap: widget.onPressed,
          onFocusChange: _onFocusChange,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Horizontal list of [TvCard]s with an optional title.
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
            child: Text(title!, style: Theme.of(context).textTheme.titleLarge),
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
