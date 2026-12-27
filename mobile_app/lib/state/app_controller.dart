import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/brand.dart';
import '../core/i18n.dart';
import '../models/submission.dart';
import '../services/admin_api_service.dart';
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
  AppController({
    TaxiApiService? apiService,
    AdminApiService? adminApiService,
  })  : api = apiService ?? TaxiApiService(),
        adminApi = adminApiService ?? AdminApiService();

  final TaxiApiService api;
  final AdminApiService adminApi;

  static const _kBrand = 'swiss_taxi_brand';
  static const _kLang = 'swiss_taxi_lang';
  static const _kUserName = 'swiss_taxi_user_name';
  static const _kUserCc = 'swiss_taxi_user_cc';
  static const _kUserPhone = 'swiss_taxi_user_phone';
  static const _kUserEmail = 'swiss_taxi_user_email';

  TaxiBrand _brand = TaxiBrand.cityTaxis;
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

  // Admin state
  bool _adminAuthenticated = false;
  bool _adminLoading = false;
  String? _adminError;
  List<AdminSubmission> _submissions = [];

  TaxiBrand get brand => _brand;
  BrandPalette get palette => BrandPalette.of(_brand);
  AppLang get lang => _lang;
  S get strings => S(_lang);
  int get tabIndex => _tabIndex;
  BookingPrefill? get bookingPrefill => _bookingPrefill;
  BookingPrefill? get quotePrefill => _quotePrefill;

  bool get adminAuthenticated => _adminAuthenticated;
  bool get adminLoading => _adminLoading;
  String? get adminError => _adminError;
  List<AdminSubmission> get submissions => _submissions;

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final b = prefs.getString(_kBrand);
      if (b == 'taxiDrive') _brand = TaxiBrand.taxiDrive;
      final l = prefs.getString(_kLang);
      if (l == 'en') _lang = AppLang.en;

      savedName = prefs.getString(_kUserName) ?? '';
      savedCountryCode = prefs.getString(_kUserCc) ?? '+41';
      savedPhone = prefs.getString(_kUserPhone) ?? '';
      savedEmail = prefs.getString(_kUserEmail) ?? '';
      notifyListeners();
    } catch (_) {}
  }

  Future<void> setBrand(TaxiBrand newBrand) async {
    if (_brand == newBrand) return;
    _brand = newBrand;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _kBrand,
        newBrand == TaxiBrand.taxiDrive ? 'taxiDrive' : 'cityTaxis',
      );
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

  Future<bool> loginAdmin(String password) async {
    _adminLoading = true;
    _adminError = null;
    notifyListeners();

    final res = await adminApi.login(password);
    if (!res.success) {
      _adminLoading = false;
      _adminAuthenticated = false;
      _adminError = res.error == 'WRONG_PASSWORD'
          ? strings.adminWrongPwd
          : (res.error ?? 'Error');
      notifyListeners();
      return false;
    }

    _adminAuthenticated = true;
    await refreshAdminSubmissions();
    return true;
  }

  Future<void> refreshAdminSubmissions() async {
    _adminLoading = true;
    _adminError = null;
    notifyListeners();
    try {
      _submissions = await adminApi.fetchAllSubmissions();
    } catch (e) {
      _adminError = e.toString();
    } finally {
      _adminLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateSubmissionStatus(
    AdminSubmission item,
    String newStatus,
  ) async {
    final previous = item.status;
    item.status = newStatus;
    notifyListeners();

    final ok = await adminApi.updateStatus(
      brand: item.brand,
      id: item.id,
      status: newStatus,
    );
    if (!ok) {
      item.status = previous;
      notifyListeners();
    }
    return ok;
  }

  Future<void> logoutAdmin() async {
    await adminApi.logout();
    _adminAuthenticated = false;
    _submissions = [];
    _adminError = null;
    notifyListeners();
  }
}
