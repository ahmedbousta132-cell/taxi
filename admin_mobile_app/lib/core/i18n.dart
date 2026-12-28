enum AdminLang { fr, en }

class AdminStrings {
  const AdminStrings(this.lang);

  final AdminLang lang;
  bool get isFr => lang == AdminLang.fr;

  String t(String fr, String en) => isFr ? fr : en;

  String get appTitle => t('Taxi Admin', 'Taxi Admin');
  String get loginTitle => t('Gestion des Réservations', 'Booking Management');
  String get loginSub => t(
        'Connexion en direct aux centrales City Taxis (taxiscity.ch) & Taxi Drive (taxidrive.ch).',
        'Live connection to City Taxis (taxiscity.ch) & Taxi Drive (taxidrive.ch) dashboards.',
      );
  String get passwordHint =>
      t('Mot de passe administrateur', 'Administrator password');
  String get rememberSession =>
      t('Rester connecté sur cet appareil', 'Stay signed in on this device');
  String get signIn => t('Accéder au tableau de bord', 'Sign in to dashboard');
  String get wrongPassword => t('Mot de passe incorrect.', 'Incorrect password.');
  String get logout => t('Déconnexion', 'Sign out');

  // Bottom tabs
  String get tabBookings => t('Demandes', 'Bookings');
  String get tabCharts => t('Graphiques', 'Charts');
  String get tabRevenue => t('Revenus', 'Revenue');
  String get tabSitesTowns => t('Sites & Villes', 'Sites & Towns');

  // Filters & search
  String get searchHint => t(
      'Rechercher nom, tél, ville, trajet, canal...',
      'Search name, phone, city, route, channel...');
  String get all => t('Tous', 'All');
  String get today => t('Aujourd’hui', 'Today');
  String get yesterday => t('Hier', 'Yesterday');
  String get week => t('Semaine', 'Week');
  String get month => t('Mois', 'Month');
  String get year => t('Année', 'Year');
  String get customDates => t('Dates', 'Dates');
  String get total => t('Total', 'Total');
  String get bookings => t('Réservations', 'Bookings');
  String get quotes => t('Devis', 'Quotes');
  String get contacts => t('Contacts', 'Contacts');
  String get webChannel => t('Site Web', 'Website');
  String get mobileChannel => t('App Mobile', 'Mobile App');
  String get noResults => t(
        'Aucune demande ne correspond à vos filtres.',
        'No requests match your current filters.',
      );
  String get copied => t('Résumé copié !', 'Summary copied!');
  String get csvCopied =>
      t('Export CSV copié dans le presse-papier !', 'CSV copied to clipboard!');
  String get statusSaved =>
      t('Statut mis à jour en direct', 'Status updated live');
  String get statusError =>
      t('Erreur lors de la mise à jour du statut', 'Failed to update status');
  String get groupList => t('Liste', 'List');
  String get groupDay => t('Par jour', 'By day');
  String get groupWeek => t('Par semaine', 'By week');
  String get groupMonth => t('Par mois', 'By month');
  String get groupYear => t('Par année', 'By year');
  String get autoRefreshOn => t('Auto-sync 30s activée', '30s Auto-sync ON');
  String get autoRefreshOff => t('Auto-sync en pause', 'Auto-sync paused');

  // Charts & Revenue
  String get chartsTitle => t('Analyses & Graphiques', 'Analytics & Charts');
  String get evolutionTitle =>
      t('Évolution des demandes & revenus', 'Requests & Revenue Trend');
  String get statusBreakdownTitle =>
      t('Répartition par statut', 'Status Breakdown');
  String get channelBreakdownTitle =>
      t('Canaux : Sites Web, App Mobile & Contact',
          'Channels: Websites, Mobile App & Contact');
  String get typeBreakdownTitle =>
      t('Types : Réservations, Devis & Contacts',
          'Types: Bookings, Quotes & Contacts');
  String get earnedMoneyTitle =>
      t('Argent gagné (Courses réalisées)', 'Earned Revenue (Completed Rides)');
  String get earnedMoneySub => t(
        'Inclut les courses « Terminé » et « Confirmé » dont la date est déjà passée.',
        'Includes "Terminé" rides and "Confirmé" rides whose scheduled date has passed.',
      );
  String get upcomingConfirmedTitle =>
      t('Confirmé à venir', 'Upcoming Confirmed');
  String get pipelineTitle => t('Potentiel en attente', 'Pending Pipeline');
  String get editRealFare => t('Modifier le montant réel (CHF)', 'Edit real fare (CHF)');
  String get resetEstimate => t('Revenir à l’estimation', 'Reset to estimate');
  String get realPriceTag => t('Réel', 'Real');
  String get estimatedTag => t('Estimé', 'Est.');
  String get completedRideTag => t('Course effectuée', 'Completed');
  String get upcomingRideTag => t('À venir', 'Upcoming');
  String get save => t('Enregistrer', 'Save');
  String get cancel => t('Annuler', 'Cancel');

  // Sites & Towns
  String get sitesComparisonTitle =>
      t('Statistiques séparées par site', 'Separated Stats by Site');
  String get contactOriginTitle =>
      t('Origine des contacts & demandes', 'Contact & Lead Origin');
  String get multiTownTitle =>
      t('Performance par ville (City Taxis Multi-Villes)',
          'Performance by Town (City Taxis Multi-Town)');
  String get searchTownHint =>
      t('Filtrer une ville (Nyon, Coppet, Rolle...)',
          'Filter a town (Nyon, Coppet, Rolle...)');
  String get conversionRate => t('Conversion', 'Conversion');
  String get tapToFilter =>
      t('Touchez une ville pour voir ses demandes', 'Tap a town to view its bookings');
}
