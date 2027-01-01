import 'package:material_ui/material_ui.dart';

/// Playback state shown after a D-pad press, as the touch controls only react to taps.
class PlayerHud extends StatelessWidget {
  final String title;
  final bool playing;
  final Duration position;
  final Duration duration;

  const PlayerHud(
      {super.key,
      required this.title,
      required this.playing,
      required this.position,
      required this.duration});

  static String _format(Duration duration) =>
      duration.toString().split('.').first;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Color(0xE6000000)],
            ),
          ),
          padding: const EdgeInsets.fromLTRB(48, 64, 48, 32),
          child: DefaultTextStyle(
            style: Theme.of(context)
                .textTheme
                .bodyLarge!
                .copyWith(color: Colors.white, fontSize: 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(playing ? Icons.play_arrow : Icons.pause,
                        color: Colors.white, size: 32),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text(title,
                            maxLines: 1, overflow: TextOverflow.ellipsis)),
                    const Icon(Icons.keyboard_arrow_up, color: Colors.white),
                    const Text('Options'),
                  ],
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  backgroundColor: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                  value: duration == Duration.zero
                      ? 0
                      : position.inMilliseconds / duration.inMilliseconds,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [Text(_format(position)), Text(_format(duration))],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
