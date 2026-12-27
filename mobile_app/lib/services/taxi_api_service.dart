import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../core/brand.dart';
import '../core/i18n.dart';

class SubmitResult {
  const SubmitResult({
    required this.success,
    required this.message,
    this.statusCode,
  });

  final bool success;
  final String message;
  final int? statusCode;
}

class AddressSuggestion {
  const AddressSuggestion({
    required this.displayLabel,
    required this.street,
    required this.city,
  });

  final String displayLabel;
  final String street;
  final String city;
}

class TaxiApiService {
  TaxiApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Sends booking / quote / contact JSON directly to the live production
  /// `api/submit.php` endpoint (uses existing production SMTP without touching VPS).
  Future<SubmitResult> submitToProductionSmtp({
    required TaxiBrand brand,
    required Map<String, dynamic> payload,
  }) async {
    final palette = BrandPalette.of(brand);
    final uri = Uri.parse(palette.submitEndpoint);

    // Ensure honeypot field is never sent to Taxi Drive submit.php
    final cleanPayload = Map<String, dynamic>.from(payload)..remove('website');

    try {
      final response = await _client
          .post(
            uri,
            headers: const {
              'Content-Type': 'application/json; charset=utf-8',
              'Accept': 'application/json',
            },
            body: jsonEncode(cleanPayload),
          )
          .timeout(const Duration(seconds: 20));

      Map<String, dynamic>? body;
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          body = decoded;
        }
      } catch (_) {
        body = null;
      }

      if (response.statusCode == 200 &&
          body != null &&
          (body['success'] == true || body['success'] == 'true') &&
          body['mailSent'] == true) {
        return SubmitResult(
          success: true,
          statusCode: response.statusCode,
          message: (body['message'] ?? 'OK').toString(),
        );
      }

