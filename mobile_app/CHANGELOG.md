# Changelog — Swiss Taxi Mobile (`taxi-mobile`)

Toutes les versions notables de l'application mobile Flutter **Swiss Taxi (City Taxis & Taxi Drive)** sont documentées ici, accompagnées de leur tag Git (`taxi-mobile-vX.Y.Z`), de leur artefact (`taxi-mobile-vX.Y.Z.apk` / `.ipa`) et d'une fiche détaillée dans `docs/releases/`.

---

## [taxi-mobile-v1.3.0] — 2026-12-28
**Build** : `1.3.0+4` · **Plateforme** : Android Release APK + icônes iOS complètes  
**Artefact** : `taxi-mobile-v1.3.0.apk` (`53.63 MB`, SHA-256 `9F857629...B4F4`)  
**Fiche détaillée** : [docs/releases/taxi-mobile-v1.3.0.md](docs/releases/taxi-mobile-v1.3.0.md)

### Ajouté / Modifié
- **Logo officiel médaillon or `CT`** inspiré du médaillon de référence (dégradé or champagne, anneau bronze foncé, monogramme serif `CT`).
- Génération complète des icônes **Android** (5 densités + **Adaptive Icons** API 26+), **iOS** (15 tailles `AppIcon.appiconset`) et intégration du logo dans l'en-tête de l'application (`BrandHeader`).

### Vérifié
- `flutter analyze` : **0 issue**.
- `flutter test` : **5/5 tests passés**.

---

## [taxi-mobile-v1.2.0] — 2026-12-28
**Build** : `1.2.0+3` · **Plateforme** : Android Release APK (iOS préconfiguré)  
**Artefact** : `taxi-mobile-v1.2.0.apk` (`53.25 MB`, SHA-256 `1749640F...7026`)  
**Fiche détaillée** : [docs/releases/taxi-mobile-v1.2.0.md](docs/releases/taxi-mobile-v1.2.0.md)

### Ajouté
- Marquage automatique `"Source": "Application Mobile"` et `"Canal"` sur les formulaires **Réserver**, **Devis** et **Contact** afin de remonter des statistiques séparées par canal dans **Taxi Admin v1.1.0** (sans aucune modification serveur en prod).

### Vérifié
- `flutter analyze` : **0 issue**.
- `flutter test` : **5/5 tests passés**.

---

## [taxi-mobile-v1.1.0] — 2026-12-27
**Build** : `1.1.0+2` · **Plateforme** : Android Release APK (iOS préconfiguré)  
**Artefact** : `taxi-mobile-v1.1.0.apk` (`53.25 MB`, SHA-256 `F101214D...85A4`)  
**Fiche détaillée** : [docs/releases/taxi-mobile-v1.1.0.md](docs/releases/taxi-mobile-v1.1.0.md)

### Modifié / Ajouté
- **Client 100% City Taxis (`taxiscity.ch`)** : suppression du sélecteur `Taxi Drive` pour garder uniquement l'univers City Taxis avec toutes les communes.
- **Toggle Mode Sombre / Mode Clair** dans l'en-tête (Nocturne Luxe `#060607`/`#E8C88A` ↔ Suisse Executive Clair `#F6F4EF`/`#123047`/`#EBA43C`), persisté localement.
- **Répertoire « Près de chez vous »** : 49 communes & hubs (les 48 communes de Nyon/La Côte + Genève Aéroport) avec recherche et pré-remplissage direct vers Réserver.
- **Séparation de la partie Admin** : retirée de l'application client et déplacée vers sa propre application mobile dédiée (`../admin_mobile_app/`, tag `taxi-admin-v1.0.0`).
- Nom affiché Android/iOS passé à **City Taxis**.

### Vérifié
- `flutter analyze` : **0 issue**.
- `flutter test` : **5/5 tests passés**.

---

## [taxi-mobile-v1.0.0] — 2026-12-27
**Build** : `1.0.0+1` · **Plateforme** : Android Release APK (iOS préconfiguré)  
**Artefact** : `taxi-mobile-v1.0.0.apk` (`53.73 MB`)  
**Fiche détaillée** : [docs/releases/taxi-mobile-v1.0.0.md](docs/releases/taxi-mobile-v1.0.0.md)

### Ajouté
- **Double identité de marque en temps réel** :
  - **City Taxis (`CT`)** : thème sombre Nocturne Luxe (`#060607` / `#E8C88A`, connecté à `https://taxiscity.ch`).
  - **Taxi Drive (`TD`)** : thème clair Suisse Executive (`#F6F4EF` / `#123047` / `#EBA43C`, connecté à `https://taxidrive.ch`).
- **Bilingue FR / EN** instantané dans l'en-tête (`FR` / `EN`) avec persistance locale.
- **Accueil** : héro de marque 24/7 avec visuels officiels, actions rapides (Forfaits, Devis, Appel `+41 78 719 44 44`, WhatsApp), carrousel de flotte (Standard, Premium Mercedes, Van, Minibus 8–16, Autocar 49 places), grille de 6 services, moyens de paiement (TWINT, Apple Pay, Visa/MC, CHF/EUR, Facture Pro), avis clients et FAQ dépliable.
- **Réserver** : formulaire complet avec autocomplétion d'adresse Photon/Komoot, inversion départ/destination, raccourcis Genève Aéroport & Nyon Gare, champ N° de vol conditionnel, sélecteur de véhicule illustré, mémorisation des coordonnées client, double soumission **WhatsApp** + **E-mail SMTP prod** (`/api/submit.php`).
- **Forfaits & Calculateur** : 15 zones forfaits Genève Aéroport (GVA) avec recherche de commune, modificateurs `+10 CHF Genève Ville` et `−10% Véhicule électrique`, calculateur officiel au compteur Police Nyon Région, et pré-remplissage en 1 clic vers Réserver.
- **Devis** : 6 types de courses, Aller simple / Aller-retour, 6 catégories de véhicules jusqu'à 49 places, envoi WhatsApp ou SMTP prod.
- **Contact** : appel 24/7, WhatsApp, e-mail et formulaire de message direct.
- **Espace Admin Pro** : connexion live aux deux `admin.php` de production (sans aucune modification serveur), vue unifiée `CT + TD` ou filtrée par marque, 6 KPIs, recherche, filtres période/dates personnalisées/type/statut, regroupement calendrier (Liste/Jour/Semaine/Mois/Année), mise à jour de statut en direct, appel/WhatsApp/e-mail/copie en 1 clic et export CSV.
- **Outillage Release** : export automatique `taxi-mobile-v<version>.apk` dans Gradle (`android/app/build.gradle.kts`) et script `scripts/release.ps1`.

### Vérifié
- `flutter analyze` : **0 issue**.
- `flutter test` : **6/6 tests passés**.
- Vérification lecture seule des deux endpoints `admin.php` en prod (City Taxis : 99 entrées, Taxi Drive : 50 entrées) sans aucune écriture en prod.
