import '../core/admin_theme.dart';
import '../models/submission.dart';

class FareEstimate {
  const FareEstimate({
    required this.amountChf,
    required this.isManualOverride,
    required this.reason,
  });

  final double amountChf;
  final bool isManualOverride;
  final String reason;
}

class TimeSeriesPoint {
  const TimeSeriesPoint({
    required this.label,
    required this.count,
    required this.revenueChf,
  });

  final String label;
  final int count;
  final double revenueChf;
}

class TownStat {
  const TownStat({
    required this.town,
    required this.count,
    required this.completedCount,
    required this.earnedChf,
    required this.totalEstimatedChf,
  });

  final String town;
  final int count;
  final int completedCount;
  final double earnedChf;
  final double totalEstimatedChf;
}

class SiteMetrics {
  const SiteMetrics({
    required this.brand,
    required this.total,
    required this.reservations,
    required this.quotes,
    required this.contacts,
    required this.fromWeb,
    required this.fromMobile,
    required this.completedRides,
    required this.earnedChf,
    required this.upcomingConfirmedChf,
    required this.pipelineChf,
    required this.conversionRate,
  });

  final TaxiSourceBrand brand;
  final int total;
  final int reservations;
  final int quotes;
  final int contacts;
  final int fromWeb;
  final int fromMobile;
  final int completedRides;
  final double earnedChf;
  final double upcomingConfirmedChf;
  final double pipelineChf;
  final double conversionRate;
}

class FareEstimator {
  /// Official City Taxis GVA flat rates (CHF) across the 48 communes
  static const Map<String, double> _gvaFlatRates = {
    'coppet': 75,
    'mies': 75,
    'founex': 75,
    'commugny': 75,
    'tannay': 75,
    'bogis-bossey': 75,
    'bogis': 75,
    'chavannes-de-bogis': 75,
    'chavannes-des-bois': 75,
    'chavannes': 75,
    'terre sainte': 75,
    'eysins': 80,
    'signy': 80,
    'borex': 80,
    'grens': 80,
    'arnex': 80,
    'crans': 80,
    'crassier': 80,
    'nyon': 85,
    'cheserex': 90,
    'la rippe': 90,
    'gland': 100,
    'prangins': 100,
    'coinsins': 100,
    'vich': 100,
    'duillier': 100,
    'gingins': 100,
    'trelex': 100,
    'genolier': 110,
    'givrins': 110,
    'begnins': 110,
    'vinzel': 110,
    'bursins': 110,
    'luins': 110,
    'dully': 110,
    'bursinel': 110,
    'burtigny': 110,
    'gilly': 115,
    'tartegnin': 115,
    'arzier': 120,
    'bassins': 120,
    'le vaud': 120,
    'rolle': 120,
    'perroy': 120,
    'mont-sur-rolle': 120,
    'essertines': 120,
    'saint-cergue': 130,
    'st-cergue': 130,
    'aubonne': 140,
    'saint-george': 140,
    'st-george': 140,
    'longirod': 140,
    'marchissy': 140,
    'gimel': 140,
  };

  /// Major Swiss & Alpine ski destinations indicative base fares (CHF)
  static const Map<String, double> _longDistanceRates = {
    'morges': 95,
    'lausanne': 125,
    'vevey': 175,
    'montreux': 185,
    'fribourg': 230,
    'neuchatel': 250,
    'annecy': 170,
    'evian': 180,
    'chamonix': 320,
    'megeve': 330,
    'verbier': 340,
    'villars': 310,
    'gstaad': 380,
    'crans-montana': 380,
    'courchevel': 420,
    'meribel': 420,
    'val d\'isere': 460,
    'val-disere': 460,
    'zermatt': 490,
    'tasch': 480,
    'saint-moritz': 680,
    'st-moritz': 680,
    'berne': 350,
    'bern': 350,
    'bale': 520,
    'basel': 520,
    'zurich': 580,
    'milan': 680,
    'lyon': 360,
  };

