# Release `taxi-admin-v1.2.0` — Logo Officiel Médaillon Obsidienne & Or `TA`

- **Date** : 2026-12-28
- **Tag Git** : `taxi-admin-v1.2.0`
- **Version Flutter (`pubspec.yaml`)** : `1.2.0+3`
- **Plateforme livrée** : Android (Release APK) · iOS (15 tailles d'icônes générées)
- **Artefact Android** : `taxi-admin-v1.2.0.apk`
  - Emplacement local : `admin_mobile_app/releases/taxi-admin-v1.2.0.apk` (et `admin_mobile_app/build/app/outputs/flutter-apk/taxi-admin-v1.2.0.apk`)
  - Taille : `50.84 MB` (`53 312 380` octets)
  - SHA-256 : `B65416CE981DA9DCE8FC8B6D43D929AB45E9708FC1A4211089B886290B2C337B`

---

## 1. Nouveautés visuelles (Identité Médaillon Inversé `TA ADMIN`)
- **Logo officiel Taxi Admin (`TA ADMIN`)** en version exécutive inversée du médaillon de référence :
  - Fond noir obsidienne subtil (`#14161E` → `#06070A`), anneau concentrique or champagne (`#F4BA63` → `#DC9332`), monogramme serif luxe **`TA`** en or et mention **`ADMIN`** épurée dessous — immédiatement distinguable du logo doré client sur l'écran d'accueil du téléphone tout en formant un duo visuel cohérent.
- **Icônes complètes Android & iOS** :
  - 5 densités Android (`mipmap-mdpi` à `mipmap-xxxhdpi`).
  - **Android Adaptive Icons (API 26+)** (`mipmap-anydpi-v26/ic_launcher.xml` + `drawable-nodpi/ic_launcher_foreground.png` & `ic_launcher_background.png`).
  - Toutes les **15 tailles iOS** `AppIcon.appiconset` (20×20 à 1024×1024, PNG RGB opaques conformes App Store).
- **Intégration dans l'interface Flutter** :
  - Logo circulaire haute définition (`assets/images/app_logo.png`) intégré sur l'écran de connexion Admin (médaillon 78×78) et dans la barre supérieure (`AppBar`).
- **Zéro impact production** : aucune modification côté VPS.

---

## 2. Contrôles & Qualité
- `flutter analyze` : **`No issues found!`**.
- `flutter test` : **`5/5` tests passés**.
- Export Gradle automatique `taxi-admin-v1.2.0.apk` vérifié.
