# Release `taxi-admin-v1.1.0` — Taxi Admin (Graphiques, Revenus & Stats Sites/Villes)

- **Date** : 2026-12-28
- **Tag Git** : `taxi-admin-v1.1.0`
- **Version Flutter (`pubspec.yaml`)** : `1.1.0+2`
- **Identifiant Android / iOS** : `ch.swisstaxi.admin.taxi_admin_mobile`
- **Artefact Android** : `taxi-admin-v1.1.0.apk`
  - Emplacement local : `admin_mobile_app/releases/taxi-admin-v1.1.0.apk` (et `admin_mobile_app/build/app/outputs/flutter-apk/taxi-admin-v1.1.0.apk`)
  - Taille : `50.20 MB` (`52 633 350` octets)
  - SHA-256 : `567B83670A660EF247532671955427FA567C7283A7E7E9B523280E80A339C9DC`

---

## 1. Nouveautés majeures (4 onglets dédiés)

### Onglet 1 — **Demandes** (Recherche avancée & Dispatch)
- Recherche globale instantanée par nom, téléphone, e-mail, ville/commune, destination, canal (`web`, `app mobile`), type, statut ou notes.
- Filtres supplémentaires par canal (**🌐 Site Web** / **📱 App Mobile**) et par type (**Réservations**, **Devis**, **Contacts**).
- Badge **CHF estimé / réel** cliquable directement sur chaque carte pour ajuster le montant encaissé.

### Onglet 2 — **Graphiques** (`lib/screens/charts_tab.dart`, `lib/widgets/admin_charts.dart`)
- Sélecteur de site (`Tous`, `City Taxis`, `Taxi Drive`) et de période (`7 jours`, `30 jours`, `6 mois`, `12 mois`, `Tout`).
- **Graphique d'évolution** (barres interactives) basculable entre **Volume de demandes** et **Revenus (CHF)**.
- **Donut des statuts** (`Nouveau`, `Contacté`, `Confirmé`, `Terminé`, `Annulé`) avec pourcentages.
- **Graphique des canaux** : Site Web City Taxis, Site Web Taxi Drive, Application Mobile.
- **Graphique des types** : Réservations, Devis, Contacts.

### Onglet 3 — **Revenus** (`lib/screens/revenue_tab.dart`, `lib/core/analytics_engine.dart`)
- **Estimation automatique de l'argent gagné (CHF)** pour les courses déjà effectuées (`Terminé` ou `Confirmé` dont la date/heure de course est déjà passée).
- Distinction claire entre :
  - **Argent gagné (Courses réalisées)**,
  - **Confirmé à venir (Prévisionnel)**,
  - **Potentiel en attente (`Nouveau` / `Contacté`)** — `Annulé` et `Contact` comptés à `0 CHF`.
- Moteur tarifaire suisse basé sur les **48 communes forfaits GVA** (`75–140 CHF`), `+10 CHF` Genève Ville, destinations longues distances & stations de ski, coefficient véhicule (`Mercedes`, `Van`, `Minibus`, `Bus`) et `×2` sur les allers-retours.
- **Saisie du prix réel encaissé (CHF)** par course (persistée localement) + graphique mensuel des revenus gagnés (6 mois) + comparatif `City Taxis CHF` vs `Taxi Drive CHF`.

### Onglet 4 — **Sites & Villes** (`lib/screens/sites_towns_tab.dart`)
- **Statistiques séparées par site** : cartes comparatives côte à côte **City Taxis (`taxiscity.ch`)** vs **Taxi Drive (`taxidrive.ch`)** (Total, Gagné CHF, Réservations, Devis, Contacts, Web vs App Mobile, Taux de conversion).
- **Origine des contacts & leads** : ventilation dédiée Site Web City Taxis, Site Web Taxi Drive, Application Mobile et Page Contact (tous canaux + détail par site).
- **Classement Multi-Villes (City Taxis 48+ communes)** : recherche par ville, nombre de demandes, revenu gagné et volume estimé par commune ; toucher une ville ouvre directement l'onglet **Demandes** filtré sur cette ville.

---

## 2. Contrôles & Qualité
- `flutter analyze` : **`No issues found!`**.
- `flutter test` (`test/widget_test.dart`) : **`5/5` tests passés** (parseur `RAW_SUBMISSIONS`, CSV avec canal, `FareEstimator` forfaits/A-R/courses réalisées/prix réel, `AnalyticsEngine` séparation par site/canal/ville, test widget 4 onglets + Light/Dark + FR/EN).
- **Production VPS 100% intacte** (aucune modification côté serveur).
