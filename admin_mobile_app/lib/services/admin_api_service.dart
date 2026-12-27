import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../core/admin_theme.dart';
import '../models/submission.dart';

class AdminLoginResult {
  const AdminLoginResult({required this.success, this.error});

  final bool success;
  final String? error;
}

/// Connects directly to the existing live production `admin.php` endpoints on
/// `taxiscity.ch` and `taxidrive.ch` without modifying any file on the VPS.
class AdminApiService {
  AdminApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  final Map<TaxiSourceBrand, String> _sessionCookies = {};
  String? _cachedPassword;

  bool get hasSession => _sessionCookies.isNotEmpty;

  Future<AdminLoginResult> login(String password) async {
    _sessionCookies.clear();
    bool anyAuthenticated = false;
    bool wrongPasswordSeen = false;
    String? lastError;

    for (final brand in TaxiSourceBrand.values) {
      final res = await _loginBrand(brand, password);
      if (res.success) {
        anyAuthenticated = true;
      } else {
        if (res.error == 'WRONG_PASSWORD') {
          wrongPasswordSeen = true;
        }
        lastError = res.error;
      }
    }

    if (anyAuthenticated) {
      _cachedPassword = password;
      return const AdminLoginResult(success: true);
    }
    if (wrongPasswordSeen) {
      return const AdminLoginResult(success: false, error: 'WRONG_PASSWORD');
    }
    return AdminLoginResult(
      success: false,
      error: lastError ?? 'NETWORK_ERROR',
    );
  }

  Future<AdminLoginResult> _loginBrand(
    TaxiSourceBrand brand,
    String password,
  ) async {
    final uri = Uri.parse(brand.adminEndpoint);
    try {
      final request = http.Request('POST', uri)
        ..followRedirects = false
        ..headers['Content-Type'] = 'application/x-www-form-urlencoded'
        ..bodyFields = {'password': password};

      final streamed =
          await _client.send(request).timeout(const Duration(seconds: 15));
      final response = await http.Response.fromStream(streamed);
      final cookie = _extractPhpSessionCookie(response.headers['set-cookie']);

      if ((response.statusCode == 302 || response.statusCode == 303) &&
          cookie != null) {
        _sessionCookies[brand] = cookie;
        return const AdminLoginResult(success: true);
      }

      if (response.body.contains('Mot de passe incorrect')) {
        return const AdminLoginResult(success: false, error: 'WRONG_PASSWORD');
      }

      if (response.statusCode == 200 &&
          response.body.contains('RAW_SUBMISSIONS') &&
          cookie != null) {
        _sessionCookies[brand] = cookie;
        return const AdminLoginResult(success: true);
      }

      return AdminLoginResult(
        success: false,
        error: 'HTTP ${response.statusCode}',
      );
    } catch (e) {
      return AdminLoginResult(success: false, error: e.toString());
    }
  }

  Future<List<AdminSubmission>> fetchAllSubmissions() async {
    final results = await Future.wait([
      _fetchBrandSubmissions(TaxiSourceBrand.cityTaxis),
      _fetchBrandSubmissions(TaxiSourceBrand.taxiDrive),
    ]);

    final combined = <AdminSubmission>[
      ...results[0],
      ...results[1],
    ];

    combined.sort((a, b) {
      final da = a.parsedDate ?? DateTime.fromMillisecondsSinceEpoch(0);
      final db = b.parsedDate ?? DateTime.fromMillisecondsSinceEpoch(0);
      return db.compareTo(da);
    });

    return combined;
  }

  Future<List<AdminSubmission>> _fetchBrandSubmissions(
    TaxiSourceBrand brand, {
    bool allowRetry = true,
  }) async {
    final cookie = _sessionCookies[brand];
    if (cookie == null) {
      if (allowRetry && _cachedPassword != null) {
        final loginRes = await _loginBrand(brand, _cachedPassword!);
        if (loginRes.success) {
          return await _fetchBrandSubmissions(brand, allowRetry: false);
        }
      }
      return const [];
    }

    final uri = Uri.parse(brand.adminEndpoint);
    try {
      final response = await _client.get(
        uri,
        headers: {'Cookie': cookie},
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) return const [];

      if (!response.body.contains('RAW_SUBMISSIONS')) {
        if (allowRetry && _cachedPassword != null) {
          final loginRes = await _loginBrand(brand, _cachedPassword!);
          if (loginRes.success) {
            return await _fetchBrandSubmissions(brand, allowRetry: false);
          }
        }
        return const [];
      }

      return parseRawSubmissionsFromHtml(response.body, brand);
    } catch (_) {
      return const [];
    }
  }

