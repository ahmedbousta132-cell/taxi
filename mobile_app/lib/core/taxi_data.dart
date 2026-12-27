import 'package:material_ui/material_ui.dart';

class AirportForfait {
  const AirportForfait({
    required this.zoneFr,
    required this.zoneEn,
    required this.priceChf,
    required this.priceRangeLabel,
    required this.isLocalRange,
    required this.towns,
    required this.descFr,
    required this.descEn,
  });

  final String zoneFr;
  final String zoneEn;
  final int priceChf;
  final String? priceRangeLabel;
  final bool isLocalRange;
  final List<String> towns;
  final String descFr;
  final String descEn;

  int computePrice({required bool genevaCity, required bool electric}) {
    if (isLocalRange) return priceChf;
    double p = priceChf.toDouble();
    if (genevaCity) p += 10;
    if (electric) p = p * 0.9;
    return p.round();
  }
}

class FleetVehicle {
  const FleetVehicle({
    required this.id,
    required this.apiValue,
    required this.nameFr,
    required this.nameEn,
    required this.badgeFr,
    required this.badgeEn,
    required this.capacity,
    required this.luggage,
    required this.descFr,
    required this.descEn,
    required this.imageAsset,
    required this.inQuickBooking,
  });

  final String id;
  final String apiValue;
  final String nameFr;
  final String nameEn;
  final String badgeFr;
  final String badgeEn;
  final String capacity;
  final String luggage;
  final String descFr;
  final String descEn;
  final String imageAsset;
  final bool inQuickBooking;
}

class ServiceItem {
  const ServiceItem({
    required this.icon,
    required this.titleFr,
    required this.titleEn,
    required this.descFr,
    required this.descEn,
    required this.defaultCategory,
  });

  final IconData icon;
  final String titleFr;
  final String titleEn;
  final String descFr;
  final String descEn;
  final String defaultCategory;
}

class FaqItem {
  const FaqItem({
    required this.qFr,
    required this.qEn,
    required this.aFr,
    required this.aEn,
  });

  final String qFr;
  final String qEn;
  final String aFr;
  final String aEn;
}

class ClientReview {
  const ClientReview({
    required this.author,
    required this.route,
    required this.textFr,
    required this.textEn,
    required this.rating,
  });

  final String author;
  final String route;
  final String textFr;
  final String textEn;
  final int rating;
}

class CommuneInfo {
  const CommuneInfo(this.name, this.gvaPriceChf);

  final String name;
  final int gvaPriceChf;
}

class TaxiData {
  /// All 49 communes & hubs covered by City Taxis (taxiscity.ch/taxi-nyon/*)
  static const List<CommuneInfo> allCommunes = [
    CommuneInfo('Genève Aéroport', 85),
    CommuneInfo('Nyon', 85),
    CommuneInfo('Coppet', 75),
    CommuneInfo('Mies', 75),
    CommuneInfo('Founex', 75),
    CommuneInfo('Commugny', 75),
    CommuneInfo('Tannay', 75),
    CommuneInfo('Bogis-Bossey', 75),
    CommuneInfo('Chavannes-de-Bogis', 75),
    CommuneInfo('Chavannes-des-Bois', 75),
    CommuneInfo('Eysins', 80),
    CommuneInfo('Signy', 80),
    CommuneInfo('Borex', 80),
    CommuneInfo('Grens', 80),
    CommuneInfo('Arnex-sur-Nyon', 80),
    CommuneInfo('Crans-près-Céligny', 80),
    CommuneInfo('Crassier', 80),
    CommuneInfo('Chéserex', 90),
    CommuneInfo('La Rippe', 90),
    CommuneInfo('Gland', 100),
    CommuneInfo('Prangins', 100),
    CommuneInfo('Coinsins', 100),
    CommuneInfo('Vich', 100),
    CommuneInfo('Duillier', 100),
    CommuneInfo('Gingins', 100),
    CommuneInfo('Trélex', 100),
    CommuneInfo('Genolier', 110),
    CommuneInfo('Givrins', 110),
    CommuneInfo('Begnins', 110),
    CommuneInfo('Vinzel', 110),
    CommuneInfo('Bursins', 110),
    CommuneInfo('Luins', 110),
    CommuneInfo('Dully', 110),
    CommuneInfo('Bursinel', 110),
    CommuneInfo('Burtigny', 110),
    CommuneInfo('Gilly', 115),
    CommuneInfo('Tartegnin', 115),
    CommuneInfo('Arzier-Le Muids', 120),
    CommuneInfo('Bassins', 120),
    CommuneInfo('Le Vaud', 120),
    CommuneInfo('Rolle', 120),
    CommuneInfo('Perroy', 120),
    CommuneInfo('Mont-sur-Rolle', 120),
    CommuneInfo('Essertines-sur-Rolle', 120),
    CommuneInfo('Saint-Cergue', 130),
    CommuneInfo('Aubonne', 140),
    CommuneInfo('Saint-George', 140),
    CommuneInfo('Longirod', 140),
    CommuneInfo('Marchissy', 140),
    CommuneInfo('Gimel', 140),
  ];

