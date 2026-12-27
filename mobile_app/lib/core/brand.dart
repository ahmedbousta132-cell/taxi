import 'package:material_ui/material_ui.dart';

class BrandPalette {
  const BrandPalette({
    required this.isDark,
    required this.heroImage,
    required this.scaffoldBg,
    required this.surface,
    required this.surfaceElevated,
    required this.border,
    required this.primary,
    required this.primaryStrong,
    required this.onPrimary,
    required this.secondary,
    required this.textPrimary,
    required this.textMuted,
    required this.accentSoft,
    required this.whatsappGreen,
  });

  final bool isDark;
  final String heroImage;
  final Color scaffoldBg;
  final Color surface;
  final Color surfaceElevated;
  final Color border;
  final Color primary;
  final Color primaryStrong;
  final Color onPrimary;
  final Color secondary;
  final Color textPrimary;
  final Color textMuted;
  final Color accentSoft;
  final Color whatsappGreen;

  static const String brandName = 'City Taxis';
  static const String shortBadge = 'CT';
  static const String domain = 'taxiscity.ch';
  static const String submitEndpoint = 'https://taxiscity.ch/api/submit.php';
  static const String phoneDisplay = '+41 78 719 44 44';
  static const String phoneDial = '+41787194444';
  static const String whatsappDigits = '41787194444';
  static const String bookingEmail = 'swisstaxibooking@gmail.com';

  String get name => brandName;

  /// Nocturne Luxe — City Taxis Dark Mode (#060607 / #E8C88A)
  static const BrandPalette dark = BrandPalette(
    isDark: true,
    heroImage: 'assets/images/citytaxis_hero.jpg',
    scaffoldBg: Color(0xFF060607),
    surface: Color(0xFF0E1015),
    surfaceElevated: Color(0xFF151822),
    border: Color(0xFF232836),
    primary: Color(0xFFE8C88A),
    primaryStrong: Color(0xFFC99B52),
    onPrimary: Color(0xFF0A0A0C),
    secondary: Color(0xFFF4E6C8),
    textPrimary: Color(0xFFECE7DC),
    textMuted: Color(0xFF98A0B0),
    accentSoft: Color(0x26E8C88A),
    whatsappGreen: Color(0xFF25D366),
  );

  /// Suisse Executive Clair — Light Mode (#F6F4EF / #123047 / #EBA43C)
  static const BrandPalette light = BrandPalette(
    isDark: false,
    heroImage: 'assets/images/geneva_airport.jpg',
    scaffoldBg: Color(0xFFF6F4EF),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFFAF8F3),
    border: Color(0xFFE5DFD3),
    primary: Color(0xFFEBA43C),
    primaryStrong: Color(0xFFD98A24),
    onPrimary: Color(0xFF101820),
    secondary: Color(0xFF123047),
    textPrimary: Color(0xFF191B21),
    textMuted: Color(0xFF5C6470),
    accentSoft: Color(0x24EBA43C),
    whatsappGreen: Color(0xFF1DAA54),
  );

  static BrandPalette of({required bool isDark}) => isDark ? dark : light;

  ThemeData toThemeData() {
    final brightness = isDark ? Brightness.dark : Brightness.light;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      secondary: secondary,
      onSecondary: isDark ? const Color(0xFF0A0A0C) : Colors.white,
      error: const Color(0xFFDC2626),
      onError: Colors.white,
      surface: surface,
      onSurface: textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBg,
      cardColor: surface,
      dividerColor: border,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceElevated,
        hintStyle: TextStyle(color: textMuted, fontSize: 14),
        labelStyle: TextStyle(color: textMuted, fontSize: 13),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFEF4444)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14.5,
            letterSpacing: 0.2,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor:
            isDark ? const Color(0xFF1A1E2B) : const Color(0xFF123047),
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 13.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
