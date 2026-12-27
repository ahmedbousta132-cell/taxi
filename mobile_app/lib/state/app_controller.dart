import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/brand.dart';
import '../core/i18n.dart';
import '../services/taxi_api_service.dart';

class BookingPrefill {
  const BookingPrefill({
    this.pickupAddress,
    this.pickupCity,
    this.destination,
    this.vehicle,
    this.notes,
    this.rideCategory,
    required this.nonce,
  });

  final String? pickupAddress;
  final String? pickupCity;
  final String? destination;
  final String? vehicle;
  final String? notes;
  final String? rideCategory;
  final int nonce;
}

class AppController extends ChangeNotifier {
  AppController({TaxiApiService? apiService})
      : api = apiService ?? TaxiApiService();

  final TaxiApiService api;

  static const _kDarkMode = 'city_taxis_dark_mode';
  static const _kLang = 'city_taxis_lang';
  static const _kUserName = 'city_taxis_user_name';
  static const _kUserCc = 'city_taxis_user_cc';
  static const _kUserPhone = 'city_taxis_user_phone';
  static const _kUserEmail = 'city_taxis_user_email';

  bool _isDarkMode = true; // City Taxis signature Dark mode by default
  AppLang _lang = AppLang.fr;
  int _tabIndex = 0;

  // Saved client profile for faster repeat booking
  String savedName = '';
  String savedCountryCode = '+41';
  String savedPhone = '';
  String savedEmail = '';

  BookingPrefill? _bookingPrefill;
  BookingPrefill? _quotePrefill;
  int _prefillCounter = 0;

  bool get isDarkMode => _isDarkMode;
  BrandPalette get palette => BrandPalette.of(isDark: _isDarkMode);
  AppLang get lang => _lang;
  S get strings => S(_lang);
  int get tabIndex => _tabIndex;
  BookingPrefill? get bookingPrefill => _bookingPrefill;
  BookingPrefill? get quotePrefill => _quotePrefill;

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dark = prefs.getBool(_kDarkMode);
      if (dark != null) _isDarkMode = dark;
      final l = prefs.getString(_kLang);
      if (l == 'en') _lang = AppLang.en;

      savedName = prefs.getString(_kUserName) ?? '';
      savedCountryCode = prefs.getString(_kUserCc) ?? '+41';
      savedPhone = prefs.getString(_kUserPhone) ?? '';
      savedEmail = prefs.getString(_kUserEmail) ?? '';
      notifyListeners();
    } catch (_) {}
  }

  Future<void> toggleThemeMode() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kDarkMode, _isDarkMode);
    } catch (_) {}
  }

  Future<void> toggleLanguage() async {
    _lang = _lang == AppLang.fr ? AppLang.en : AppLang.fr;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kLang, _lang == AppLang.en ? 'en' : 'fr');
    } catch (_) {}
  }

  void setTab(int index) {
    if (index == _tabIndex) return;
    _tabIndex = index;
    notifyListeners();
  }

  Future<void> saveClientContact({
    required String name,
    required String countryCode,
    required String phone,
    required String email,
  }) async {
    savedName = name.trim();
    savedCountryCode = countryCode.trim();
    savedPhone = phone.trim();
    savedEmail = email.trim();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kUserName, savedName);
      await prefs.setString(_kUserCc, savedCountryCode);
      await prefs.setString(_kUserPhone, savedPhone);
      await prefs.setString(_kUserEmail, savedEmail);
    } catch (_) {}
  }

  void jumpToBooking({
    String? pickupAddress,
    String? pickupCity,
    String? destination,
    String? vehicle,
    String? notes,
  }) {
    _prefillCounter++;
    _bookingPrefill = BookingPrefill(
      pickupAddress: pickupAddress,
      pickupCity: pickupCity,
      destination: destination,
      vehicle: vehicle,
      notes: notes,
      nonce: _prefillCounter,
    );
    _tabIndex = 1;
    notifyListeners();
  }

  void jumpToQuote({
    String? pickupCity,
    String? destination,
    String? vehicle,
    String? rideCategory,
    String? notes,
  }) {
    _prefillCounter++;
    _quotePrefill = BookingPrefill(
      pickupCity: pickupCity,
      destination: destination,
      vehicle: vehicle,
      rideCategory: rideCategory,
      notes: notes,
      nonce: _prefillCounter,
    );
    _tabIndex = 3;
    notifyListeners();
  }
}
