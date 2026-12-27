# Release `taxi-mobile-v1.1.0` — City Taxis Client

- **Date** : 2026-12-27
- **Tag Git** : `taxi-mobile-v1.1.0`
- **Version Flutter (`pubspec.yaml`)** : `1.1.0+2`
- **Plateforme livrée** : Android (Release APK) · iOS préconfiguré (`Info.plist`)
- **Artefact Android** : `taxi-mobile-v1.1.0.apk`
  - Emplacement local : `mobile_app/releases/taxi-mobile-v1.1.0.apk` (et `mobile_app/build/app/outputs/flutter-apk/taxi-mobile-v1.1.0.apk`)
  - Taille : `53.25 MB` (`55 835 106` octets)
  - SHA-256 : `F101214D39096092C46C393420121B84B26A09576B9F60440FB71D34E54285A4`

---

## 1. Changements majeurs (par rapport à `taxi-mobile-v1.0.0`)
- **Application 100% dédiée à City Taxis (`taxiscity.ch`)** :
  - Suppression du sélecteur de marque `Taxi Drive` pour concentrer l'expérience client sur City Taxis qui couvre toutes les communes de la région.
  - Libellé d'application mis à jour en **`City Taxis`** sur Android et iOS.
- **Ajout du répertoire « Près de chez vous — 49 communes & hubs »** :
  - Liste complète des 48 communes de Nyon & La Côte + Genève Aéroport (avec tarif forfaitaire GVA indicatif et fenêtre de recherche complète). Un tap pré-remplit immédiatement le formulaire Réserver.
- **Toggle Mode Sombre / Mode Clair (`Sombre` ↔ `Clair`) dans l'en-tête** :
  - **Mode Sombre** (par défaut) : palette Nocturne Luxe (`#060607` / `#0E1015` / Or Champagne `#E8C88A`).
  - **Mode Clair** : palette Suisse Executive Clair (`#F6F4EF` / `#FFFFFF` / Bleu Alpin `#123047` / Ambre `#EBA43C`).
  - Choix persisté localement via `SharedPreferences`.
- **Séparation complète de la partie Admin** :
  - Suppression complète de l'écran Admin, du bouton bouclier Admin et du service `admin.php` dans l'application client.
  - La partie Admin dispose désormais de sa propre application indépendante : `admin_mobile_app/` (`taxi-admin-v1.0.0`).
- **Zéro impact production** : aucune modification sur le VPS (GTM, SMTP, `submit.php`, `admin.php` intacts).

---

## 2. Contrôles & Qualité
- `flutter analyze` : **`No issues found!`** (0 erreur, 0 avertissement).
- `flutter test` (`test/widget_test.dart`) : **`5/5` tests passés** (50 communes/hubs, barème Nyon, forfaits +10/−10%, WhatsApp FR/EN, toggle Sombre/Clair, FR/EN et absence de bouton Admin).
- Gradle export automatique `taxi-mobile-v1.1.0.apk` vérifié.
