# Release `taxi-mobile-v1.3.0` — Logo Officiel Médaillon Or `CT`

- **Date** : 2026-12-28
- **Tag Git** : `taxi-mobile-v1.3.0`
- **Version Flutter (`pubspec.yaml`)** : `1.3.0+4`
- **Plateforme livrée** : Android (Release APK) · iOS (15 tailles d'icônes générées)
- **Artefact Android** : `taxi-mobile-v1.3.0.apk`
  - Emplacement local : `mobile_app/releases/taxi-mobile-v1.3.0.apk` (et `mobile_app/build/app/outputs/flutter-apk/taxi-mobile-v1.3.0.apk`)
  - Taille : `53.63 MB` (`56 230 776` octets)
  - SHA-256 : `9F8576296ABA4B31CD35130D0B33928B2C51FCBA78CC71C0CC1D01D82340B4F4`

---

## 1. Nouveautés visuelles (Identité Médaillon `CT`)
- **Logo officiel City Taxis (`CT`)** inspiré du médaillon doré fourni :
  - Dégradé or champagne / ambre chaleureux (`#F6C370` → `#D98E2B`), anneau concentrique bronze foncé (`#3E2D16`) et monogramme serif luxe **`CT`** en obsidienne (`#140D06`).
- **Icônes complètes Android & iOS** :
  - 5 densités Android (`mipmap-mdpi` à `mipmap-xxxhdpi`).
  - **Android Adaptive Icons (API 26+)** (`mipmap-anydpi-v26/ic_launcher.xml` + `drawable-nodpi/ic_launcher_foreground.png` & `ic_launcher_background.png`) avec zone de sécurité centrée sans rognage sur tous les lanceurs.
  - Toutes les **15 tailles iOS** `AppIcon.appiconset` (20×20 à 1024×1024, PNG RGB opaques conformes App Store).
- **Intégration dans l'interface Flutter** :
  - Logo circulaire haute définition (`assets/images/app_logo.png`) intégré dans l'en-tête principal (`lib/widgets/brand_header.dart`).
- **Zéro impact production** : aucune modification côté VPS.

---

## 2. Contrôles & Qualité
- `flutter analyze` : **`No issues found!`**.
- `flutter test` : **`5/5` tests passés**.
- Export Gradle automatique `taxi-mobile-v1.3.0.apk` vérifié.
