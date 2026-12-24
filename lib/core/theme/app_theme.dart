import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';

abstract final class Insets {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

abstract final class Corners {
  static const card = 20.0;
  static const control = 14.0;
  static const badge = 13.0;
}

/// The colours a space can have. The names are stored, so they must not change.
enum Accent {
  green(Color(0xFF1F6F5C), Color(0xFF6FBFA9)),
  blue(Color(0xFF1F5FA8), Color(0xFF82B4EE)),
  violet(Color(0xFF6A4BB0), Color(0xFFB9A3F0)),
  rose(Color(0xFFB03A66), Color(0xFFF09DB8)),
  orange(Color(0xFFA8501C), Color(0xFFF0A878)),
  gold(Color(0xFF7E6410), Color(0xFFDDBF62)),
  teal(Color(0xFF0F6E84), Color(0xFF78C4D8)),
  slate(Color(0xFF4A5768), Color(0xFFAEBACB));

  const Accent(this.light, this.dark);
  final Color light;
  final Color dark;

  Color of(Brightness brightness) =>
      brightness == Brightness.light ? light : dark;
}

/// Neutral page, white cards, one green accent.
abstract final class AppTheme {
  static const _light = ColorScheme.light(
    primary: Color(0xFF1F6F5C),
    onPrimary: Colors.white,
    primaryContainer: Color(0xFF15392F),
    onPrimaryContainer: Colors.white,
    secondary: Color(0xFF1F6F5C),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFE3F0EC),
    onSecondaryContainer: Color(0xFF17574A),
    surface: Color(0xFFF6F7F8),
    onSurface: Color(0xFF1C1E21),
    onSurfaceVariant: Color(0xFF666B72),
    surfaceContainerLow: Color(0xFFF6F7F8),
    surfaceContainer: Colors.white,
    surfaceContainerHigh: Colors.white,
    surfaceContainerHighest: Color(0xFFEBEEF0),
    outline: Color(0xFFC9CCD1),
    outlineVariant: Color(0xFFE8EAED),
    error: Color(0xFFB3392F),
  );

  static const _dark = ColorScheme.dark(
    primary: Color(0xFF6FBFA9),
    onPrimary: Color(0xFF0B2A22),
    primaryContainer: Color(0xFF17332B),
    onPrimaryContainer: Color(0xFFF2F3F5),
    secondary: Color(0xFF6FBFA9),
    onSecondary: Color(0xFF0B2A22),
    secondaryContainer: Color(0xFF1D342D),
    onSecondaryContainer: Color(0xFF93D3C1),
    surface: Color(0xFF0F1012),
    onSurface: Color(0xFFF2F3F5),
    onSurfaceVariant: Color(0xFFA2A7AE),
    surfaceContainerLow: Color(0xFF16181A),
    surfaceContainer: Color(0xFF1D2023),
    surfaceContainerHigh: Color(0xFF212427),
    surfaceContainerHighest: Color(0xFF2A2D31),
    outline: Color(0xFF44484E),
    outlineVariant: Color(0xFF303438),
    error: Color(0xFFE58A80),
  );

  /// Bundled, because some phones have no font of this name and would then use
  /// Kalpurush for Latin text too.
  static const fontFamily = 'Roboto';

  /// Bangla letters and digits. Kalpurush has one weight, so bold is drawn from
  /// it.
  static const fontFallback = ['Kalpurush'];

  static ThemeData get light => tinted(Accent.green, Brightness.light);
  static ThemeData get dark => tinted(Accent.green, Brightness.dark);

  /// Kept, because making a theme takes long enough to delay a frame. The
  /// language counts, since Bangla text is drawn larger.
  static final _tinted = <(Accent, Brightness, bool), ThemeData>{};

  /// The theme with [accent] in place of green, for the pages of one space.
  static ThemeData tinted(Accent accent, Brightness brightness) =>
      _tinted[(accent, brightness, L10n.isBangla)] ??= _tint(
        accent,
        brightness,
      );

  static ThemeData _tint(Accent accent, Brightness brightness) {
    final isLight = brightness == Brightness.light;
    if (accent == Accent.green) return _build(isLight ? _light : _dark);
    final color = accent.of(brightness);
    Color mix(Color other, double amount) => Color.lerp(color, other, amount)!;
    return _build(
      isLight
          ? _light.copyWith(
              primary: color,
              primaryContainer: mix(Colors.black, 0.48),
              secondary: color,
              secondaryContainer: mix(Colors.white, 0.87),
              onSecondaryContainer: mix(Colors.black, 0.22),
            )
          : _dark.copyWith(
              primary: color,
              onPrimary: mix(Colors.black, 0.8),
              primaryContainer: mix(_dark.surface, 0.76),
              secondary: color,
              onSecondary: mix(Colors.black, 0.8),
              secondaryContainer: mix(_dark.surface, 0.8),
              onSecondaryContainer: mix(Colors.white, 0.25),
            ),
    );
  }