  static const Map<String, String> _canonicalTownLabels = {
    'nyon': 'Nyon',
    'aeroport': 'Genève Aéroport',
    'airport': 'Genève Aéroport',
    'gva': 'Genève Aéroport',
    'geneve': 'Genève',
    'geneva': 'Genève',
    'coppet': 'Coppet',
    'mies': 'Mies',
    'founex': 'Founex',
    'commugny': 'Commugny',
    'tannay': 'Tannay',
    'bogis': 'Bogis-Bossey',
    'chavannes-de-bogis': 'Chavannes-de-Bogis',
    'chavannes-des-bois': 'Chavannes-des-Bois',
    'eysins': 'Eysins',
    'signy': 'Signy',
    'borex': 'Borex',
    'grens': 'Grens',
    'arnex': 'Arnex-sur-Nyon',
    'crans-pres': 'Crans-près-Céligny',
    'crassier': 'Crassier',
    'cheserex': 'Chéserex',
    'la rippe': 'La Rippe',
    'gland': 'Gland',
    'prangins': 'Prangins',
    'coinsins': 'Coinsins',
    'vich': 'Vich',
    'duillier': 'Duillier',
    'gingins': 'Gingins',
    'trelex': 'Trélex',
    'genolier': 'Genolier',
    'givrins': 'Givrins',
    'begnins': 'Begnins',
    'vinzel': 'Vinzel',
    'bursins': 'Bursins',
    'luins': 'Luins',
    'dully': 'Dully',
    'bursinel': 'Bursinel',
    'burtigny': 'Burtigny',
    'gilly': 'Gilly',
    'tartegnin': 'Tartegnin',
    'arzier': 'Arzier-Le Muids',
    'bassins': 'Bassins',
    'le vaud': 'Le Vaud',
    'rolle': 'Rolle',
    'perroy': 'Perroy',
    'mont-sur-rolle': 'Mont-sur-Rolle',
    'essertines': 'Essertines-sur-Rolle',
    'saint-cergue': 'Saint-Cergue',
    'st-cergue': 'Saint-Cergue',
    'aubonne': 'Aubonne',
    'saint-george': 'Saint-George',
    'st-george': 'Saint-George',
    'longirod': 'Longirod',
    'marchissy': 'Marchissy',
    'gimel': 'Gimel',
    'lausanne': 'Lausanne',
    'morges': 'Morges',
    'montreux': 'Montreux',
    'vevey': 'Vevey',
    'verbier': 'Verbier',
    'chamonix': 'Chamonix',
    'zermatt': 'Zermatt',
    'gstaad': 'Gstaad',
    'zurich': 'Zurich',
  };

  static String _normalize(String s) {
    return s
        .toLowerCase()
        .replaceAll('é', 'e')
        .replaceAll('è', 'e')
        .replaceAll('ê', 'e')
        .replaceAll('à', 'a')
        .replaceAll('â', 'a')
        .replaceAll('ô', 'o')
        .replaceAll('î', 'i')
        .replaceAll('ï', 'i')
        .replaceAll('ù', 'u')
        .replaceAll('û', 'u')
        .replaceAll('ç', 'c')
        .replaceAll('ä', 'a')
        .replaceAll('ö', 'o')
        .replaceAll('ü', 'u');
  }

  /// Extracts a clean canonical town name for multi-town statistics.
  static String detectPrimaryTown(AdminSubmission sub) {
    final cityRaw = sub.pickupCity.trim();
    final addrRaw = sub.pickupAddress.trim();
    final destRaw = sub.destination.trim();

    // First look in pickup city, then pickup address, then destination
    for (final candidate in [cityRaw, addrRaw, destRaw]) {
      if (candidate.isEmpty) continue;
      final norm = _normalize(candidate);
      for (final entry in _canonicalTownLabels.entries) {
        if (norm.contains(entry.key)) {
          return entry.value;
        }
      }
    }

    if (cityRaw.isNotEmpty) {
      return cityRaw.length > 24 ? '${cityRaw.substring(0, 24)}…' : cityRaw;
    }
    if (destRaw.isNotEmpty) {
      return destRaw.length > 24 ? '${destRaw.substring(0, 24)}…' : destRaw;
    }
    return 'Autre / Non précisé';
  }