  static const List<String> countryCodes = [
    '+41',
    '+33',
    '+49',
    '+39',
    '+44',
    '+32',
    '+1',
    '+216',
  ];

  static const List<String> passengerOptions = ['1', '2', '3', '4+'];

  static const List<String> quoteCategoriesFr = [
    'Transfert aéroport',
    'Course locale',
    'Longue distance',
    'Chauffeur privé',
    'Station de ski',
    'Groupe / Événement',
  ];

  static const List<String> quoteCategoriesEn = [
    'Airport transfer',
    'Local ride',
    'Long distance',
    'Private chauffeur',
    'Ski resort',
    'Group / Event',
  ];

  static const List<String> quoteVehicleOptions = [
    'Laissez-nous proposer',
    'Standard',
    'Premium Mercedes',
    'Van',
    'Minibus 8-16 places',
    "Bus jusqu'à 49 places",
  ];

  static const List<AirportForfait> airportForfaits = [
    AirportForfait(
      zoneFr: 'Nyon — courses locales',
      zoneEn: 'Nyon — local rides',
      priceChf: 15,
      priceRangeLabel: '15 – 25 CHF',
      isLocalRange: true,
      towns: ['Nyon gare', 'Centre', 'Hôpital', 'Quartiers'],
      descFr: 'Trajets à l’intérieur de Nyon : gare, centre, hôpital et quartiers.',
      descEn: 'Rides within Nyon: station, city center, hospital and neighborhoods.',
    ),
    AirportForfait(
      zoneFr: 'Terre Sainte',
      zoneEn: 'Terre Sainte',
      priceChf: 75,
      priceRangeLabel: null,
      isLocalRange: false,
      towns: [
        'Coppet',
        'Mies',
        'Founex',
        'Commugny',
        'Tannay',
        'Bogis-Bossey',
        'Chavannes-de-Bogis',
        'Chavannes-des-Bois',
      ],
      descFr: 'Rive du lac vers Genève Aéroport (8 communes).',
      descEn: 'Lakeshore towards Geneva Airport (8 towns).',
    ),
    AirportForfait(
      zoneFr: 'Eysins / Signy',
      zoneEn: 'Eysins / Signy',
      priceChf: 80,
      priceRangeLabel: null,
      isLocalRange: false,
      towns: ['Signy', 'Eysins', 'Borex', 'Grens', 'Arnex', 'Crans', 'Crassier'],
      descFr: 'Couronne de Nyon vers Genève Aéroport (7 communes).',
      descEn: 'Nyon belt towards Geneva Airport (7 towns).',
    ),
    AirportForfait(
      zoneFr: 'Nyon Ville',
      zoneEn: 'Nyon City',
      priceChf: 85,
      priceRangeLabel: null,
      isLocalRange: false,
      towns: ['Nyon'],
      descFr: 'Transfert direct porte-à-porte depuis Nyon vers GVA.',
      descEn: 'Direct door-to-door transfer from Nyon to GVA.',
    ),
    AirportForfait(
      zoneFr: 'Chéserex / La Rippe',
      zoneEn: 'Chéserex / La Rippe',
      priceChf: 90,
      priceRangeLabel: null,
      isLocalRange: false,
      towns: ['Chéserex', 'La Rippe'],
      descFr: 'Pied du Jura vers Genève Aéroport.',
      descEn: 'Jura foothills to Geneva Airport.',
    ),
    AirportForfait(
      zoneFr: 'Gland & bord du lac',
      zoneEn: 'Gland & Lakeshore',
      priceChf: 100,
      priceRangeLabel: null,
      isLocalRange: false,
      towns: ['Gland', 'Prangins', 'Coinsins', 'Vich', 'Duillier'],
      descFr: 'Gland et environs le long du lac (5 communes).',
      descEn: 'Gland and lakeshore area (5 towns).',
    ),
    AirportForfait(
      zoneFr: 'Gingins / Trélex',
      zoneEn: 'Gingins / Trélex',
      priceChf: 100,
      priceRangeLabel: null,
      isLocalRange: false,
      towns: ['Gingins', 'Trélex'],
      descFr: 'Coteaux au-dessus de Nyon vers Genève Aéroport.',
      descEn: 'Hills above Nyon to Geneva Airport.',
    ),
    AirportForfait(
      zoneFr: 'Genolier / Givrins',
      zoneEn: 'Genolier / Givrins',
      priceChf: 110,
      priceRangeLabel: null,
      isLocalRange: false,
      towns: ['Genolier', 'Givrins'],
      descFr: 'Clinique de Genolier & Givrins vers Genève Aéroport.',
      descEn: 'Genolier Clinic & Givrins to Geneva Airport.',
    ),
    AirportForfait(
      zoneFr: 'Begnins & vignoble',
      zoneEn: 'Begnins & Vineyards',
      priceChf: 110,
      priceRangeLabel: null,
      isLocalRange: false,
      towns: ['Begnins', 'Vinzel', 'Bursins', 'Luins', 'Dully', 'Bursinel'],
      descFr: 'Villages viticoles de La Côte vers Genève Aéroport.',
      descEn: 'La Côte vineyard villages to Geneva Airport.',
    ),
    AirportForfait(
      zoneFr: 'Burtigny',
      zoneEn: 'Burtigny',
      priceChf: 110,
      priceRangeLabel: null,
      isLocalRange: false,
      towns: ['Burtigny'],
      descFr: 'Hauts de La Côte vers Genève Aéroport.',
      descEn: 'Upper La Côte to Geneva Airport.',
    ),
    AirportForfait(
      zoneFr: 'Gilly / Tartegnin',
      zoneEn: 'Gilly / Tartegnin',
      priceChf: 115,
      priceRangeLabel: null,
      isLocalRange: false,
      towns: ['Gilly', 'Tartegnin'],
      descFr: 'Cœur du vignoble de La Côte vers GVA.',
      descEn: 'Heart of La Côte vineyards to GVA.',
    ),
    AirportForfait(
      zoneFr: 'Arzier / Bassins / Le Vaud',
      zoneEn: 'Arzier / Bassins / Le Vaud',
      priceChf: 120,
      priceRangeLabel: null,
      isLocalRange: false,
      towns: ['Arzier-Le Muids', 'Bassins', 'Le Vaud'],
      descFr: 'Balcon du Jura vers Genève Aéroport.',
      descEn: 'Jura balcony to Geneva Airport.',
    ),
    AirportForfait(
      zoneFr: 'Rolle & région',
      zoneEn: 'Rolle & Area',
      priceChf: 120,
      priceRangeLabel: null,
      isLocalRange: false,
      towns: ['Rolle', 'Perroy', 'Mont-sur-Rolle', 'Essertines-sur-Rolle'],
      descFr: 'Rolle et vignoble vers Genève Aéroport.',
      descEn: 'Rolle and surroundings to Geneva Airport.',
    ),
    AirportForfait(
      zoneFr: 'Saint-Cergue',
      zoneEn: 'Saint-Cergue',
      priceChf: 130,
      priceRangeLabel: null,
      isLocalRange: false,
      towns: ['Saint-Cergue'],
      descFr: 'Station jurassienne vers Genève Aéroport.',
      descEn: 'Jura mountain resort to Geneva Airport.',
    ),
    AirportForfait(
      zoneFr: 'Aubonne / St-George / Longirod',
      zoneEn: 'Aubonne / St-George / Longirod',
      priceChf: 140,
      priceRangeLabel: null,
      isLocalRange: false,
      towns: ['Aubonne', 'Saint-George', 'Longirod', 'Marchissy', 'Gimel'],
      descFr: 'Secteur Aubonne & Pied du Jura vers Genève Aéroport.',
      descEn: 'Aubonne & Jura sector to Geneva Airport.',
    ),
  ];

