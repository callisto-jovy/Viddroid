import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// Artwork which fills its parent, with a calm placeholder if there is none.
class Poster extends StatelessWidget {
  final String? url;

  const Poster(this.url, {super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final Widget placeholder = ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Center(
        child: Icon(Icons.movie_outlined,
            size: 40, color: colors.onSurfaceVariant),
      ),
    );

    if (url == null || url!.isEmpty) {
      return placeholder;
    }
    return CachedNetworkImage(
      imageUrl: url!,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.medium,
      placeholder: (context, url) =>
          ColoredBox(color: colors.surfaceContainerHighest),
      errorWidget: (context, url, error) => placeholder,
    );
  }
}

/// [Poster] with the title on top of a gradient.
class TitledPoster extends StatelessWidget {
  final String? url;
  final String title;

  const TitledPoster({super.key, required this.url, required this.title});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Poster(url),
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(12, 40, 12, 12),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Color(0xE6000000)],
              ),
            ),
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  height: 1.25,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }
}
