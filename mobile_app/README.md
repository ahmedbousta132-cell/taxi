# Swiss Taxi Mobile — City Taxis & Taxi Drive (Flutter)

Application mobile Flutter (Android & iOS) regroupant l'empreinte des deux sites web en production :
- **City Taxis** (`taxiscity.ch`) — Thème Nocturne Luxe (Obsidienne & Or Champagne `#060607` / `#E8C88A`)
- **Taxi Drive** (`taxidrive.ch`) — Thème Suisse Executive Clair (Ivoire, Bleu Alpin & Ambre `#F6F4EF` / `#123047` / `#EBA43C`)

## Fonctionnalités
- **Double empreinte visuelle** : bascule instantanée entre City Taxis et Taxi Drive dans l'en-tête.
- **Bilingue FR / EN** : changement instantané français / anglais sur toute l'application.
- **Interface Client** :
  - **Accueil** : héro de marque 24/7, actions rapides (Appel, WhatsApp, Forfaits, Devis), carrousel de flotte (Standard, Mercedes, Van, Minibus, Bus), services, moyens de paiement (TWINT, Apple Pay, Visa/MC, espèces), avis clients et FAQ.
  - **Réserver** : autocomplétion d'adresse temps réel (Photon/Komoot centré sur Nyon/Genève), inversion départ/destination, numéro de vol conditionnel, sélecteur de véhicule visuel, envoi via **WhatsApp** ou **E-mail SMTP prod** (`/api/submit.php`).
  - **Forfaits & Calculateur** : 15 zones forfaits Aéroport de Genève (GVA) avec recherche de commune, options `+10 CHF Genève Ville` et `−10% Véhicule électrique`, plus calculateur officiel au compteur Police Nyon Région.
  - **Devis** : tous types de courses (aéroport, ski, longue distance, chauffeur privé, groupes/minibus/bus), envoi WhatsApp ou E-mail SMTP prod.
  - **Contact** : appel 24/7, WhatsApp direct, e-mail et formulaire de message direct.
- **Interface Admin Pro (sans aucune modification serveur)** :
  - Connexion en direct aux `admin.php` en production (`taxiscity.ch` et `taxidrive.ch`).
  - Vue unifiée ou par marque (`Tous`, `City Taxis`, `Taxi Drive`).
  - 6 KPIs temps réel, recherche instantanée, filtres période/dates personnalisées/type/statut, regroupement calendrier (Jour, Semaine, Mois, Année).
  - Mise à jour de statut en direct (`Nouveau`, `Contacté`, `Confirmé`, `Terminé`, `Annulé`), appel/WhatsApp/e-mail/copie en 1 clic et export CSV.

## Commandes de build

### Android (APK Release)
```bash
flutter pub get
flutter test
flutter build apk --release
```
Sortie : `build/app/outputs/flutter-apk/app-release.apk`

### iOS (sur macOS avec Xcode)
```bash
flutter pub get
flutter build ipa --release
```
`ios/Runner/Info.plist` inclut déjà `LSApplicationQueriesSchemes` (`https`, `tel`, `mailto`, `whatsapp`).
