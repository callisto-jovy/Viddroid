import 'package:material_ui/material_ui.dart';
import 'package:viddroid/theme.dart';
import 'package:viddroid/util/capsules/fetch.dart';
import 'package:viddroid/widgets/cards/poster.dart';

/// Poster, title, facts and description of a movie or show.
class MediaHeader extends StatelessWidget {
  final FetchResponse response;

  /// Shown below the description, e.g. a play button.
  final Widget? action;

  const MediaHeader(this.response, {super.key, this.action});

  Widget _buildFacts(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(response.type.name.toUpperCase(),
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
        ),
        for (final String? fact in [response.year, response.duration])
          if (fact != null && fact.isNotEmpty)
            Text(fact,
                style: TextStyle(fontSize: 15, color: colors.onSurfaceVariant)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final String? description = response.description;
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (constraints.maxWidth > 600) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(cardRadius),
              child: SizedBox(
                  width: 140, height: 210, child: Poster(response.thumbnail)),
            ),
            const SizedBox(width: 32),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  response.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 38,
                      height: 1.1,
                      letterSpacing: -0.5,
                      fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                _buildFacts(context),
                if (description != null && description.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: Text(
                      description,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 15, height: 1.45),
                    ),
                  ),
                ],
                if (action != null) ...[const SizedBox(height: 20), action!],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
