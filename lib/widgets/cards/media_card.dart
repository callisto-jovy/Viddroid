import 'package:material_ui/material_ui.dart';
import 'package:viddroid/theme.dart';

/// Pressable surface which grows when it is hovered or focused. The outline is
/// visible from across the room when it is navigated with a D-pad.
class MediaCard extends StatefulWidget {
  final Widget child;
  final VoidCallback onPressed;
  final bool autofocus;

  const MediaCard(
      {super.key,
      required this.child,
      required this.onPressed,
      this.autofocus = false});

  @override
  State<MediaCard> createState() => _MediaCardState();
}

class _MediaCardState extends State<MediaCard> {
  bool _focused = false;
  bool _hovered = false;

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
    return AnimatedScale(
      scale: _focused || _hovered ? 1.05 : 1,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: _focused
              ? const BorderSide(color: Colors.white, width: 3)
              : BorderSide.none,
        ),
        child: InkWell(
          autofocus: widget.autofocus,
          // The outline marks the focus, an overlay would only dim the text.
          focusColor: Colors.transparent,
          onTap: widget.onPressed,
          onHover: (hovered) => setState(() => _hovered = hovered),
          onFocusChange: _onFocusChange,
          child: widget.child,
        ),
      ),
    );
  }
}
