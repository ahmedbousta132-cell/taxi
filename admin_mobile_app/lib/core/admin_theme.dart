import 'package:material_ui/material_ui.dart';

enum TaxiSourceBrand { cityTaxis, taxiDrive }

extension TaxiSourceBrandX on TaxiSourceBrand {
  String get name =>
      this == TaxiSourceBrand.cityTaxis ? 'City Taxis' : 'Taxi Drive';
  String get shortBadge => this == TaxiSourceBrand.cityTaxis ? 'CT' : 'TD';
  String get adminEndpoint => this == TaxiSourceBrand.cityTaxis
      ? 'https://taxiscity.ch/admin.php'
      : 'https://taxidrive.ch/admin.php';
}

class AdminPalette {
  const AdminPalette({
    required this.isDark,
    required this.scaffoldBg,
    required this.surface,
    required this.surfaceSub,
    required this.border,
    required this.primary,
    required this.primaryStrong,
    required this.onPrimary,
    required this.secondary,
    required this.textPrimary,
    required this.textMuted,
    required this.accentSoft,
    required this.highlightBg,
    required this.highlightBorder,
    required this.highlightText,
  });

  final bool isDark;
  final Color scaffoldBg;
  final Color surface;
  final Color surfaceSub;
  final Color border;
  final Color primary;
  final Color primaryStrong;
  final Color onPrimary;
  final Color secondary;
  final Color textPrimary;
  final Color textMuted;
  final Color accentSoft;
  final Color highlightBg;
  final Color highlightBorder;
  final Color highlightText;

  static const AdminPalette dark = AdminPalette(
    isDark: true,
    scaffoldBg: Color(0xFF08090C),
    surface: Color(0xFF111319),
    surfaceSub: Color(0xFF0B0C10),
    border: Color(0xFF232732),
    primary: Color(0xFFE8C88A),
    primaryStrong: Color(0xFFD4AF37),
    onPrimary: Color(0xFF08090C),
    secondary: Color(0xFF2563EB),
    textPrimary: Color(0xFFF1F5F9),
    textMuted: Color(0xFF94A3B8),
    accentSoft: Color(0x26E8C88A),
    highlightBg: Color(0xFF111520),
    highlightBorder: Color(0xFF2A3346),
    highlightText: Color(0xFF38BDF8),
  );

  static const AdminPalette light = AdminPalette(
    isDark: false,
    scaffoldBg: Color(0xFFF6F4EF),
    surface: Color(0xFFFFFFFF),
    surfaceSub: Color(0xFFFAF8F3),
    border: Color(0xFFE5DFD3),
    primary: Color(0xFFEBA43C),
    primaryStrong: Color(0xFFD98A24),
    onPrimary: Color(0xFF101820),
    secondary: Color(0xFF123047),
    textPrimary: Color(0xFF191B21),
    textMuted: Color(0xFF5C6470),
    accentSoft: Color(0x24EBA43C),
    highlightBg: Color(0xFFEFF6FF),
    highlightBorder: Color(0xFFBFDBFE),
    highlightText: Color(0xFF123047),
  );

  static AdminPalette of({required bool isDark}) => isDark ? dark : light;

  ThemeData toThemeData() {
    final brightness = isDark ? Brightness.dark : Brightness.light;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: scaffoldBg,
      cardColor: surface,
      dividerColor: border,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: primary,
        onPrimary: onPrimary,
        secondary: secondary,
        onSecondary: Colors.white,
        error: const Color(0xFFDC2626),
        onError: Colors.white,
        surface: surface,
        onSurface: textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor:
            isDark ? const Color(0xFF1E2430) : const Color(0xFF123047),
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
