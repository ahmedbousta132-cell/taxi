import '../core/admin_theme.dart';

enum RequestOriginChannel {
  webCityTaxis,
  webTaxiDrive,
  mobileApp,
}

class AdminSubmission {
  AdminSubmission({
    required this.id,
    required this.brand,
    required this.timestamp,
    required this.status,
    required this.data,
    this.ip,
  });

  final String id;
  final TaxiSourceBrand brand;
  final String timestamp;
  String status;
  final Map<String, dynamic> data;
  final String? ip;

  static const List<String> allStatuses = [
    'Nouveau',
    'Contacté',
    'Confirmé',
    'Terminé',
    'Annulé',
  ];

  factory AdminSubmission.fromJson(
    Map<String, dynamic> json,
    TaxiSourceBrand brand,
  ) {
    final rawData = json['data'];
    final map = <String, dynamic>{};
    if (rawData is Map) {
      rawData.forEach((k, v) {
        map[k.toString()] = v;
      });
    }
    return AdminSubmission(
      id: (json['id'] ?? '').toString(),
      brand: brand,
      timestamp: (json['timestamp'] ?? '').toString(),
      status: (json['status'] ?? 'Nouveau').toString(),
      data: map,
      ip: json['ip']?.toString(),
    );
  }

  String _pick(List<String> keys, [String fallback = '']) {
    for (final k in keys) {
      final v = data[k];
      if (v != null && v.toString().trim().isNotEmpty) {
        return v.toString().trim();
      }
    }
    return fallback;
  }

  String get requestType => _pick(['Type de demande'], 'Réservation');
  bool get isQuote => requestType.toLowerCase().contains('devis');
  bool get isContact {
    final t = requestType.toLowerCase();
    if (t.contains('contact') || t.contains('message')) return true;
    // Also detect contact inquiries with Sujet and no pickup/destination
    if (_pick(['Sujet']).isNotEmpty &&
        pickupAddress.isEmpty &&
        destination.isEmpty) {
      return true;
    }
    return false;
  }

  bool get isReservation => !isQuote && !isContact;

  String get sourceTag => _pick(['Source', 'Canal', 'Origine']);

  bool get isFromMobileApp {
    final s = sourceTag.toLowerCase();
    return s.contains('mobile') || s.contains('app');
  }

  RequestOriginChannel get originChannel {
    if (isFromMobileApp) return RequestOriginChannel.mobileApp;
    return brand == TaxiSourceBrand.cityTaxis
        ? RequestOriginChannel.webCityTaxis
        : RequestOriginChannel.webTaxiDrive;
  }

  String get clientName => _pick(['Nom'], 'Client');
  String get phone => _pick(['Telephone', 'Téléphone']);
  String get cleanPhone => phone.replaceAll(RegExp(r'[^0-9+]'), '');
  String get whatsappPhone => phone.replaceAll(RegExp(r'[^0-9]'), '');
  String get email => _pick(['Email']);
  String get pickupAddress =>
      _pick(['Adresse départ', 'Adresse depart', 'Depart', 'Départ']);
  String get pickupCity => _pick(['Ville']);
  String get destination => _pick(['Destination ville', 'Destination']);
  String get rideDate => _pick(['Date']);
  String get rideTime => _pick(['Heure']);
  String get passengers => _pick(['Passagers']);
  String get vehicle => _pick(['Vehicule', 'Véhicule']);
  String get tripType => _pick(['Trajet', 'Type de trajet']);
  String get rideCategory => _pick(['Type de course']);
  String get flight => _pick(['Vol']);
  String get subject => _pick(['Sujet']);
  String get notes => _pick(['Notes', 'Message']);

  bool get isRoundTrip {
    final t = tripType.toLowerCase();
    return t.contains('retour') || t.contains('round');
  }

  /// Date/time when the request was submitted
  DateTime? get parsedDate {
    final ts = timestamp.trim();
    if (ts.isEmpty) return null;
    if (ts.contains('-')) {
      final parsed = DateTime.tryParse(ts.replaceFirst(' ', 'T'));
      if (parsed != null) return parsed;
    }
    final datePart = ts.split(' ').first;
    final parts = datePart.split('/');
    if (parts.length == 3) {
      final d = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      final y = int.tryParse(parts[2]);
      if (d != null && m != null && y != null) {
        return DateTime(y, m, d);
      }
    }
    return DateTime.tryParse(ts);
  }

