enum AppLang { fr, en }

class S {
  const S(this.lang);

  final AppLang lang;
  bool get isFr => lang == AppLang.fr;

  String t(String fr, String en) => isFr ? fr : en;

  // Navigation
  String get navHome => t('Accueil', 'Home');
  String get navBook => t('Réserver', 'Book');
  String get navRates => t('Forfaits', 'Rates');
  String get navQuote => t('Devis', 'Quote');
  String get navContact => t('Contact', 'Contact');

  // Top bar & Brand
  String get available247 => t('Nyon • Disponible 24/7', 'Nyon • Available 24/7');
  String get adminPro => t('Espace Admin', 'Admin Portal');
  String get heroHeadlineCity => t(
        'City Taxis, à votre service.\nOù que vous alliez.',
        'City Taxis, at your service.\nWherever you go.',
      );
  String get heroHeadlineDrive => t(
        'Taxi Drive, à votre service.\nOù que vous alliez.',
        'Taxi Drive, at your service.\nWherever you go.',
      );
  String get heroSub => t(
        'Chauffeur privé & transferts Aéroport de Genève (GVA), Nyon, La Côte et toute la Suisse. Sans compte, confirmation immédiate.',
        'Private chauffeur & Geneva Airport (GVA) transfers, Nyon, La Côte and all of Switzerland. No account needed, instant confirmation.',
      );

  // Quick actions
  String get bookNow => t('Réserver', 'Book a ride');
  String get airportRates => t('Forfaits GVA', 'GVA Rates');
  String get getQuote => t('Devis gratuit', 'Free Quote');
  String get call247 => t('Appeler 24/7', 'Call 24/7');
  String get whatsappDirect => t('WhatsApp', 'WhatsApp');

  // Home sections
  String get fleetEyebrow => t('LA FLOTTE', 'THE FLEET');
  String get fleetTitle => t('Choisissez votre arrivée', 'Choose your arrival');
  String get servicesEyebrow => t('NOS SERVICES', 'OUR SERVICES');
  String get servicesTitle =>
      t('Un standard, partout en Suisse', 'One standard across Switzerland');
  String get paymentsTitle => t('Paiement flexible à bord', 'Flexible onboard payment');
  String get paymentsSub => t(
        'Espèces, Visa, Mastercard, TWINT, Apple Pay et facturation mensuelle entreprise.',
        'Cash, Visa, Mastercard, TWINT, Apple Pay & monthly corporate billing.',
      );
  String get reviewsTitle => t('Ce que disent nos clients', 'What our clients say');
  String get faqTitle => t('Questions fréquentes', 'Frequently asked questions');
  String get bookThisVehicle => t('Choisir ce véhicule', 'Select vehicle');

  // Booking form
  String get bookingTitle => t('Réserver une course', 'Book a ride');
  String get bookingSub => t(
        'Confirmation immédiate via WhatsApp ou par e-mail (SMTP). Suivi de vol inclus.',
        'Instant confirmation via WhatsApp or Email (SMTP). Flight tracking included.',
      );
  String get pickupAddress => t('Adresse de départ', 'Pickup address');
  String get pickupAddressHint =>
      t('Rue, hôtel, gare, terminal...', 'Street, hotel, station, terminal...');
  String get pickupCity => t('Ville de départ', 'Pickup city');
  String get pickupCityHint => t('Ex. Nyon, Coppet, Gland...', 'e.g. Nyon, Coppet, Gland...');
  String get destinationCity => t('Destination', 'Destination');
  String get destinationHint =>
      t('Ex. Aéroport de Genève, Lausanne...', 'e.g. Geneva Airport, Lausanne...');
  String get genevaAirportQuick => t('Genève Aéroport (GVA)', 'Geneva Airport (GVA)');
  String get dateLabel => t('Date', 'Date');
  String get timeLabel => t('Heure', 'Time');
  String get passengersLabel => t('Passagers', 'Passengers');
  String get vehicleLabel => t('Véhicule', 'Vehicle');
  String get tripTypeLabel => t('Type de trajet', 'Trip type');
  String get oneWay => t('Aller simple', 'One-way');
  String get roundTrip => t('Aller-retour', 'Round trip');
  String get flightNumber => t('N° de vol (optionnel)', 'Flight number (optional)');
  String get flightHint => t('Ex. LX 2805, EZS 1432', 'e.g. LX 2805, EZS 1432');
  String get fullName => t('Nom complet', 'Full name');
  String get phoneLabel => t('Téléphone', 'Phone');
  String get emailLabel => t('Adresse e-mail', 'Email address');
  String get notesLabel => t('Notes / bagages / siège enfant', 'Notes / luggage / child seat');
  String get confirmWhatsapp => t('Confirmer via WhatsApp', 'Confirm via WhatsApp');
  String get confirmEmail => t('Confirmer par e-mail', 'Confirm by Email');
  String get sending => t('Envoi en cours...', 'Sending...');

