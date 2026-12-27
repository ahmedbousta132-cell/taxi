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
  String get searchHint => t(
      'Rechercher nom, tél, ville, trajet...',
      'Search name, phone, city, route...');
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
  String get noResults => t(
        'Aucune demande ne correspond à vos filtres.',
        'No requests match your current filters.',
      );
  String get copied => t('Résumé copié !', 'Summary copied!');
  String get csvCopied =>
      t('Export CSV copié dans le presse-papier !', 'CSV copied to clipboard!');
  String get statusSaved => t('Statut mis à jour en direct', 'Status updated live');
  String get statusError =>
      t('Erreur lors de la mise à jour du statut', 'Failed to update status');
  String get groupList => t('Liste', 'List');
  String get groupDay => t('Par jour', 'By day');
  String get groupWeek => t('Par semaine', 'By week');
  String get groupMonth => t('Par mois', 'By month');
  String get groupYear => t('Par année', 'By year');
  String get autoRefreshOn => t('Auto-sync 30s activée', '30s Auto-sync ON');
  String get autoRefreshOff => t('Auto-sync en pause', 'Auto-sync paused');
}
