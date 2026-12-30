import 'package:material_ui/material_ui.dart';
import 'package:viddroid/util/capsules/fetch.dart';
import 'package:viddroid/views/video_player.dart';

class MovieWidget extends StatelessWidget {
  final MovieFetchResponse _fetchResponse;

  const MovieWidget(this._fetchResponse, {super.key});

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: () => VideoPlayer.open(
          context, _fetchResponse, _fetchResponse.toLoadRequest()),
      icon: const Icon(Icons.play_arrow_rounded),
      label: const Text('Play'),
    );
  }
}
