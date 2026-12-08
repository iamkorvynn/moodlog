import 'package:material_ui/material_ui.dart';

/// Warm, gentle Material 3 journal palette aligned with the MoodLog Stitch design system.
class AppTheme {
  AppTheme._();

  static const Color seedPeach = Color(0xFFD96B43);
  static const Color warmCream = Color(0xFFFFF9F5);
  static const Color warmCreamContainer = Color(0xFFFFEFE5);
  static const Color warmCreamLow = Color(0xFFF9F2EE);
  static const Color warmPeachTint = Color(0xFFFFE6D9);
  static const Color warmInk = Color(0xFF2B1E18);
  static const Color warmMutedInk = Color(0xFF7A6358);
  static const Color warmOutline = Color(0xFFEEDAD0);

  static const Color darkEspresso = Color(0xFF17120F);
  static const Color darkCard = Color(0xFF231B17);
  static const Color darkCardHigh = Color(0xFF2E241E);
  static const Color darkCreamText = Color(0xFFF7ECE5);
  static const Color darkMutedText = Color(0xFFB8A398);

  /// Soft ambient card shadow matching the Stitch warm journal elevation.
  static List<BoxShadow> softCardShadow(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.28),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ];
    }
    return [
      BoxShadow(
        color: warmInk.withValues(alpha: 0.06),
        blurRadius: 16,
        offset: const Offset(0, 4),
      ),
    ];
  }

  /// Light theme with warm cream surfaces, peach accents, and warm ink text.
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: seedPeach,
      brightness: Brightness.light,
      surface: warmCream,
    ).copyWith(
      primary: seedPeach,
      onPrimary: Colors.white,
      primaryContainer: warmPeachTint,
      onPrimaryContainer: const Color(0xFF421807),
      secondary: const Color(0xFFE39A64),
      secondaryContainer: warmPeachTint,
      onSecondaryContainer: const Color(0xFF4F2B1D),
      tertiary: const Color(0xFFD9A64E),
      tertiaryContainer: const Color(0xFFFDF1D8),
      onTertiaryContainer: const Color(0xFF563E10),
      onSurface: warmInk,
      onSurfaceVariant: warmMutedInk,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: warmCreamLow,
      surfaceContainer: warmCreamContainer,
      surfaceContainerHigh: const Color(0xFFFBE4D6),
      outlineVariant: warmOutline,
      error: const Color(0xFFB85042),
    );

    return _buildTheme(scheme, Brightness.light, warmCream);
  }

  /// Dark-friendly warm espresso theme.
  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: seedPeach,
      brightness: Brightness.dark,
      surface: darkEspresso,
    ).copyWith(
      primary: const Color(0xFFF4A27E),
      onPrimary: const Color(0xFF3A1608),
      primaryContainer: const Color(0xFF5A2B18),
      onPrimaryContainer: const Color(0xFFFFDCCB),
      secondary: const Color(0xFFE6B68A),
      secondaryContainer: const Color(0xFF3E2B22),
      onSecondaryContainer: const Color(0xFFFFE8D6),
      tertiary: const Color(0xFFE8C170),
      tertiaryContainer: const Color(0xFF3E321D),
      onTertiaryContainer: const Color(0xFFFDF1D8),
      onSurface: darkCreamText,
      onSurfaceVariant: darkMutedText,
      surfaceContainerLowest: darkCard,
      surfaceContainerLow: darkCard,
      surfaceContainer: darkCard,
      surfaceContainerHigh: darkCardHigh,
      outlineVariant: const Color(0xFF3D3029),
      error: const Color(0xFFE57373),
    );

    return _buildTheme(scheme, Brightness.dark, darkEspresso);
  }

  static ThemeData _buildTheme(
    ColorScheme scheme,
    Brightness brightness,
    Color scaffoldBg,
  ) {
    final isDark = brightness == Brightness.dark;
    final baseTextTheme = ThemeData(
      useMaterial3: true,
      brightness: brightness,
    ).textTheme;

    final textTheme = baseTextTheme
        .copyWith(
          headlineSmall: baseTextTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
          titleLarge: baseTextTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
          ),
          titleMedium: baseTextTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.1,
          ),
          titleSmall: baseTextTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          bodyMedium: baseTextTheme.bodyMedium?.copyWith(height: 1.4),
          labelLarge: baseTextTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        )
        .apply(
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
      scaffoldBackgroundColor: scaffoldBg,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        elevation: isDark ? 0 : 1,
        shadowColor: warmInk.withValues(alpha: 0.08),
        color: isDark ? darkCard : Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: isDark ? 0.35 : 0.6),
          ),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: isDark ? 0.35 : 0.6),
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? darkCardHigh : warmCreamLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: isDark ? 0.4 : 0.7),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: isDark ? 0.4 : 0.65),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? darkCard : warmCream,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        shape: const StadiumBorder(),
        elevation: 2,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: scheme.primaryContainer,
          selectedForegroundColor: scheme.primary,
          shape: const StadiumBorder(),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark ? darkCard : Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }
}
