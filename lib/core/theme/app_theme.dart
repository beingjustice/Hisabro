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

  static ThemeData get light => _build(_light);

  /// [base] with blue in place of green, for the Personal space.
  static ThemeData personal(ThemeData base) => _build(
    base.brightness == Brightness.light
        ? _light.copyWith(
            primary: const Color(0xFF1F5FA8),
            primaryContainer: const Color(0xFF143257),
            secondary: const Color(0xFF1F5FA8),
            secondaryContainer: const Color(0xFFE1ECF9),
            onSecondaryContainer: const Color(0xFF17487F),
          )
        : _dark.copyWith(
            primary: const Color(0xFF82B4EE),
            onPrimary: const Color(0xFF0A2340),
            primaryContainer: const Color(0xFF17304F),
            secondary: const Color(0xFF82B4EE),
            onSecondary: const Color(0xFF0A2340),
            secondaryContainer: const Color(0xFF1C2D42),
            onSecondaryContainer: const Color(0xFFA3CAF5),
          ),
  );
  static ThemeData get dark => _build(_dark);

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