      final errMsg =
          (body?['error'] ?? body?['message'] ?? 'HTTP ${response.statusCode}')
              .toString();
      return SubmitResult(
        success: false,
        statusCode: response.statusCode,
        message: errMsg,
      );
    } catch (e) {
      return SubmitResult(
        success: false,
        message: e.toString(),
      );
    }
  }

  /// Photon / Komoot live address autocomplete biased towards Nyon & Geneva.
  Future<List<AddressSuggestion>> searchAddresses(
    String query, {
    AppLang lang = AppLang.fr,
  }) async {
    final q = query.trim();
    if (q.length < 3) return const [];

    final uri = Uri.https('photon.komoot.io', '/api/', {
      'q': q,
      'lat': '46.3833',
      'lon': '6.2397',
      'limit': '5',
      'lang': lang == AppLang.fr ? 'fr' : 'en',
    });

    try {
      final response = await _client.get(uri).timeout(const Duration(seconds: 6));
      if (response.statusCode != 200) return const [];

      final decoded = jsonDecode(response.body);
      final features = decoded is Map ? decoded['features'] : null;
      if (features is! List) return const [];

      final results = <AddressSuggestion>[];
      for (final f in features) {
        if (f is! Map) continue;
        final props = f['properties'];
        if (props is! Map) continue;

        final name = (props['name'] ?? '').toString().trim();
        final street = (props['street'] ?? '').toString().trim();
        final house = (props['housenumber'] ?? '').toString().trim();
        final city = (props['city'] ?? props['town'] ?? props['village'] ?? '')
            .toString()
            .trim();
        final country = (props['country'] ?? '').toString().trim();

        final streetLine = [
          if (name.isNotEmpty && name != street) name,
          if (street.isNotEmpty) [street, house].where((e) => e.isNotEmpty).join(' '),
        ].where((e) => e.isNotEmpty).join(', ');

        final parts = [
          if (streetLine.isNotEmpty) streetLine,
          if (city.isNotEmpty && !streetLine.contains(city)) city,
          if (country.isNotEmpty) country,
        ];
        if (parts.isEmpty) continue;

        results.add(
          AddressSuggestion(
            displayLabel: parts.join(', '),
            street: streetLine.isNotEmpty ? streetLine : city,
            city: city.isNotEmpty ? city : name,
          ),
        );
      }
      return results;
    } catch (_) {
      return const [];
    }
  }

  static String buildBookingWhatsappText({
    required TaxiBrand brand,
    required AppLang lang,
    required Map<String, dynamic> fields,
  }) {
    final brandName = BrandPalette.of(brand).name;
    final isFr = lang == AppLang.fr;
    final b = StringBuffer();
    b.writeln(
      isFr
          ? '🚕 *Nouvelle Réservation — $brandName*'
          : '🚕 *New Ride Booking — $brandName*',
    );
    b.writeln('——————————————');
    void line(String label, String key) {
      final v = (fields[key] ?? '').toString().trim();
      if (v.isNotEmpty) b.writeln('*$label* : $v');
    }

    line(isFr ? 'Nom' : 'Name', 'Nom');
    line(isFr ? 'Téléphone' : 'Phone', 'Telephone');
    line('Email', 'Email');
    line(isFr ? 'Adresse départ' : 'Pickup address', 'Adresse départ');
    line(isFr ? 'Ville' : 'Pickup city', 'Ville');
    line(isFr ? 'Destination' : 'Destination', 'Destination ville');
    line('Date', 'Date');
    line(isFr ? 'Heure' : 'Time', 'Heure');
    line(isFr ? 'Passagers' : 'Passengers', 'Passagers');
    line(isFr ? 'Véhicule' : 'Vehicle', 'Vehicule');
    line(isFr ? 'Type de trajet' : 'Trip type', 'Trajet');
    line(isFr ? 'N° de vol' : 'Flight #', 'Vol');
    line('Notes', 'Notes');
    return b.toString().trim();
  }

  static String buildQuoteWhatsappText({
    required TaxiBrand brand,
    required AppLang lang,
    required Map<String, dynamic> fields,
  }) {
    final brandName = BrandPalette.of(brand).name;
    final isFr = lang == AppLang.fr;
    final b = StringBuffer();
    b.writeln(
      isFr
          ? '📋 *Demande de Devis — $brandName*'
          : '📋 *Quote Request — $brandName*',
    );
    b.writeln('——————————————');
    void line(String label, String key) {
      final v = (fields[key] ?? '').toString().trim();
      if (v.isNotEmpty) b.writeln('*$label* : $v');
    }

    line(isFr ? 'Nom' : 'Name', 'Nom');
    line(isFr ? 'Téléphone' : 'Phone', 'Telephone');
    line('Email', 'Email');
    line(isFr ? 'Type de course' : 'Service type', 'Type de course');
    line(isFr ? 'Type de trajet' : 'Trip type', 'Type de trajet');
    line(isFr ? 'Adresse départ' : 'Pickup address', 'Adresse départ');
    line(isFr ? 'Ville' : 'City', 'Ville');
    line(isFr ? 'Destination' : 'Destination', 'Destination ville');
    line('Date', 'Date');
    line(isFr ? 'Heure' : 'Time', 'Heure');
    line(isFr ? 'Passagers' : 'Passengers', 'Passagers');
    line(isFr ? 'Véhicule' : 'Vehicle', 'Vehicule');
    line(isFr ? 'N° de vol' : 'Flight #', 'Vol');
    line(isFr ? 'Détails' : 'Details', 'Message');
    return b.toString().trim();
  }

  static String buildContactWhatsappText({
    required TaxiBrand brand,
    required AppLang lang,
    required String name,
    required String phone,
    required String subject,
    required String message,
  }) {
    final brandName = BrandPalette.of(brand).name;
    final isFr = lang == AppLang.fr;
    final b = StringBuffer()
      ..writeln(isFr ? '✉️ *Contact — $brandName*' : '✉️ *Contact — $brandName*')
      ..writeln('——————————————');
    if (name.trim().isNotEmpty) b.writeln('*${isFr ? 'Nom' : 'Name'}* : ${name.trim()}');
    if (phone.trim().isNotEmpty) b.writeln('*${isFr ? 'Tél' : 'Phone'}* : ${phone.trim()}');
    if (subject.trim().isNotEmpty) b.writeln('*${isFr ? 'Sujet' : 'Subject'}* : ${subject.trim()}');
    if (message.trim().isNotEmpty) b.writeln('\n${message.trim()}');
    return b.toString().trim();
  }

  static Future<bool> openWhatsApp(
    String message, {
    String phoneDigits = BrandPalette.whatsappDigits,
  }) async {
    final clean = phoneDigits.replaceAll(RegExp(r'[^0-9]'), '');
    final uri = Uri.parse(
      'https://wa.me/$clean?text=${Uri.encodeComponent(message)}',
    );
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<bool> openPhoneCall({
    String phone = BrandPalette.phoneDial,
  }) async {
    final clean = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri(scheme: 'tel', path: clean);
    return launchUrl(uri);
  }

  static Future<bool> openEmail({
    String to = BrandPalette.bookingEmail,
    String subject = '',
    String body = '',
  }) async {
    final uri = Uri(
      scheme: 'mailto',
      path: to,
      queryParameters: {
        if (subject.isNotEmpty) 'subject': subject,
        if (body.isNotEmpty) 'body': body,
      },
    );
    return launchUrl(uri);
  }
}
