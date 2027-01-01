import 'package:material_ui/material_ui.dart';
import 'package:viddroid/util/capsules/fetch.dart';
import 'package:viddroid/views/video_player.dart';
import 'package:viddroid/widgets/cards/episode_card.dart';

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

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        DropdownButton<int>(
          icon: const Icon(Icons.menu),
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
        Expanded(
          child: Scrollbar(
            controller: _scrollController,
            child: ListView.builder(
              shrinkWrap: true,
              controller: _scrollController,
              itemCount: episodes.length,
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                return Container(
                    padding: const EdgeInsets.all(10),
                    child: InkWell(
                        onTap: () => _displayVideoPlayer(episodes[index]),
                        child: EpisodeCard(episodes[index])));
              },
            ),
          ),
        )
      ],
    );
  }
}