  /// Letter spacing would pull joined Bangla letters apart, and Bangla looks
  /// smaller than Latin at the same size.
  static TextTheme _joined(TextTheme t) => TextTheme(
    displayLarge: t.displayLarge?.copyWith(letterSpacing: 0),
    displayMedium: t.displayMedium?.copyWith(letterSpacing: 0),
    displaySmall: t.displaySmall?.copyWith(letterSpacing: 0),
    headlineLarge: t.headlineLarge?.copyWith(letterSpacing: 0),
    headlineMedium: t.headlineMedium?.copyWith(letterSpacing: 0),
    headlineSmall: t.headlineSmall?.copyWith(letterSpacing: 0),
    titleLarge: t.titleLarge?.copyWith(letterSpacing: 0),
    titleMedium: t.titleMedium?.copyWith(letterSpacing: 0),
    titleSmall: t.titleSmall?.copyWith(letterSpacing: 0),
    bodyLarge: t.bodyLarge?.copyWith(letterSpacing: 0),
    bodyMedium: t.bodyMedium?.copyWith(letterSpacing: 0),
    bodySmall: t.bodySmall?.copyWith(letterSpacing: 0, fontSize: 13),
    labelLarge: t.labelLarge?.copyWith(letterSpacing: 0),
    labelMedium: t.labelMedium?.copyWith(letterSpacing: 0, fontSize: 13),
    labelSmall: t.labelSmall?.copyWith(letterSpacing: 0, fontSize: 12.5),
  );

  static ThemeData _build(ColorScheme scheme) {
    final control = BorderRadius.circular(Corners.control);
    final controlShape = RoundedRectangleBorder(borderRadius: control);
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: control,
          borderSide: BorderSide(color: color, width: width),
        );
    final buttonText = TextStyle(
      fontFamily: fontFamily,
      fontFamilyFallback: fontFallback,
      fontSize: 15,
      fontWeight: FontWeight.w600,
    );
    final base = ThemeData(
      colorScheme: scheme,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFallback,
    );
    final text = L10n.isBangla ? _joined(base.textTheme) : base.textTheme;
    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: text.copyWith(
        displaySmall: text.displaySmall?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: L10n.isBangla ? 0 : -0.5,
        ),
        titleLarge: text.titleLarge?.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: text.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
        ),
        titleSmall: text.titleSmall?.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontFamilyFallback: fontFallback,
          color: scheme.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainer,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Corners.card),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurfaceVariant,
        selectedColor: scheme.primary,
        titleTextStyle: text.bodyLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w500,
          letterSpacing: 0,
        ),
        subtitleTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
          fontSize: L10n.isBangla ? 14 : 13,
          letterSpacing: 0,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainer,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Insets.md,
          vertical: 18,
        ),
        border: border(scheme.outlineVariant),
        enabledBorder: border(scheme.outlineVariant),
        focusedBorder: border(scheme.primary, 1.5),
        errorBorder: border(scheme.error),
        focusedErrorBorder: border(scheme.error, 1.5),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainer,
        selectedColor: scheme.secondaryContainer,
        side: BorderSide(color: scheme.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        labelStyle: text.bodyMedium?.copyWith(color: scheme.onSurface),
        secondaryLabelStyle: text.bodyMedium?.copyWith(
          color: scheme.onSecondaryContainer,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: IconThemeData(color: scheme.onSurfaceVariant, size: 18),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: scheme.surfaceContainer,
          foregroundColor: scheme.onSurfaceVariant,
          selectedBackgroundColor: scheme.secondaryContainer,
          selectedForegroundColor: scheme.onSecondaryContainer,
          side: BorderSide(color: scheme.outlineVariant),
          shape: controlShape,
          minimumSize: const Size(0, 48),
          textStyle: buttonText.copyWith(fontSize: 14),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          shape: controlShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          backgroundColor: scheme.surfaceContainer,
          side: BorderSide(color: scheme.outlineVariant),
          shape: controlShape,
          textStyle: buttonText,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        dragHandleColor: scheme.outline,
        dragHandleSize: const Size(36, 4),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