  /// Scheduled date/time of the actual ride (`Date` + `Heure`)
  DateTime? get scheduledRideDateTime {
    final rawDate = rideDate.trim();
    if (rawDate.isEmpty) return null;

    int? year;
    int? month;
    int? day;

    if (rawDate.contains('/')) {
      final p = rawDate.split('/');
      if (p.length == 3) {
        day = int.tryParse(p[0]);
        month = int.tryParse(p[1]);
        year = int.tryParse(p[2]);
      }
    } else if (rawDate.contains('-')) {
      final p = rawDate.split('-');
      if (p.length == 3) {
        year = int.tryParse(p[0]);
        month = int.tryParse(p[1]);
        day = int.tryParse(p[2]);
      }
    }

    if (year == null || month == null || day == null) return null;

    int hour = 23;
    int minute = 59;
    final rawTime = rideTime.trim();
    if (rawTime.contains(':')) {
      final tp = rawTime.split(':');
      hour = int.tryParse(tp[0]) ?? 12;
      minute = int.tryParse(tp[1]) ?? 0;
    }
    return DateTime(year, month, day, hour, minute);
  }

  /// True when the ride is already completed:
  /// - Marked `Terminé`, OR
  /// - Marked `Confirmé` and its scheduled ride date/time is already in the past.
  bool isCompletedRide([DateTime? now]) {
    if (status == 'Annulé' || isContact) return false;
    if (status == 'Terminé') return true;
    if (status == 'Confirmé') {
      final ref = now ?? DateTime.now();
      final scheduled = scheduledRideDateTime ?? parsedDate;
      if (scheduled != null && scheduled.isBefore(ref)) {
        return true;
      }
    }
    return false;
  }

  /// True when confirmed and scheduled for the future.
  bool isUpcomingConfirmed([DateTime? now]) {
    if (status != 'Confirmé' || isContact) return false;
    return !isCompletedRide(now);
  }

  String buildCopySummary() {
    final b = StringBuffer()
      ..writeln('🚕 $requestType • $clientName (${brand.name})');
    if (phone.isNotEmpty) b.writeln('📞 Tél : $phone');
    if (email.isNotEmpty) b.writeln('✉️ Email : $email');
    if (pickupAddress.isNotEmpty) b.writeln('📍 Adresse départ : $pickupAddress');
    if (pickupCity.isNotEmpty) b.writeln('🏙️ Ville : $pickupCity');
    if (destination.isNotEmpty) b.writeln('🏁 Destination : $destination');
    if (rideDate.isNotEmpty || rideTime.isNotEmpty) {
      b.writeln(
        '📅 Date : $rideDate ${rideTime.isNotEmpty ? 'à $rideTime' : ''}'.trim(),
      );
    }
    if (passengers.isNotEmpty || vehicle.isNotEmpty) {
      b.writeln(
        '👥 Pax : ${passengers.isEmpty ? '-' : passengers} | 🚗 ${vehicle.isEmpty ? '-' : vehicle}',
      );
    }
    if (flight.isNotEmpty) b.writeln('✈️ Vol : $flight');
    if (notes.isNotEmpty) b.writeln('📝 Notes : $notes');
    return b.toString().trim();
  }

  static String toCsv(List<AdminSubmission> items) {
    String esc(String s) => '"${s.replaceAll('"', '""')}"';
    final buf = StringBuffer(
      'Marque,Canal,ID,Date Reçue,Statut,Type,Nom,Téléphone,Email,Adresse Départ,Ville,Destination,Date Course,Heure,Passagers,Véhicule,Notes\n',
    );
    for (final s in items) {
      buf.writeln([
        esc(s.brand.name),
        esc(s.isFromMobileApp ? 'Application Mobile' : 'Site Web'),
        esc(s.id),
        esc(s.timestamp),
        esc(s.status),
        esc(s.requestType),
        esc(s.clientName),
        esc(s.phone),
        esc(s.email),
        esc(s.pickupAddress),
        esc(s.pickupCity),
        esc(s.destination),
        esc(s.rideDate),
        esc(s.rideTime),
        esc(s.passengers),
        esc(s.vehicle),
        esc(s.notes),
      ].join(','));
    }
    return buf.toString();
  }
}
