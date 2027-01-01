import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:local_notifier/local_notifier.dart';
import 'package:media_kit/media_kit.dart';
import 'package:viddroid/android_tv/main_view_android.dart';
import 'package:viddroid/constants.dart';
import 'package:viddroid/scripting/scripts.dart';
import 'package:viddroid/theme.dart';
import 'package:viddroid/util/setting/settings.dart';
import 'package:viddroid/util/watchable/watchables.dart';
import 'package:viddroid/views/main_view.dart';
import 'package:viddroid/widgets/custom_scroll_behaviour.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  await Settings().init();
  await Watchables().init();
  // Not awaited, the app must start no matter what the scripts do.
  unawaited(Scripts().start());

  /// Local notifier does not work for the web, obviously
  await localNotifier.setup(
    appName: 'Viddroid',
    // The parameter shortcutPolicy only works on Windows
    shortcutPolicy: ShortcutPolicy.requireCreate,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  /// Up / down must leave text fields, which keep the focus by default.
  static const Map<ShortcutActivator, Intent> _dpadShortcuts = {
    SingleActivator(LogicalKeyboardKey.arrowUp):
        DirectionalFocusIntent(TraversalDirection.up, ignoreTextFields: false),
    SingleActivator(LogicalKeyboardKey.arrowDown): DirectionalFocusIntent(
        TraversalDirection.down,
        ignoreTextFields: false),
  };

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Viddroid',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      scrollBehavior: CustomScrollBehaviour(),
      builder: (_, child) => isMobile
          ? Shortcuts(shortcuts: _dpadShortcuts, child: child!)
          : child!,
      home: isMobile
          ? const AndroidMainView(title: 'Viddroid')
          : const MainView(title: 'Viddroid'),
    );
  }
}
