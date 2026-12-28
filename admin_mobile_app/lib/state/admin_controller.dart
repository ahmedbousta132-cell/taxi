import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/admin_theme.dart';
import '../core/i18n.dart';
import '../models/submission.dart';
import '../services/admin_api_service.dart';

class AdminController extends ChangeNotifier {
  AdminController({AdminApiService? apiService})
      : api = apiService ?? AdminApiService();

  final AdminApiService api;

  static const _kDarkMode = 'taxi_admin_dark_mode';
  static const _kLang = 'taxi_admin_lang';
  static const _kSavedPwd = 'taxi_admin_saved_pwd';
  static const _kFareOverrides = 'taxi_admin_fare_overrides_v1';

  bool _isDarkMode = true;
  AdminLang _lang = AdminLang.fr;
  int _tabIndex = 0;
  bool _authenticated = false;
  bool _loading = false;
  bool _autoRefresh = true;
  String? _error;
  List<AdminSubmission> _submissions = [];
  Map<String, double> _fareOverrides = {};
  DateTime? _lastSyncedAt;
  Timer? _pollTimer;

  // Cross-tab deep search (e.g. tapping a town in Sites & Towns jumps to Bookings filtered by that town)
  String? _pendingSearchQuery;
  TaxiSourceBrand? _pendingBrandFilter;
  int _searchNonce = 0;

  bool get isDarkMode => _isDarkMode;
  AdminPalette get palette => AdminPalette.of(isDark: _isDarkMode);
  AdminLang get lang => _lang;
  AdminStrings get strings => AdminStrings(_lang);
  int get tabIndex => _tabIndex;
  bool get authenticated => _authenticated;
  bool get loading => _loading;
  bool get autoRefresh => _autoRefresh;
  String? get error => _error;
  List<AdminSubmission> get submissions => _submissions;
  Map<String, double> get fareOverrides => Map.unmodifiable(_fareOverrides);
  DateTime? get lastSyncedAt => _lastSyncedAt;
  String? get pendingSearchQuery => _pendingSearchQuery;
  TaxiSourceBrand? get pendingBrandFilter => _pendingBrandFilter;
  int get searchNonce => _searchNonce;

  int get newCount => _submissions.where((s) => s.status == 'Nouveau').length;

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dark = prefs.getBool(_kDarkMode);
      if (dark != null) _isDarkMode = dark;
      final l = prefs.getString(_kLang);
      if (l == 'en') _lang = AdminLang.en;

      final rawFares = prefs.getString(_kFareOverrides);
      if (rawFares != null && rawFares.isNotEmpty) {
        final decoded = jsonDecode(rawFares);
        if (decoded is Map) {
          _fareOverrides = decoded.map(
            (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
          );
        }
      }

      final savedPwd = prefs.getString(_kSavedPwd);
      notifyListeners();

      if (savedPwd != null && savedPwd.isNotEmpty) {
        await login(savedPwd, rememberMe: true);
      }
    } catch (_) {}
  }

  void setTab(int index) {
    if (_tabIndex == index) return;
    _tabIndex = index;
    notifyListeners();
  }

  void jumpToBookingsSearch(String query, {TaxiSourceBrand? brand}) {
    _searchNonce++;
    _pendingSearchQuery = query;
    _pendingBrandFilter = brand;
    _tabIndex = 0;
    notifyListeners();
  }

  Future<void> setManualFare(String submissionId, double? amountChf) async {
    if (amountChf == null) {
      _fareOverrides.remove(submissionId);
    } else {
      _fareOverrides[submissionId] = amountChf;
    }
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kFareOverrides, jsonEncode(_fareOverrides));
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
    _lang = _lang == AdminLang.fr ? AdminLang.en : AdminLang.fr;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kLang, _lang == AdminLang.en ? 'en' : 'fr');
    } catch (_) {}
  }

  void toggleAutoRefresh() {
    _autoRefresh = !_autoRefresh;
    if (_autoRefresh && _authenticated) {
      _startPolling();
    } else {
      _stopPolling();
    }
    notifyListeners();
  }

  void _startPolling() {
    _stopPolling();
    if (!_autoRefresh || !_authenticated) return;
    _pollTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!_loading && _authenticated) {
        refreshSubmissions(silent: true);
      }
    });
  }

  void _stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  Future<bool> login(String password, {bool rememberMe = true}) async {
    _loading = true;
    _error = null;
    notifyListeners();

    final res = await api.login(password);
    if (!res.success) {
      _loading = false;
      _authenticated = false;
      _error = res.error == 'WRONG_PASSWORD'
          ? strings.wrongPassword
          : (res.error ?? 'Error');
      notifyListeners();
      return false;
    }

    _authenticated = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (rememberMe) {
        await prefs.setString(_kSavedPwd, password);
      } else {
        await prefs.remove(_kSavedPwd);
      }
    } catch (_) {}

    await refreshSubmissions();
    _startPolling();
    return true;
  }

  Future<void> refreshSubmissions({bool silent = false}) async {
    if (!silent) {
      _loading = true;
      _error = null;
      notifyListeners();
    }
    try {
      _submissions = await api.fetchAllSubmissions();
      _lastSyncedAt = DateTime.now();
    } catch (e) {
      if (!silent) _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> updateStatus(AdminSubmission item, String newStatus) async {
    final previous = item.status;
    item.status = newStatus;
    notifyListeners();

    final ok = await api.updateStatus(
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

  Future<void> logout() async {
    _stopPolling();
    await api.logout();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kSavedPwd);
    } catch (_) {}
    _authenticated = false;
    _submissions = [];
    _tabIndex = 0;
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _stopPolling();
    super.dispose();
  }
}