  // Rates / Forfaits
  String get ratesTitle => t('Forfaits & Calculateur', 'Flat Rates & Calculator');
  String get ratesSub => t(
        'Forfaits porte-à-porte vers l’Aéroport de Genève (GVA) et simulateur officiel au compteur.',
        'Door-to-door flat rates to Geneva Airport (GVA) and official meter estimator.',
      );
  String get tabForfaits => t('Forfaits Aéroport', 'Airport Flat Rates');
  String get tabCalculator => t('Calculateur Local', 'Local Estimator');
  String get searchTownHint =>
      t('Rechercher une commune (Nyon, Coppet, Rolle...)', 'Search a town (Nyon, Coppet, Rolle...)');
  String get genevaCityPlus10 => t('Genève Ville (+10 CHF)', 'Geneva City (+10 CHF)');
  String get electricMinus10 => t('Véhicule électrique (−10%)', 'Electric vehicle (−10%)');
  String get fromPrice => t('dès', 'from');
  String get reserveForfait => t('Réserver ce forfait', 'Book this flat rate');
  String get calcDistance => t('Distance estimée (km)', 'Estimated distance (km)');
  String get calcInsideCity => t('Intérieur ville (2.80 CHF/km)', 'Inside town (2.80 CHF/km)');
  String get calcOutsideCity => t('Extérieur ville (3.80 CHF/km)', 'Outside town (3.80 CHF/km)');
  String get calcNightTariff =>
      t('Nuit (22h–06h), dimanche ou férié', 'Night (10pm–6am), Sunday or holiday');
  String get calcLuggage => t('Bagages / skis / poussette (+1 CHF/pc)', 'Luggage / skis / stroller (+1 CHF/pc)');
  String get calcEstimateLabel => t('Estimation officielle TTC', 'Official TTC Estimate');
  String get calcOfficialNote => t(
        'Barème officiel Police Nyon Région : prise en charge 6.40 CHF · attente 60 CHF/h.',
        'Official Police Nyon Région tariff: base fare 6.40 CHF · waiting 60 CHF/h.',
      );
  String get bookEstimate => t('Réserver avec cette estimation', 'Book with this estimate');

  // Devis / Quote
  String get quoteTitle => t('Demande de devis', 'Request a Quote');
  String get quoteSub => t(
        'Longue distance, stations de ski, chauffeur privé, groupes (van, minibus, bus) ou événements. Réponse rapide sous 2h.',
        'Long distance, ski resorts, private chauffeur, groups (van, minibus, bus) or events. Fast reply within 2 hours.',
      );
  String get rideCategoryLabel => t('Type de course', 'Service type');
  String get sendWhatsapp => t('Envoyer via WhatsApp', 'Send via WhatsApp');
  String get sendEmail => t('Envoyer par e-mail', 'Send by Email');
  String get detailsLabel => t('Détails de votre demande', 'Request details');