  static const List<FleetVehicle> fleet = [
    FleetVehicle(
      id: 'standard',
      apiValue: 'Standard',
      nameFr: 'Berline Standard',
      nameEn: 'Standard Sedan',
      badgeFr: 'Économique & Silencieuse',
      badgeEn: 'Quiet & Economical',
      capacity: '1–4 pax',
      luggage: '3 valises',
      descFr: 'Confortable, silencieuse et idéale pour les trajets quotidiens et aéroport.',
      descEn: 'Comfortable, quiet and ideal for daily rides and airport transfers.',
      imageAsset: 'assets/images/car_standard.jpg',
      inQuickBooking: true,
    ),
    FleetVehicle(
      id: 'premium',
      apiValue: 'Premium Mercedes',
      nameFr: 'Premium Mercedes',
      nameEn: 'Premium Mercedes',
      badgeFr: 'Première Classe',
      badgeEn: 'First Class',
      capacity: '1–3 pax',
      luggage: '3 valises',
      descFr: 'Luxe discret, cuir, eau fraîche et Wi-Fi pour vos déplacements affaires & VIP.',
      descEn: 'Discreet luxury, leather interior, water & Wi-Fi for executive and VIP travel.',
      imageAsset: 'assets/images/car_mercedes.jpg',
      inQuickBooking: true,
    ),
    FleetVehicle(
      id: 'van',
      apiValue: 'Van',
      nameFr: 'Van Mercedes',
      nameEn: 'Mercedes Van',
      badgeFr: 'Espace & Famille',
      badgeEn: 'Space & Family',
      capacity: '1–7 pax',
      luggage: '7 valises / skis',
      descFr: 'Idéal familles, équipements de ski, équipes business et transferts groupes.',
      descEn: 'Ideal for families, ski gear, corporate teams and group airport transfers.',
      imageAsset: 'assets/images/car_van.webp',
      inQuickBooking: true,
    ),
    FleetVehicle(
      id: 'minibus',
      apiValue: 'Minibus 8-16 places',
      nameFr: 'Minibus 8–16 places',
      nameEn: 'Minibus 8–16 seats',
      badgeFr: 'Sur devis',
      badgeEn: 'On quote',
      capacity: '8–16 pax',
      luggage: 'Grand coffre',
      descFr: 'Navettes privées séminaires, mariages et stations alpines.',
      descEn: 'Private shuttles for seminars, weddings and Alpine ski resorts.',
      imageAsset: 'assets/images/car_minibus.jpg',
      inQuickBooking: false,
    ),
    FleetVehicle(
      id: 'bus',
      apiValue: "Bus jusqu'à 49 places",
      nameFr: 'Autocar jusqu’à 49 places',
      nameEn: 'Coach up to 49 seats',
      badgeFr: 'Grands groupes',
      badgeEn: 'Large groups',
      capacity: '17–49 pax',
      luggage: 'Soutes complètes',
      descFr: 'Délégations, congrès à Genève, événements d’entreprise et excursions.',
      descEn: 'Delegations, Geneva conferences, corporate events and tours.',
      imageAsset: 'assets/images/car_bus.jpg',
      inQuickBooking: false,
    ),
  ];

