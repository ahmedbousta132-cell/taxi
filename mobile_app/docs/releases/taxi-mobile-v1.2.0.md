# Release `taxi-mobile-v1.2.0` — City Taxis Client

- **Date** : 2026-12-28
- **Tag Git** : `taxi-mobile-v1.2.0`
- **Version Flutter (`pubspec.yaml`)** : `1.2.0+3`
- **Plateforme livrée** : Android (Release APK) · iOS préconfiguré (`Info.plist`)
- **Artefact Android** : `taxi-mobile-v1.2.0.apk`
  - Emplacement local : `mobile_app/releases/taxi-mobile-v1.2.0.apk` (et `mobile_app/build/app/outputs/flutter-apk/taxi-mobile-v1.2.0.apk`)
  - Taille : `53.25 MB` (`55 835 106` octets)
  - SHA-256 : `1749640F2D823DAA545386C1DBAF4AE0D97FC3FB5FE347AA60BC929D2C337026`

---

## 1. Changements (par rapport à `taxi-mobile-v1.1.0`)
- **Attribution automatique du canal (`Source` & `Canal`)** :
  - Chaque **Réservation**, **Devis** ou **Message Contact** envoyé par e-mail (SMTP prod) inclut désormais `"Source": "Application Mobile"` et `"Canal": "App Mobile • Réservation / Devis / Page Contact"`.
  - Permet à **Taxi Admin (`taxi-admin-v1.1.0+`)** de séparer automatiquement les statistiques entre **Sites Web (`taxiscity.ch` / `taxidrive.ch`)**, **Application Mobile** et **Page Contact**, sans toucher une seule ligne côté VPS.
- **Zéro impact production** : GTM, SMTP, `submit.php` et `admin.php` en prod restent 100% intacts.

---

## 2. Contrôles & Qualité
- `flutter analyze` : **`No issues found!`**.
- `flutter test` : **`5/5` tests passés**.
- Export Gradle automatique `taxi-mobile-v1.2.0.apk` vérifié.
