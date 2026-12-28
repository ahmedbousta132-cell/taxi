# Changelog — Taxi Admin Mobile (`taxi-admin`)

Toutes les versions de l'application mobile dédiée **Taxi Admin** (gestion temps réel des réservations et devis City Taxis & Taxi Drive) sont consignées ici avec leur tag Git (`taxi-admin-vX.Y.Z`), leur artefact (`taxi-admin-vX.Y.Z.apk` / `.ipa`) et leur fiche dans `docs/releases/`.

---

## [taxi-admin-v1.2.0] — 2026-12-28
**Build** : `1.2.0+3` · **Plateforme** : Android Release APK + icônes iOS complètes  
**Artefact** : `taxi-admin-v1.2.0.apk` (`50.84 MB`, SHA-256 `B65416CE...337B`)  
**Fiche détaillée** : [docs/releases/taxi-admin-v1.2.0.md](docs/releases/taxi-admin-v1.2.0.md)

### Ajouté / Modifié
- **Logo officiel médaillon inversé obsidienne & or `TA ADMIN`** assorti au logo client City Taxis tout en restant instantanément reconnaissable sur l'écran d'accueil.
- Génération complète des icônes **Android** (5 densités + **Adaptive Icons** API 26+), **iOS** (15 tailles `AppIcon.appiconset`) et intégration du logo sur l'écran de connexion et l'en-tête (`AppBar`).

### Vérifié
- `flutter analyze` : **0 issue**.
- `flutter test` : **5/5 tests passés**.

---

## [taxi-admin-v1.1.0] — 2026-12-28
**Build** : `1.1.0+2` · **Plateforme** : Android Release APK (iOS préconfiguré)  
**Artefact** : `taxi-admin-v1.1.0.apk` (`50.20 MB`, SHA-256 `567B8367...9C9DC`)  
**Fiche détaillée** : [docs/releases/taxi-admin-v1.1.0.md](docs/releases/taxi-admin-v1.1.0.md)

### Ajouté
- **Navigation 4 onglets** : **Demandes**, **Graphiques**, **Revenus**, **Sites & Villes**.
- **Graphiques interactifs** (Dark & Light Mode) : évolution demandes / CHF (7j, 30j, 6m, 12m, tout), donut statuts, répartition par canal (Sites Web, App Mobile) et par type (Réservations, Devis, Contacts).
- **Estimation d'argent gagné (CHF)** : calcul automatique des gains sur les courses réalisées (`Terminé` ou `Confirmé` passé) vs `Confirmé à venir` vs `En attente`, basé sur les 48 communes GVA + stations + A/R + véhicule, avec édition du prix réel encaissé par course.
- **Statistiques séparées par site & multi-villes** : comparatif `City Taxis` vs `Taxi Drive`, origine des contacts (Sites Web / App Mobile / Page Contact) et classement recherchable par ville avec redirection vers les demandes de la ville.
- **Recherche avancée** + filtres canal (`🌐 Site Web` / `📱 App Mobile`) et `Contacts` dans l'onglet Demandes.

### Vérifié
- `flutter analyze` : **0 issue**.
- `flutter test` : **5/5 tests passés**.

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
