import 'package:material_ui/material_ui.dart';

/// Warm, calm Material 3 palette built around soft oranges and peaches.
class AppTheme {
  AppTheme._();

  static const Color seedPeach = Color(0xFFD96B43);
  static const Color warmCream = Color(0xFFFFF9F5);
  static const Color warmCreamContainer = Color(0xFFFFEFE5);
  static const Color warmInk = Color(0xFF2B1E18);

  static const Color darkEspresso = Color(0xFF17120F);
  static const Color darkCard = Color(0xFF231B17);
  static const Color darkCardHigh = Color(0xFF2E241E);

  /// Light theme with warm cream surfaces and soft peach accents.
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: seedPeach,
      brightness: Brightness.light,
      surface: warmCream,
    ).copyWith(
      primary: const Color(0xFFD4633B),
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFFFDCCB),
      onPrimaryContainer: const Color(0xFF421807),
      secondary: const Color(0xFFE39A64),
      secondaryContainer: const Color(0xFFFFE8D6),
      onSecondaryContainer: const Color(0xFF3E2310),
      surfaceContainerLow: Colors.white,
      surfaceContainer: warmCreamContainer,
      surfaceContainerHigh: const Color(0xFFFBE4D6),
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
      secondaryContainer: const Color(0xFF423026),
      onSecondaryContainer: const Color(0xFFFFE8D6),
      surfaceContainerLow: darkCard,
      surfaceContainer: darkCard,
      surfaceContainerHigh: darkCardHigh,
    );

    return _buildTheme(scheme, Brightness.dark, darkEspresso);
  }

  static ThemeData _buildTheme(
    ColorScheme scheme,
    Brightness brightness,
    Color scaffoldBg,
  ) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
      scaffoldBackgroundColor: scaffoldBg,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: isDark ? darkCard : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: isDark ? 0.35 : 0.45),
          ),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? darkCardHigh : const Color(0xFFFFF4ED),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? darkCard : Colors.white,
        indicatorColor: scheme.primaryContainer,
        elevation: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
    );
  }
}