  static const List<ServiceItem> services = [
    ServiceItem(
      icon: Icons.flight_takeoff_rounded,
      titleFr: 'Transfert Aéroport',
      titleEn: 'Airport Transfer',
      descFr: 'Genève (GVA), Zurich & Bâle avec suivi de vol inclus.',
      descEn: 'Geneva (GVA), Zurich & Basel with real-time flight tracking.',
      defaultCategory: 'Transfert aéroport',
    ),
    ServiceItem(
      icon: Icons.location_city_rounded,
      titleFr: 'Courses Locales',
      titleEn: 'Local Rides',
      descFr: 'Nyon & toute La Côte au tarif officiel Police Nyon Région.',
      descEn: 'Nyon & La Côte at the official Police Nyon Région meter rate.',
      defaultCategory: 'Course locale',
    ),
    ServiceItem(
      icon: Icons.downhill_skiing_rounded,
      titleFr: 'Stations de Ski',
      titleEn: 'Ski Resorts',
      descFr: 'Verbier, Chamonix, Zermatt, Gstaad, Courchevel, Crans-Montana.',
      descEn: 'Verbier, Chamonix, Zermatt, Gstaad, Courchevel, Crans-Montana.',
      defaultCategory: 'Station de ski',
    ),
    ServiceItem(
      icon: Icons.badge_rounded,
      titleFr: 'Chauffeur Privé',
      titleEn: 'Private Chauffeur',
      descFr: 'Mise à disposition dès 100 CHF/h pour vos journées business.',
      descEn: 'On-demand disposal from 100 CHF/h for executive schedules.',
      defaultCategory: 'Chauffeur privé',
    ),
    ServiceItem(
      icon: Icons.route_rounded,
      titleFr: 'Longue Distance',
      titleEn: 'Long Distance',
      descFr: 'Lausanne, Berne, Milan, Lyon, Paris — confort porte-à-porte.',
      descEn: 'Lausanne, Bern, Milan, Lyon, Paris — door-to-door comfort.',
      defaultCategory: 'Longue distance',
    ),
    ServiceItem(
      icon: Icons.groups_rounded,
      titleFr: 'Groupes & VIP',
      titleEn: 'Groups & VIP',
      descFr: 'Mariages, hôtels, vans, minibus et autocars jusqu’à 49 places.',
      descEn: 'Weddings, hotels, vans, minibuses and coaches up to 49 seats.',
      defaultCategory: 'Groupe / Événement',
    ),
  ];