  /// Estimates the CHF revenue for a submission (or returns manual override).
  static FareEstimate estimate(
    AdminSubmission sub, {
    Map<String, double> manualOverrides = const {},
  }) {
    if (manualOverrides.containsKey(sub.id)) {
      return FareEstimate(
        amountChf: manualOverrides[sub.id]!,
        isManualOverride: true,
        reason: 'Montant réel saisi',
      );
    }

    if (sub.isContact || sub.status == 'Annulé') {
      return const FareEstimate(
        amountChf: 0,
        isManualOverride: false,
        reason: 'Contact / Annulé',
      );
    }

    // 1. Check if notes explicitly mention a CHF price (e.g. "dès 85 CHF" or "120 CHF")
    final noteMatch = RegExp(r'(\d{2,4}(?:[.,]\d{1,2})?)\s*chf', caseSensitive: false)
        .firstMatch(sub.notes);
    if (noteMatch != null) {
      final parsed = double.tryParse(noteMatch.group(1)!.replaceAll(',', '.'));
      if (parsed != null && parsed >= 10 && parsed <= 10000) {
        return FareEstimate(
          amountChf: parsed,
          isManualOverride: false,
          reason: 'Tarif indiqué dans les notes',
        );
      }
    }

    final routeText = _normalize(
      '${sub.pickupAddress} ${sub.pickupCity} ${sub.destination} ${sub.rideCategory}',
    );
    final isAirport = routeText.contains('aeroport') ||
        routeText.contains('airport') ||
        routeText.contains('gva');
    final isGenevaCity = !isAirport &&
        (routeText.contains('geneve') || routeText.contains('geneva'));

    double base = 0;
    String reason = 'Course standard';

    // 2. Long-distance / Ski resort match
    for (final entry in _longDistanceRates.entries) {
      if (routeText.contains(entry.key)) {
        base = entry.value;
        reason = 'Longue distance / Station';
        break;
      }
    }

    // 3. Airport GVA / Geneva City flat rate across 48 communes
    if (base == 0 && (isAirport || isGenevaCity)) {
      for (final entry in _gvaFlatRates.entries) {
        if (routeText.contains(entry.key)) {
          base = entry.value + (isGenevaCity ? 10 : 0);
          reason = isGenevaCity ? 'Forfait Genève Ville' : 'Forfait Aéroport GVA';
          break;
        }
      }
      if (base == 0) {
        base = isGenevaCity ? 95 : 85;
        reason = isGenevaCity ? 'Transfert Genève' : 'Forfait Aéroport GVA';
      }
    }

    // 4. Private chauffeur disposal
    if (base == 0 && routeText.contains('chauffeur prive')) {
      base = 200; // ~2h minimum
      reason = 'Chauffeur privé (est. 2h)';
    }

    // 5. Local / regional ride fallback
    if (base == 0) {
      final hasTown = _gvaFlatRates.keys.any(routeText.contains);
      if (sub.isQuote) {
        base = 110;
        reason = 'Devis estimatif';
      } else {
        base = hasTown ? 35 : 25;
        reason = 'Course locale Nyon / La Côte';
      }
    }

    // Vehicle tier multiplier
    final veh = _normalize(sub.vehicle);
    if (veh.contains('bus') && !veh.contains('minibus')) {
      base *= 3.5;
    } else if (veh.contains('minibus')) {
      base *= 2.0;
    } else if (veh.contains('van')) {
      base *= 1.25;
    } else if (veh.contains('mercedes') || veh.contains('premium')) {
      base *= 1.20;
    }

    // Round trip x2
    if (sub.isRoundTrip) {
      base *= 2.0;
      reason = '$reason (A/R)';
    }

    return FareEstimate(
      amountChf: base.roundToDouble(),
      isManualOverride: false,
      reason: reason,
    );
  }
}

class AnalyticsEngine {
  static SiteMetrics computeSiteMetrics(
    List<AdminSubmission> allSubmissions,
    TaxiSourceBrand brand, {
    Map<String, double> manualOverrides = const {},
    DateTime? now,
  }) {
    final refNow = now ?? DateTime.now();
    final list = allSubmissions.where((s) => s.brand == brand).toList();

    int reservations = 0;
    int quotes = 0;
    int contacts = 0;
    int fromWeb = 0;
    int fromMobile = 0;
    int completedRides = 0;
    int convertedCount = 0;
    double earnedChf = 0;
    double upcomingChf = 0;
    double pipelineChf = 0;

    for (final s in list) {
      if (s.isContact) {
        contacts++;
      } else if (s.isQuote) {
        quotes++;
      } else {
        reservations++;
      }

      if (s.isFromMobileApp) {
        fromMobile++;
      } else {
        fromWeb++;
      }

      if (s.status == 'Confirmé' || s.status == 'Terminé') {
        convertedCount++;
      }

      final fare = FareEstimator.estimate(s, manualOverrides: manualOverrides);
      if (s.isCompletedRide(refNow)) {
        completedRides++;
        earnedChf += fare.amountChf;
      } else if (s.isUpcomingConfirmed(refNow)) {
        upcomingChf += fare.amountChf;
      } else if (s.status != 'Annulé' && !s.isContact) {
        pipelineChf += fare.amountChf;
      }
    }

    final conv = list.isEmpty ? 0.0 : (convertedCount / list.length) * 100.0;
    return SiteMetrics(
      brand: brand,
      total: list.length,
      reservations: reservations,
      quotes: quotes,
      contacts: contacts,
      fromWeb: fromWeb,
      fromMobile: fromMobile,
      completedRides: completedRides,
      earnedChf: earnedChf,
      upcomingConfirmedChf: upcomingChf,
      pipelineChf: pipelineChf,
      conversionRate: conv,
    );
  }

