import 'dart:async';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:local_notifier/local_notifier.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:viddroid/android_tv/player_hud.dart';
import 'package:viddroid/constants.dart';
import 'package:viddroid/provider/providers.dart';
import 'package:viddroid/util/capsules/fetch.dart';
import 'package:viddroid/util/capsules/link.dart';
import 'package:viddroid/util/capsules/subtitle.dart' as internal;
import 'package:viddroid/util/download/downloader.dart';
import 'package:viddroid/util/extensions/string_extension.dart';
import 'package:viddroid/util/setting/settings.dart';
import 'package:viddroid/util/watchable/watchables.dart';
import 'package:viddroid/widgets/option_item.dart';
import 'package:viddroid/widgets/player/option_dialog.dart';
import 'package:viddroid/widgets/player/playback_speed_dialog.dart';
import 'package:viddroid/widgets/player/video_player_intents.dart';
import 'package:viddroid/widgets/snackbars.dart';

class VideoPlayer extends StatefulWidget {
  final Stream<LinkResponse> stream;
  final String title;
  final String hash;

  const VideoPlayer({
    super.key,
    required this.stream,
    required this.title,
    required this.hash,
  });

  /// Replaces the current route with the player.
  /// The saved playback position is keyed by provider, title and [episodeKey].
  static void open(
      BuildContext context, FetchResponse response, LoadRequest request,
      {String episodeKey = ''}) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => VideoPlayer(
          hash: '${response.apiName}${response.title}$episodeKey'.toMD5,
          title: response.title,
          stream: Providers().provider(response.apiName).load(request),
        ),
      ),
    );
  }

  @override
  State<VideoPlayer> createState() => _VideoPlayerState();
}

class _VideoPlayerState extends State<VideoPlayer> {
  /// Create a [Player] instance from `package:media_kit`. And configure it.
  late final Player _player = Player(
      configuration: const PlayerConfiguration(
          logLevel: MPVLogLevel.warn, title: 'Viddroid'));

  /// Reference to the [VideoController] instance from `package:media_kit_video`.
  late final VideoController _controller = VideoController(_player);

  /// [List] of all current Responses [LinkResponse] from the stream.
  final List<LinkResponse> _responses = [];

  /// [List] of all current video tracks [VideoTrack] available.

  final List<VideoTrack> _videoTracks = [];

  /// The current playback link.
  LinkResponse? _currentLink;

  /// Hardcoded [List] of all the possible playback speeds
  static const List<double> _playbackSpeeds = [
    0.25,
    0.5,
    0.75,
    1.0,
    1.25,
    1.5,
    2.0
  ];

  /// [bool] which indicates whether the player is playing something right now. Used for autoplay
  bool _playing = false;

  /// [Duration] which is non-null if the source was changed.
  Duration? _lastPosition;

  /// [Duration] pulled from the settings which determines how far to offset the player when skipping forward/backward
  final Duration _seekDuration =
      Duration(seconds: Settings().get(Settings.seekSpeed, 5));

  /// Whether the [PlayerHud] is shown, see [_showHud].
  bool _hudVisible = false;
  Timer? _hudTimer;

  @override
  void initState() {
    super.initState();

    try {
      Future.microtask(() async {
        // Create a [VideoController] instance from `package:media_kit_video`.
        // Pass the [handle] of the [Player] from `package:media_kit` to the [VideoController] constructor.
        widget.stream.asBroadcastStream().listen((event) {
          _responses.add(event);
          _currentLink ??= event; //First element from the stream.

          //Autoplay
          if (!_playing) {
            _changeVideoSource(event);
          }
        }).onError((error, stackTrace) {
          if (!context.mounted) {
            return;
          }

          ScaffoldMessenger.of(context)
              .showSnackBar(errorSnackbar(error.toString()));
          logger.e(error.toString(), error: error, stackTrace: stackTrace);
          if (error is DioException) {
            logger.i(error.response?.realUri);
            logger.i(error.response?.data);
          }
        }); // Display message on error.

        // Listen for video tracks which may be selected.
        _player.stream.tracks.listen((event) {
          _videoTracks.addAll(event.video);
        });

        // Listen to the streams; print occurring errors.
        _player.stream.playing.listen((event) {
          _playing = event;
          // The hud stays while paused, so its timer has to restart on resume.
          if (event && _hudVisible) _showHud();
        });
        // Only needed to restore the player to its previous state. I haven't found another way for now.
        // This unfortunately also applies whenever the stream is switched.
        _player.stream.duration.listen((event) {
          // Load the previous state if possible
          if (Settings().get(Settings.keepPlayback, true) &&
              _lastPosition == null) {
            final Duration? previousState =
                Watchables().getTimestamp(widget.hash);
            if (previousState != null) {
              _player.seek(previousState);
            }
          }
          // Overwrite the previous state if the source was changed.
          if (_lastPosition != null) {
            _player.seek(_lastPosition!);
          }
        });
        // Must be created before opening any media. Otherwise, a separate window will be created.
        setState(() {});
      });
    } catch (e, s) {
      logger.e('An error occurred in the video_player init',
          error: e, stackTrace: s);
    }
  }