  static const List<ClientReview> reviews = [
    ClientReview(
      author: 'Marc-Antoine D.',
      route: 'Nyon → Genève Aéroport',
      textFr: 'Chauffeur ponctuel à 5h du matin, voiture impeccable et prix forfaitaire exactement conforme.',
      textEn: 'Driver punctual at 5am, spotless car and exact flat-rate price as quoted.',
      rating: 5,
    ),
    ClientReview(
      author: 'Sophie L.',
      route: 'Coppet → Clinique Genolier',
      textFr: 'Réservation par WhatsApp confirmée en 2 minutes, conduite très douce et courtoise.',
      textEn: 'WhatsApp booking confirmed in 2 minutes, smooth and courteous driving.',
      rating: 5,
    ),
    ClientReview(
      author: 'David K.',
      route: 'GVA → Verbier (Van)',
      textFr: 'Vol retardé de 45 min, le chauffeur nous attendait quand même à la sortie avec pancarte.',
      textEn: 'Flight delayed 45 min, driver tracked it and greeted us at arrivals with a sign.',
      rating: 5,
    ),
  ];

  static const List<FaqItem> faqs = [
    FaqItem(
      qFr: 'Comment réserver un taxi rapidement ?',
      qEn: 'How can I book a taxi quickly?',
      aFr: 'Directement depuis l’onglet Réserver via WhatsApp ou par e-mail (confirmation immédiate sans créer de compte), ou par téléphone 24h/24 au +41 78 719 44 44.',
      aEn: 'Directly from the Book tab via WhatsApp or Email (instant confirmation, no account required), or by calling 24/7 at +41 78 719 44 44.',
    ),
    FaqItem(
      qFr: 'Que se passe-t-il si mon vol à Genève a du retard ?',
      qEn: 'What happens if my flight to Geneva is delayed?',
      aFr: 'Indiquez votre numéro de vol : nous suivons l’arrivée en temps réel et adaptons gratuitement la prise en charge à l’atterrissage.',
      aEn: 'Enter your flight number: we track arrivals in real time and adjust pickup automatically at no extra charge.',
    ),
    FaqItem(
      qFr: 'Quels moyens de paiement acceptez-vous ?',
      qEn: 'Which payment methods do you accept?',
      aFr: 'Espèces (CHF/EUR), cartes bancaires (Visa, Mastercard), TWINT, Apple Pay, ainsi que la facturation mensuelle pour les entreprises.',
      aEn: 'Cash (CHF/EUR), credit/debit cards (Visa, Mastercard), TWINT, Apple Pay, plus monthly invoicing for corporate clients.',
    ),
    FaqItem(
      qFr: 'Proposez-vous des véhicules électriques ou des sièges enfant ?',
      qEn: 'Do you offer electric vehicles or child seats?',
      aFr: 'Oui ! −10% sur les forfaits aéroport en véhicule électrique, et sièges bébé/rehausseurs gratuits sur simple demande dans les notes.',
      aEn: 'Yes! −10% on airport flat rates with electric vehicles, and free child/booster seats upon request in booking notes.',
    ),
  ];

  /// Official Police Nyon Région meter estimator (matches tarifs.md)
  static double estimateLocalMeter({
    required double km,
    required bool insideCity,
    required bool nightOrHoliday,
    required int luggageCount,
    required bool electricDiscount,
  }) {
    const double baseFare = 6.40;
    final double perKm = nightOrHoliday
        ? (insideCity ? 3.20 : 4.00)
        : (insideCity ? 2.80 : 3.80);
    double total = baseFare + (km * perKm) + (luggageCount * 1.0);
    if (electricDiscount) {
      total *= 0.90;
    }
    return total;
  }
}
