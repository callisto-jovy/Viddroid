import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// Backdrop which fades into the background, so text on top stays readable.
class HalfPageImage extends StatelessWidget {
  final String tag;
  final String? imageURL;
  final Map<String, String>? headers;

  const HalfPageImage(
      {super.key, required this.tag, required this.imageURL, this.headers});

  Widget _buildFade(Color color, Alignment begin, Alignment end) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: begin,
          end: end,
          colors: [color, color.withValues(alpha: 0)],
          stops: const [0.1, 1],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color background = Theme.of(context).colorScheme.surface;
    return Hero(
      tag: tag,
      child: SizedBox.expand(
        child: imageURL == null || imageURL!.isEmpty
            ? ColoredBox(color: background)
            : Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: imageURL!,
                    httpHeaders: headers,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    placeholder: (context, url) =>
                        ColoredBox(color: background),
                    errorWidget: (context, url, error) =>
                        ColoredBox(color: background),
                  ),
                  ColoredBox(color: background.withValues(alpha: 0.35)),
                  _buildFade(background, Alignment.bottomCenter,
                      const Alignment(0, -0.8)),
                  _buildFade(background, Alignment.centerLeft,
                      const Alignment(0.8, 0)),
                ],
              ),
      ),
    );
  }
}