  // Contact
  String get contactTitle => t('Contact & Dispatch 24/7', 'Contact & 24/7 Dispatch');
  String get contactSub => t(
        'Une question urgente, un compte entreprise ou un transfert sur mesure ? Notre centrale à Nyon vous répond à toute heure.',
        'Urgent question, corporate account or bespoke transfer? Our Nyon dispatch answers anytime.',
      );
  String get subjectLabel => t('Sujet', 'Subject');
  String get messageLabel => t('Votre message', 'Your message');
  String get coverageTitle => t('Zone de couverture', 'Coverage Area');
  String get coverageBody => t(
        'Basés à Nyon (Vaud), nous desservons toute La Côte (Coppet, Gland, Rolle, Aubonne, Saint-Cergue), Genève Aéroport (GVA), Lausanne, Zurich, Bâle, les stations alpines et pays voisins.',
        'Based in Nyon (Vaud), serving all of La Côte (Coppet, Gland, Rolle, Aubonne, Saint-Cergue), Geneva Airport (GVA), Lausanne, Zurich, Basel, Alpine ski resorts and neighboring countries.',
      );

  // Validation & feedback
  String get errRequired => t('Champ requis', 'Required field');
  String get errName => t('Veuillez indiquer votre nom (min. 2 car.)', 'Please enter your name (min 2 chars)');
  String get errPhone => t('Numéro de téléphone invalide', 'Invalid phone number');
  String get errEmail => t('Adresse e-mail invalide', 'Invalid email address');
  String get sentSuccessTitle => t('Demande transmise !', 'Request sent!');
  String get sentSuccessBody => t(
        'Votre demande a bien été enregistrée et envoyée par e-mail à notre dispatch. Nous vous confirmons très rapidement.',
        'Your request has been saved and emailed to our dispatch. We will confirm shortly.',
      );
  String get waOpenedTitle => t('WhatsApp prêt !', 'WhatsApp ready!');
  String get waOpenedBody => t(
        'Le récapitulatif a été ouvert dans WhatsApp. Appuyez sur Envoyer pour une confirmation immédiate.',
        'Your summary opened in WhatsApp. Tap Send for instant confirmation.',
      );
  String get smtpFailTryWa => t(
        'L’envoi e-mail n’a pas abouti. Vous pouvez réessayer ou envoyer instantanément via WhatsApp.',
        'Email delivery failed. You can retry or send instantly via WhatsApp.',
      );
  String get ok => t('OK', 'OK');

  // Admin
  String get adminLoginTitle => t('Gestion des Réservations', 'Booking Management');
  String get adminLoginSub => t(
        'Connexion en direct aux tableaux de bord City Taxis & Taxi Drive (sans modifier la prod).',
        'Live connection to City Taxis & Taxi Drive dashboards (zero prod changes).',
      );
  String get adminPasswordHint => t('Mot de passe administrateur', 'Administrator password');
  String get adminSignIn => t('Accéder au tableau de bord', 'Sign in to dashboard');
  String get adminWrongPwd => t('Mot de passe incorrect.', 'Incorrect password.');
  String get adminLogout => t('Déconnexion', 'Sign out');
  String get adminSearchHint =>
      t('Rechercher nom, tél, ville, trajet...', 'Search name, phone, city, route...');
  String get adminAll => t('Tous', 'All');
  String get adminToday => t('Aujourd’hui', 'Today');
  String get adminYesterday => t('Hier', 'Yesterday');
  String get adminWeek => t('Semaine', 'Week');
  String get adminMonth => t('Mois', 'Month');
  String get adminYear => t('Année', 'Year');
  String get adminCustom => t('Dates', 'Dates');
  String get adminTotal => t('Total', 'Total');
  String get adminBookings => t('Réservations', 'Bookings');
  String get adminQuotes => t('Devis', 'Quotes');
  String get adminNoResults => t(
        'Aucune demande ne correspond à vos filtres.',
        'No requests match your current filters.',
      );
  String get adminCopied => t('Résumé copié !', 'Summary copied!');
  String get adminCsvCopied => t('Export CSV copié dans le presse-papier !', 'CSV copied to clipboard!');
  String get adminStatusSaved => t('Statut mis à jour en prod', 'Status updated live');
  String get adminStatusError => t('Erreur de mise à jour du statut', 'Failed to update status');
  String get adminGroupList => t('Liste', 'List');
  String get adminGroupDay => t('Par jour', 'By day');
  String get adminGroupWeek => t('Par semaine', 'By week');
  String get adminGroupMonth => t('Par mois', 'By month');
  String get adminGroupYear => t('Par année', 'By year');
}
