import 'package:material_ui/material_ui.dart';
import 'package:viddroid/android_tv/tv_card.dart';
import 'package:viddroid/util/capsules/fetch.dart';
import 'package:viddroid/views/video_player.dart';
import 'package:viddroid/widgets/cards/episode_card.dart';
import 'package:viddroid/widgets/cards/media_card.dart';
import 'package:viddroid/widgets/half_page_image.dart';
import 'package:viddroid/widgets/media_header.dart';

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
    return Padding(
      padding: const EdgeInsets.fromLTRB(tvPadding, 24, tvPadding, 8),
      child: MediaHeader(
        response,
        action: response is MovieFetchResponse
            ? MediaCard(
                autofocus: true,
                onPressed: () => VideoPlayer.open(
                    context, response, response.toLoadRequest()),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.play_arrow_rounded),
                      SizedBox(width: 8),
                      Text('Play',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildSeasons() {
    return TvRow(
      height: 72,
      itemCount: _seasons.length,
      itemBuilder: (_, index) {
        final int season = _seasons[index];
        return MediaCard(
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
        return MediaCard(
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
