import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:viddroid/android_tv/tv_card.dart';
import 'package:viddroid/util/capsules/fetch.dart';
import 'package:viddroid/views/video_player.dart';
import 'package:viddroid/widgets/cards/episode_card.dart';
import 'package:viddroid/widgets/half_page_image.dart';

class AndroidWatchableView extends StatefulWidget {
  final FetchResponse fetchResponse;

  const AndroidWatchableView(this.fetchResponse, {super.key});

  @override
  State<AndroidWatchableView> createState() => _AndroidWatchableViewState();
}

class _AndroidWatchableViewState extends State<AndroidWatchableView> {
  late final List<Episode> _episodes = _episodesOf(widget.fetchResponse);
  late final List<int> _seasons =
      _episodes.map((e) => e.season).toSet().toList()..sort();
  late int? _season = _seasons.isEmpty ? null : _seasons.first;

  static List<Episode> _episodesOf(FetchResponse response) =>
      response is TvFetchResponse ? response.episodes : const [];

  Widget _buildHeader() {
    final FetchResponse response = widget.fetchResponse;
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(tvPadding, 32, tvPadding, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            height: 220,
            child: response.thumbnail == null
                ? const Icon(Icons.movie, size: 64)
                : CachedNetworkImage(
                    imageUrl: response.thumbnail!,
                    fit: BoxFit.cover,
                    errorWidget: (context, url, error) =>
                        const Icon(Icons.error),
                  ),
          ),
          const SizedBox(width: 32),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(response.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.headlineLarge),
                const SizedBox(height: 8),
                Text([
                  response.type.name.toUpperCase(),
                  if (response.year != null) response.year,
                  if (response.duration != null) response.duration,
                ].join('  •  ')),
                const SizedBox(height: 12),
                Text(response.description ?? 'N/A',
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyLarge),
                if (response is MovieFetchResponse) ...[
                  const SizedBox(height: 16),
                  TvCard(
                    autofocus: true,
                    onPressed: () => VideoPlayer.open(
                        context, response, response.toLoadRequest()),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.play_arrow),
                          SizedBox(width: 8),
                          Text('Play')
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSeasons() {
    return TvRow(
      height: 72,
      itemCount: _seasons.length,
      itemBuilder: (_, index) {
        final int season = _seasons[index];
        return TvCard(
          onPressed: () => setState(() => _season = season),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                if (season == _season) ...[
                  const Icon(Icons.check),
                  const SizedBox(width: 8)
                ],
                Text('Season $season'),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEpisodes() {
    final List<Episode> episodes =
        _episodes.where((e) => e.season == _season).toList();
    return TvRow(
      // Start at the first episode again when the season changes.
      key: ValueKey(_season),
      height: 220,
      itemCount: episodes.length,
      itemBuilder: (_, index) {
        final Episode episode = episodes[index];
        return TvCard(
          autofocus: index == 0,
          onPressed: () => VideoPlayer.open(
              context, widget.fetchResponse, episode.toLoadRequest(),
              episodeKey: '${episode.season}${episode.index}'),
          child: EpisodeCard(episode),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final FetchResponse response = widget.fetchResponse;
    return Scaffold(
      body: Stack(
        children: [
          HalfPageImage(
              tag: response.data,
              imageURL: response.backgroundImage,
              headers: response.thumbnailHeaders),
          SingleChildScrollView(
            child: Column(
              children: [
                _buildHeader(),
                if (_seasons.isNotEmpty) ...[_buildSeasons(), _buildEpisodes()],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