  Future<bool> updateStatus({
    required TaxiSourceBrand brand,
    required String id,
    required String status,
    bool allowRetry = true,
  }) async {
    final cookie = _sessionCookies[brand];
    if (cookie == null) {
      if (allowRetry && _cachedPassword != null) {
        final loginRes = await _loginBrand(brand, _cachedPassword!);
        if (loginRes.success) {
          return await updateStatus(
            brand: brand,
            id: id,
            status: status,
            allowRetry: false,
          );
        }
      }
      return false;
    }

    final uri = Uri.parse('${brand.adminEndpoint}?api=update_status');
    try {
      final response = await _client
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Cookie': cookie,
            },
            body: jsonEncode({'id': id, 'status': status}),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded['success'] == true) {
          return true;
        }
      }

      if (allowRetry && _cachedPassword != null) {
        final loginRes = await _loginBrand(brand, _cachedPassword!);
        if (loginRes.success) {
          return await updateStatus(
            brand: brand,
            id: id,
            status: status,
            allowRetry: false,
          );
        }
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> logout() async {
    for (final entry in _sessionCookies.entries) {
      final uri = Uri.parse('${entry.key.adminEndpoint}?logout=1');
      try {
        await _client
            .get(uri, headers: {'Cookie': entry.value})
            .timeout(const Duration(seconds: 5));
      } catch (_) {}
    }
    _sessionCookies.clear();
    _cachedPassword = null;
  }

  static String? _extractPhpSessionCookie(String? setCookieHeader) {
    if (setCookieHeader == null || setCookieHeader.isEmpty) return null;
    final match = RegExp(r'PHPSESSID=[^;,\s]+').firstMatch(setCookieHeader);
    return match?.group(0);
  }

  static List<AdminSubmission> parseRawSubmissionsFromHtml(
    String html,
    TaxiSourceBrand brand,
  ) {
    const marker = 'const RAW_SUBMISSIONS =';
    final markerIdx = html.indexOf(marker);
    if (markerIdx == -1) return const [];

    final startBracket = html.indexOf('[', markerIdx + marker.length);
    if (startBracket == -1) return const [];

    int depth = 0;
    bool inString = false;
    bool escaped = false;
    int endBracket = -1;

    for (int i = startBracket; i < html.length; i++) {
      final ch = html.codeUnitAt(i);
      if (inString) {
        if (escaped) {
          escaped = false;
        } else if (ch == 0x5C) {
          escaped = true;
        } else if (ch == 0x22) {
          inString = false;
        }
      } else {
        if (ch == 0x22) {
          inString = true;
        } else if (ch == 0x5B) {
          depth++;
        } else if (ch == 0x5D) {
          depth--;
          if (depth == 0) {
            endBracket = i;
            break;
          }
        }
      }
    }

    if (endBracket == -1) return const [];

    try {
      final jsonStr = html.substring(startBracket, endBracket + 1);
      final decoded = jsonDecode(jsonStr);
      if (decoded is! List) return const [];

      final list = <AdminSubmission>[];
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          list.add(AdminSubmission.fromJson(item, brand));
        } else if (item is Map) {
          list.add(
            AdminSubmission.fromJson(
              item.map((k, v) => MapEntry(k.toString(), v)),
              brand,
            ),
          );
        }
      }
      return list;
    } catch (_) {
      return const [];
    }
  }

  static Future<bool> openWhatsApp(
    String message, {
    required String phoneDigits,
  }) async {
    final clean = phoneDigits.replaceAll(RegExp(r'[^0-9]'), '');
    final uri = Uri.parse(
      'https://wa.me/$clean?text=${Uri.encodeComponent(message)}',
    );
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<bool> openPhoneCall({required String phone}) async {
    final clean = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri(scheme: 'tel', path: clean);
    return launchUrl(uri);
  }

  static Future<bool> openEmail({
    required String to,
    String subject = '',
  }) async {
    final uri = Uri(
      scheme: 'mailto',
      path: to,
      queryParameters: {
        if (subject.isNotEmpty) 'subject': subject,
      },
    );
    return launchUrl(uri);
  }
}