  /// Builds daily or monthly time series for charts.
  static List<TimeSeriesPoint> buildTimeSeries(
    List<AdminSubmission> submissions, {
    required String rangeKey, // 7d, 30d, 6m, year, all
    Map<String, double> manualOverrides = const {},
    DateTime? now,
  }) {
    final refNow = now ?? DateTime.now();

    if (rangeKey == '7d' || rangeKey == '30d') {
      final days = rangeKey == '7d' ? 7 : 30;
      final points = <TimeSeriesPoint>[];
      for (int i = days - 1; i >= 0; i--) {
        final day = DateTime(refNow.year, refNow.month, refNow.day)
            .subtract(Duration(days: i));
        int count = 0;
        double rev = 0;
        for (final s in submissions) {
          final d = s.parsedDate;
          if (d != null &&
              d.year == day.year &&
              d.month == day.month &&
              d.day == day.day) {
            count++;
            if (s.status != 'Annulé' && !s.isContact) {
              rev += FareEstimator.estimate(s, manualOverrides: manualOverrides)
                  .amountChf;
            }
          }
        }
        final label = '${day.day.toString().padLeft(2, '0')}/${day.month.toString().padLeft(2, '0')}';
        points.add(TimeSeriesPoint(label: label, count: count, revenueChf: rev));
      }
      return points;
    }

    // Monthly buckets (6m, year, all)
    final map = <String, _Bucket>{};
    if (rangeKey == '6m' || rangeKey == 'year') {
      final months = rangeKey == '6m' ? 6 : 12;
      for (int i = months - 1; i >= 0; i--) {
        final dt = DateTime(refNow.year, refNow.month - i, 1);
        final key = '${dt.year}-${dt.month.toString().padLeft(2, '0')}';
        map[key] = _Bucket('${dt.month.toString().padLeft(2, '0')}/${dt.year % 100}');
      }
    }

    for (final s in submissions) {
      final d = s.parsedDate;
      if (d == null) continue;
      final key = '${d.year}-${d.month.toString().padLeft(2, '0')}';
      if (rangeKey != 'all' && !map.containsKey(key)) continue;
      final bucket = map.putIfAbsent(
        key,
        () => _Bucket('${d.month.toString().padLeft(2, '0')}/${d.year % 100}'),
      );
      bucket.count++;
      if (s.status != 'Annulé' && !s.isContact) {
        bucket.rev +=
            FareEstimator.estimate(s, manualOverrides: manualOverrides)
                .amountChf;
      }
    }

    final sortedKeys = map.keys.toList()..sort();
    return sortedKeys
        .map((k) => TimeSeriesPoint(
              label: map[k]!.label,
              count: map[k]!.count,
              revenueChf: map[k]!.rev,
            ))
        .toList();
  }

  /// Town-by-town ranking (critical for City Taxis with 48+ communes).
  static List<TownStat> buildTownStats(
    List<AdminSubmission> submissions, {
    TaxiSourceBrand? brandFilter,
    Map<String, double> manualOverrides = const {},
    DateTime? now,
  }) {
    final refNow = now ?? DateTime.now();
    final map = <String, _TownAgg>{};

    for (final s in submissions) {
      if (brandFilter != null && s.brand != brandFilter) continue;
      final town = FareEstimator.detectPrimaryTown(s);
      final agg = map.putIfAbsent(town, _TownAgg.new);
      agg.count++;
      final fare = FareEstimator.estimate(s, manualOverrides: manualOverrides);
      if (s.status != 'Annulé' && !s.isContact) {
        agg.totalEst += fare.amountChf;
      }
      if (s.isCompletedRide(refNow)) {
        agg.completed++;
        agg.earned += fare.amountChf;
      }
    }

    final list = map.entries
        .map((e) => TownStat(
              town: e.key,
              count: e.value.count,
              completedCount: e.value.completed,
              earnedChf: e.value.earned,
              totalEstimatedChf: e.value.totalEst,
            ))
        .toList();

    list.sort((a, b) {
      final c = b.count.compareTo(a.count);
      if (c != 0) return c;
      return b.earnedChf.compareTo(a.earnedChf);
    });
    return list;
  }
}

class _Bucket {
  _Bucket(this.label);
  final String label;
  int count = 0;
  double rev = 0;
}

class _TownAgg {
  int count = 0;
  int completed = 0;
  double earned = 0;
  double totalEst = 0;
}
