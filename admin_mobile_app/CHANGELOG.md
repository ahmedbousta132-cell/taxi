# Changelog — Taxi Admin Mobile (`taxi-admin`)

Toutes les versions de l'application mobile dédiée **Taxi Admin** (gestion temps réel des réservations et devis City Taxis & Taxi Drive) sont consignées ici avec leur tag Git (`taxi-admin-vX.Y.Z`), leur artefact (`taxi-admin-vX.Y.Z.apk` / `.ipa`) et leur fiche dans `docs/releases/`.

---

## [taxi-admin-v1.0.0] — 2026-12-27
**Build** : `1.0.0+1` · **Plateforme** : Android Release APK (iOS préconfiguré)  
**Artefact** : `taxi-admin-v1.0.0.apk` (`49.32 MB`, SHA-256 `6FFD7475...D1F2`)  
**Fiche détaillée** : [docs/releases/taxi-admin-v1.0.0.md](docs/releases/taxi-admin-v1.0.0.md)

### Ajouté
- **Application mobile Admin 100% autonome** (`ch.swisstaxi.admin.taxi_admin_mobile`), installable côte à côte avec l'application client `City Taxis`.
- **Connexion live aux deux centrales en production** (`https://taxiscity.ch/admin.php` et `https://taxidrive.ch/admin.php`) sans aucune modification côté VPS.
- **Toggle Mode Sombre / Mode Clair** + **Bilingue FR / EN**.
- **Session persistante optionnelle** (« Rester connecté sur cet appareil »), **Auto-sync toutes les 30s** (activable/désactivable), Pull-to-Refresh et compteur badge de demandes `Nouveau`.
- **Tableau de bord complet** : filtre marque (`Tous`, `City Taxis`, `Taxi Drive`), 6 KPIs, recherche instantanée, filtres période/plage personnalisée/type/statut, regroupement calendrier (Liste/Jour/Semaine/Mois/Année), changement de statut en direct (`?api=update_status`), appel/WhatsApp/e-mail/copie en 1 clic et export CSV.
- **Export Gradle automatique** `taxi-admin-v<version>.apk` + script `scripts/release.ps1`.

### Vérifié
- `flutter analyze` : **0 issue**.
- `flutter test` : **3/3 tests passés**.
