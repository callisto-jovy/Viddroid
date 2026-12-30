import 'package:material_ui/material_ui.dart';
import 'package:viddroid/theme.dart';
import 'package:viddroid/util/capsules/fetch.dart';
import 'package:viddroid/views/video_player.dart';
import 'package:viddroid/widgets/cards/episode_card.dart';
import 'package:viddroid/widgets/cards/media_card.dart';

class TvWidget extends StatefulWidget {
  final TvFetchResponse _fetchResponse;

  const TvWidget(this._fetchResponse, {super.key});

  @override
  State<TvWidget> createState() => _TvWidgetState();
}

class _TvWidgetState extends State<TvWidget> {
  int dropdownValue = 0;
  List<Episode> episodes = [];

  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadEpisodesForSeason();
  }

  void _loadEpisodesForSeason() {
    episodes = widget._fetchResponse.episodes
        .where((element) => element.season == dropdownValue)
        .toList();
  }

  void _displayVideoPlayer(final Episode episode) {
    VideoPlayer.open(context, widget._fetchResponse, episode.toLoadRequest(),
        episodeKey: '${episode.season}${episode.index}');
  }

  Widget _buildSeasonDropdown() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 48),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(cardRadius),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          icon: const Icon(Icons.expand_more),
          borderRadius: BorderRadius.circular(cardRadius),
          items: List.generate(
              widget._fetchResponse.seasons,
              (index) =>
                  DropdownMenuItem(value: index, child: Text('Season $index'))),
          onChanged: (int? value) => setState(() {
            dropdownValue = value ?? 0;
            _loadEpisodesForSeason();
          }),
          value: dropdownValue,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSeasonDropdown(),
        SizedBox(
          height: 250,
          child: Scrollbar(
            controller: _scrollController,
            child: ListView.separated(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(48, 16, 48, 32),
              itemCount: episodes.length,
              scrollDirection: Axis.horizontal,
              separatorBuilder: (context, index) => const SizedBox(width: 16),
              itemBuilder: (context, index) => MediaCard(
                onPressed: () => _displayVideoPlayer(episodes[index]),
                child: EpisodeCard(episodes[index]),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
