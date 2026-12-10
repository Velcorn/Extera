import 'package:material_ui/material_ui.dart';

/// Colors of the Dracula theme specification (https://draculatheme.com).
abstract class DraculaColors {
  static const Color background = Color(0xFF282A36);
  static const Color backgroundDark = Color(0xFF21222C);
  static const Color backgroundDarker = Color(0xFF191A21);
  static const Color currentLine = Color(0xFF44475A);
  static const Color foreground = Color(0xFFF8F8F2);
  static const Color comment = Color(0xFF6272A4);
  static const Color cyan = Color(0xFF8BE9FD);
  static const Color green = Color(0xFF50FA7B);
  static const Color orange = Color(0xFFFFB86C);
  static const Color pink = Color(0xFFFF79C6);
  static const Color purple = Color(0xFFBD93F9);
  static const Color red = Color(0xFFFF5555);
  static const Color yellow = Color(0xFFF1FA8C);
}

/// Dark color scheme based on the Dracula palette. With [pureBlack] the
/// surfaces are black for AMOLED screens while the accents stay Dracula.
ColorScheme draculaColorScheme({bool pureBlack = false}) {
  final base = ColorScheme.fromSeed(
    seedColor: DraculaColors.purple,
    brightness: Brightness.dark,
  );

  return base.copyWith(
    primary: DraculaColors.purple,
    onPrimary: DraculaColors.background,
    primaryContainer: const Color(0xFF4F3D7D),
    onPrimaryContainer: DraculaColors.foreground,
    inversePrimary: const Color(0xFF6E4FB3),
    secondary: DraculaColors.pink,
    onSecondary: DraculaColors.background,
    secondaryContainer: DraculaColors.currentLine,
    onSecondaryContainer: DraculaColors.foreground,
    tertiary: DraculaColors.cyan,
    onTertiary: DraculaColors.background,
    tertiaryContainer: const Color(0xFF2B4F5C),
    onTertiaryContainer: DraculaColors.foreground,
    error: DraculaColors.red,
    onError: DraculaColors.background,
    errorContainer: const Color(0xFF5C2B33),
    onErrorContainer: DraculaColors.foreground,
    onSurface: DraculaColors.foreground,
    onSurfaceVariant: const Color(0xFFC5C8D8),
    outline: DraculaColors.comment,
    outlineVariant: DraculaColors.currentLine,
    inverseSurface: DraculaColors.foreground,
    onInverseSurface: DraculaColors.background,
    surfaceTint: DraculaColors.purple,
    shadow: Colors.black,
    scrim: Colors.black,
    surface: pureBlack ? Colors.black : DraculaColors.background,
    surfaceDim: pureBlack ? Colors.black : DraculaColors.backgroundDark,
    surfaceBright: pureBlack
        ? DraculaColors.backgroundDark
        : DraculaColors.currentLine,
    surfaceContainerLowest: pureBlack
        ? Colors.black
        : DraculaColors.backgroundDarker,
    surfaceContainerLow: pureBlack
        ? const Color(0xFF0B0B0F)
        : DraculaColors.backgroundDark,
    surfaceContainer: pureBlack
        ? const Color(0xFF121218)
        : const Color(0xFF2E303E),
    surfaceContainerHigh: pureBlack
        ? const Color(0xFF1A1B22)
        : const Color(0xFF363848),
    surfaceContainerHighest: pureBlack
        ? DraculaColors.backgroundDark
        : DraculaColors.currentLine,
  );
}
