import 'package:material_ui/material_ui.dart';
import 'package:viddroid/constants.dart';

const Color _accent = Color(0xFF4C8DFF);
const Color _background = Color(0xFF0E0F13);
const Color _muted = Color(0xFFA4A7B3);

/// Corner radius of posters, episodes and other cards.
const double cardRadius = 10;

/// The app is always dark, so that posters and backdrops stand out.
ThemeData buildAppTheme() {
  final ColorScheme colors =
      ColorScheme.fromSeed(seedColor: _accent, brightness: Brightness.dark)
          .copyWith(
    primary: _accent,
    onPrimary: Colors.white,
    surface: _background,
    onSurface: const Color(0xFFF3F4F7),
    onSurfaceVariant: _muted,
    surfaceContainerLow: const Color(0xFF17181E),
    surfaceContainer: const Color(0xFF17181E),
    surfaceContainerHigh: const Color(0xFF1F2128),
    surfaceContainerHighest: const Color(0xFF2A2D36),
    outlineVariant: const Color(0xFF2A2D36),
  );

  // The defaults are barely visible on a TV. Must differ from selected items.
  final Color? focus = isMobile ? Colors.white.withValues(alpha: 0.3) : null;
  final WidgetStateProperty<Color?> focusOverlay =
      WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.focused) ? focus : null);

  OutlineInputBorder inputBorder(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(cardRadius),
        borderSide: BorderSide(color: color, width: 2),
      );

  // Component styles replace the default ones, so they need its font family.
  final TextStyle text = ThemeData(brightness: Brightness.dark)
      .textTheme
      .bodyMedium!
      .copyWith(color: colors.onSurface);

  return ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    scaffoldBackgroundColor: _background,
    focusColor: focus,
    appBarTheme: AppBarTheme(
      backgroundColor: _background,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.copyWith(fontSize: 22, fontWeight: FontWeight.w700),
    ),
    iconButtonTheme:
        IconButtonThemeData(style: ButtonStyle(overlayColor: focusOverlay)),
    switchTheme: SwitchThemeData(overlayColor: focusOverlay),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        iconColor: Colors.black,
        iconSize: 24,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
        textStyle: text.copyWith(fontSize: 16, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(cardRadius)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainerHigh,
      hintStyle: const TextStyle(color: _muted),
      prefixIconColor: _muted,
      border: inputBorder(Colors.transparent),
      enabledBorder: inputBorder(Colors.transparent),
      focusedBorder: inputBorder(Colors.white70),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: colors.surfaceContainerHigh,
      selectedColor: Colors.white,
      showCheckmark: false,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ),
    cardTheme: CardThemeData(
      color: colors.surfaceContainer,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius)),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: _background,
      indicatorColor: _accent.withValues(alpha: 0.25),
      selectedIconTheme: const IconThemeData(color: _accent),
      unselectedIconTheme: const IconThemeData(color: _muted),
      selectedLabelTextStyle:
          text.copyWith(fontSize: 12, fontWeight: FontWeight.w600),
      unselectedLabelTextStyle: text.copyWith(color: _muted, fontSize: 12),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surfaceContainer,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: colors.surfaceContainerHighest,
      contentTextStyle: text,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius)),
    ),
  );
}