  @override
  void dispose() {
    _hudTimer?.cancel();
    // Save the current state if keep_playback is toggled & more than 30 seconds are still left.
    if (Settings().get(Settings.keepPlayback, true) &&
        (_player.state.duration - _player.state.position).inSeconds > 30) {
      Watchables().saveTimestamp(widget.hash, _player.state.position);
    }

    Future.microtask(() async {
      // Release allocated resources back to the system.
      await _player.dispose();
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FocusableActionDetector(
        autofocus: true,
        actions: {
          SpaceIntent: CallbackAction<Intent>(onInvoke: (_) {
            _togglePlaying(player: true);
            _showHud();
            return null;
          }),
          OpenMenuIntent: CallbackAction<Intent>(onInvoke: (_) => _openMenu()),
          SkipBackwardIntent: CallbackAction<Intent>(
              onInvoke: (_) => _movePosition(-_seekDuration)),
          SkipForwardIntent: CallbackAction<Intent>(
              onInvoke: (_) => _movePosition(_seekDuration)),
        },
        shortcuts: {
          const SingleActivator(LogicalKeyboardKey.space): const SpaceIntent(),
          const SingleActivator(LogicalKeyboardKey.arrowLeft):
              const SkipBackwardIntent(),
          const SingleActivator(LogicalKeyboardKey.arrowRight):
              const SkipForwardIntent(),
          if (isMobile) ...const {
            SingleActivator(LogicalKeyboardKey.select): SpaceIntent(),
            SingleActivator(LogicalKeyboardKey.enter): SpaceIntent(),
            SingleActivator(LogicalKeyboardKey.mediaPlayPause): SpaceIntent(),
            SingleActivator(LogicalKeyboardKey.mediaRewind):
                SkipBackwardIntent(),
            SingleActivator(LogicalKeyboardKey.mediaFastForward):
                SkipForwardIntent(),
            SingleActivator(LogicalKeyboardKey.arrowUp): OpenMenuIntent(),
            SingleActivator(LogicalKeyboardKey.arrowDown): OpenMenuIntent(),
            SingleActivator(LogicalKeyboardKey.contextMenu): OpenMenuIntent(),
          },
        },
        child: Stack(
          children: [
            _buildVideo(),
            if (_hudVisible) _buildHud(),
            //  _buildHitArea(), NOTE: Removed for now.
            //SeekBar(player: _player),
            //const SizedBox(height: 32.0),
          ],
        ),
      ),
    );
  }

  void _movePosition(Duration offset) {
    _player.seek(_player.state.position + offset);
    _showHud();
  }

  /// Shows the [PlayerHud] for a few seconds, or as long as the player is paused.
  void _showHud() {
    if (!isMobile || !mounted) return;
    _hudTimer?.cancel();
    _hudTimer = Timer(const Duration(seconds: 3), () {
      if (_player.state.playing) setState(() => _hudVisible = false);
    });
    setState(() => _hudVisible = true);
  }

  Widget _buildHud() {
    return StreamBuilder(
      stream: _player.stream.position,
      builder: (context, snapshot) => PlayerHud(
        title: widget.title,
        playing: _player.state.playing,
        position: _player.state.position,
        duration: _player.state.duration,
      ),
    );
  }

  void _togglePlaying({bool? player}) {
    if (player != null && player) {
      _player.playOrPause();
    }
    _playing = !_playing;
  }

  void _changeVideoSource(final LinkResponse response) async {
    _currentLink = response;
    // I have to do this for now. Unfortunate.
    // Saves the previous position if the position is not null, not the start of the playback.
    final Duration previousPosition = _player.state.position;
    if (previousPosition.inSeconds != 0) {
      _lastPosition = previousPosition;
    }

    await _player.open(Playlist([
      Media(
        response.url,
        httpHeaders: {
          'user-agent': userAgent,
          'referrer': response.referer,
          ...?response.header
        },
      ),
    ]));
    //The player is definitely playing at this point
    _playing = _player.state.playing;
    // Seek to the previous position
    await _player.seek(previousPosition);
  }

  void _changeVideoTrack(final VideoTrack selected) async {
    await _player.setVideoTrack(selected);
  }

  void _changePlaybackSpeed(final double? playbackSpeed) {
    if (playbackSpeed == null) {
      return;
    }
    _player.setRate(playbackSpeed);
  }

  void _changeSubtitle(final internal.Subtitle subtitle) async {
    _player.setSubtitleTrack(SubtitleTrack.uri(subtitle.url,
        title: subtitle.name, language: subtitle.language));
  }

  Widget _buildVideo() {
    return MaterialDesktopVideoControlsTheme(
      normal: MaterialDesktopVideoControlsThemeData(
        // Modify theme options:
        buttonBarButtonSize: 24.0,
        buttonBarButtonColor: Colors.white,
        // Modify top button bar:
        topButtonBar: [
          _buildBackButton(),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              widget.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600),
            ),
          ),
          _buildMenuButton(),
        ],
        seekBarPositionColor: Theme.of(context).colorScheme.primary,
        seekBarThumbColor: Theme.of(context).colorScheme.primary,
      ),
      fullscreen: const MaterialDesktopVideoControlsThemeData(
        // Modify theme options:
        displaySeekBar: false,
        automaticallyImplySkipNextButton: false,
        automaticallyImplySkipPreviousButton: false,
      ),
      child: Scaffold(
        body: Video(
          controller: _controller,
          wakelock: Settings().get(Settings.wakelock, true),
        ),
      ),
    );
  }

  Widget _buildMenuButton() {
    return MaterialDesktopCustomButton(
      icon: const Icon(Icons.tune),
      onPressed: _openMenu,
    );
  }

  Future<void> _openMenu() => _showSheet((_) => _buildMenuList());

  Widget _buildBackButton() {
    return const BackButton(color: Colors.white);
  }

  Future<T?> _showSheet<T>(WidgetBuilder builder) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 520, maxHeight: 420),
      builder: builder,
    );
  }

  Widget _buildMenuList() {
    return OptionsDialog(options: [
      OptionItem(
          onTap: () async {
            // Pop old material dialog
            Navigator.pop(context);
            _changePlaybackSpeed(await _showSheet<double>((_) =>
                const PlaybackSpeedDialog(
                    speeds: _playbackSpeeds, selected: 1.0)));
          },
          iconData: Icons.speed_outlined,
          title: 'Playback Speed'),
      OptionItem(
          onTap: () async {
            Navigator.pop(context);
            await _showSheet((_) => _buildStreamerList());
          },
          iconData: Icons.video_collection,
          title: 'Stream Source'),
      OptionItem(
          onTap: () async {
            Navigator.pop(context);
            await _showSheet((_) => _buildVideoTracksList());
          },
          iconData: Icons.fullscreen,
          title: 'Video track'),
      OptionItem(
          onTap: () async {
            Navigator.pop(context);
            await _showSheet((_) => _buildSubtitleList());
          },
          iconData: Icons.subtitles,
          title: 'Subtitles'),
      // Mobile pickers don't return a writable path, which the downloaders need.
      if (!isMobile)
        OptionItem(
            onTap: () async {
              Navigator.pop(context);
              //Pause the player
              _togglePlaying(player: true);

              // Only creates the empty target file, the downloader fills it.
              final Uri? result = await FilePicker.saveFile(
                dialogTitle: 'Please select where to save the file.',
                fileName: '${widget.title.cleanWindows}.mp4',
                bytes: Uint8List(0),
              );

              // Dialog has been aborted
              if (result == null || _currentLink == null) {
                return;
              }

              //Show notification
              LocalNotification(
                title: "Download",
                body: "Starting to download",
              ).show();

              Downloaders()
                  .getDownloader(_currentLink!, result.toFilePath())
                  ?.download(
                    (p0) => logger.i('Downloading with process $p0'),
                  )
                  .onError((error, stackTrace) => LocalNotification(
                          title: "Download", body: error.toString())
                      .show());
            },
            iconData: Icons.download,
            title: 'Download')
    ]);
  }

  // List view from all possible stream options
  Widget _buildStreamerList() {
    final List<OptionItem> options = _responses
        .map((e) => OptionItem(
              onTap: () {
                Navigator.pop(context);
                _changeVideoSource(e);
              },
              title:
                  e.title != null ? '${e.title}/${e.mediaQuality.name}' : 'N/A',
              iconData: Icons.video_collection,
            ))
        .toList();
    return OptionsDialog(options: options);
  }

  Widget _buildVideoTracksList() {
    final List<OptionItem> options = _videoTracks
        .map((e) => OptionItem(
              onTap: () {
                Navigator.pop(context);
                _changeVideoTrack(e);
              },
              title: '${e.title}/${e.id}',
              iconData: Icons.video_collection,
            ))
        .toList();
    return OptionsDialog(options: options);
  }

  // List view from all possible subtitle options
  Widget _buildSubtitleList() {
    if (_currentLink?.subtitles == null) {
      return OptionsDialog(options: List.empty());
    }

    final List<OptionItem> options = _currentLink!.subtitles!
        .map((e) => OptionItem(
              onTap: () {
                Navigator.pop(context);
                _changeSubtitle(e);
              },
              title: '${e.name} - ${e.language}',
              iconData: Icons.subtitles,
            ))
        .toList();
    return OptionsDialog(options: options);
  }
}
