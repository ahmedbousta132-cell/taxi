# Historique du Projet — Taxi (City Taxis & Taxi Drive)

Ce fichier conserve l'historique chronologique complet de toutes les opérations réalisées sur le projet **City Taxis (`taxiscity.ch`)**, **Taxi Drive (`taxidrive.ch`)** et l'application mobile Flutter **Swiss Taxi (`mobile_app`)**.

---

## 2026-12-28 — Logos Officiels Médaillon Or/Obsidienne : `taxi-mobile-v1.3.0` & `taxi-admin-v1.2.0`
- **Tags Git** : `taxi-mobile-v1.3.0` et `taxi-admin-v1.2.0`
- **Artefacts Android** :
  - Client City Taxis : `mobile_app/releases/taxi-mobile-v1.3.0.apk` (`53.63 MB`, SHA-256 : `9F8576296ABA4B31CD35130D0B33928B2C51FCBA78CC71C0CC1D01D82340B4F4`)
  - Admin Pro : `admin_mobile_app/releases/taxi-admin-v1.2.0.apk` (`50.84 MB`, SHA-256 : `B65416CE981DA9DCE8FC8B6D43D929AB45E9708FC1A4211089B886290B2C337B`)
- **Fiches détaillées** :
  - [mobile_app/docs/releases/taxi-mobile-v1.3.0.md](mobile_app/docs/releases/taxi-mobile-v1.3.0.md) · [mobile_app/CHANGELOG.md](mobile_app/CHANGELOG.md)
  - [admin_mobile_app/docs/releases/taxi-admin-v1.2.0.md](admin_mobile_app/docs/releases/taxi-admin-v1.2.0.md) · [admin_mobile_app/CHANGELOG.md](admin_mobile_app/CHANGELOG.md)
- **Résumé des réalisations** :
  - Création d'un duo de logos inspirés du médaillon doré `TD` : **City Taxis (`CT`)** en médaillon or champagne & bronze foncé, et **Taxi Admin (`TA ADMIN`)** en version inversée obsidienne & or champagne.
  - Génération complète pour les deux apps : Android 5 densités + Adaptive Icons (API 26+), iOS 15 tailles (`AppIcon.appiconset`), et intégration directe dans les en-têtes Flutter + écran de connexion Admin.
  - **Vérifications** : `flutter analyze` (0 issue sur les 2 apps), `flutter test` (`5/5` Client, `5/5` Admin), 2 APK release générés.
  - **Production VPS 100% intacte**.

---

## 2026-12-28 — Analytics, Graphiques, Revenus & Stats par Site/Ville : `taxi-admin-v1.1.0` & `taxi-mobile-v1.2.0`
- **Tags Git** : `taxi-admin-v1.1.0` et `taxi-mobile-v1.2.0`
- **Artefacts Android** :
  - Admin Pro : `admin_mobile_app/releases/taxi-admin-v1.1.0.apk` (`50.20 MB`, SHA-256 : `567B83670A660EF247532671955427FA567C7283A7E7E9B523280E80A339C9DC`)
  - Client City Taxis : `mobile_app/releases/taxi-mobile-v1.2.0.apk` (`53.25 MB`, SHA-256 : `1749640F2D823DAA545386C1DBAF4AE0D97FC3FB5FE347AA60BC929D2C337026`)
- **Fiches détaillées** :
  - [admin_mobile_app/docs/releases/taxi-admin-v1.1.0.md](admin_mobile_app/docs/releases/taxi-admin-v1.1.0.md) · [admin_mobile_app/CHANGELOG.md](admin_mobile_app/CHANGELOG.md)
  - [mobile_app/docs/releases/taxi-mobile-v1.2.0.md](mobile_app/docs/releases/taxi-mobile-v1.2.0.md) · [mobile_app/CHANGELOG.md](mobile_app/CHANGELOG.md)
- **Résumé des réalisations** :
  - **Taxi Admin (`v1.1.0+2`)** : ajout d'une barre à **4 onglets** (**Demandes**, **Graphiques**, **Revenus**, **Sites & Villes**), recherche enrichie + filtres canal (`Web` / `App Mobile`) & `Contacts`, graphiques d'évolution (demandes & CHF) / donut statuts / canaux / types, moteur d'estimation d'argent gagné en CHF sur courses réalisées (avec édition du prix réel par course), et statistiques séparées par site (`City Taxis` vs `Taxi Drive`), par origine (`Sites Web`, `App Mobile`, `Page Contact`) et par ville (multi-villes City Taxis cliquables).
  - **City Taxis Client (`v1.2.0+3`)** : marquage automatique `Source: Application Mobile` et `Canal` sur les réservations, devis et messages contact (sans aucune modification serveur en prod).
  - **Vérifications** : `flutter analyze` (0 issue sur les 2 apps), `flutter test` (`5/5` Client, `5/5` Admin), 2 APK release générés.
  - **Production VPS 100% intacte**.

---

## 2026-12-27 — Séparation en 2 Apps : `taxi-mobile-v1.1.0` (Client City Taxis) & `taxi-admin-v1.0.0` (Admin Pro)
- **Tags Git** : `taxi-mobile-v1.1.0` et `taxi-admin-v1.0.0`
- **Artefacts Android** :
  - Client City Taxis : `mobile_app/releases/taxi-mobile-v1.1.0.apk` (`53.25 MB`, SHA-256 : `F101214D39096092C46C393420121B84B26A09576B9F60440FB71D34E54285A4`)
  - Admin Pro dédié : `admin_mobile_app/releases/taxi-admin-v1.0.0.apk` (`49.32 MB`, SHA-256 : `6FFD7475A7C4D9692DD0E900328FF85307D521D583C61EB328B1DBCCC1F3D1F2`)
- **Fiches détaillées** :
  - [mobile_app/docs/releases/taxi-mobile-v1.1.0.md](mobile_app/docs/releases/taxi-mobile-v1.1.0.md) · [mobile_app/CHANGELOG.md](mobile_app/CHANGELOG.md)
  - [admin_mobile_app/docs/releases/taxi-admin-v1.0.0.md](admin_mobile_app/docs/releases/taxi-admin-v1.0.0.md) · [admin_mobile_app/CHANGELOG.md](admin_mobile_app/CHANGELOG.md)
- **Résumé des réalisations** :
  - **Client (`mobile_app`, v1.1.0+2)** : recentré à 100% sur **City Taxis** (`taxiscity.ch`) avec répertoire complet des **49 communes & hubs**, **toggle Mode Sombre / Mode Clair** dans l'en-tête, bilingue **FR / EN**, et retrait complet de la partie Admin.
  - **Admin (`admin_mobile_app`, v1.0.0+1)** : nouvelle application mobile Flutter indépendante (`ch.swisstaxi.admin.taxi_admin_mobile`, installable côte à côte avec l'app Client) connectée en direct aux deux `admin.php` en prod (`taxiscity.ch` + `taxidrive.ch`), avec **toggle Mode Sombre / Mode Clair**, **FR / EN**, auto-sync 30s, session persistante optionnelle, 6 KPIs, filtres complets, regroupements, statuts temps réel et export CSV.
  - **Vérifications** : `flutter analyze` (0 issue sur les 2 apps), tests passés (`5/5` Client, `3/3` Admin), 2 APK release générés.
  - **Production VPS 100% intacte** (zéro modification serveur).

---

## 2026-12-27 — Release Mobile `taxi-mobile-v1.0.0` (Android)
- **Tag Git** : `taxi-mobile-v1.0.0`
- **Artefact Android** : `mobile_app/releases/taxi-mobile-v1.0.0.apk` (`53.73 MB`, SHA-256 : `A0735F5DFFDC37400EC19C57EB0ACA3502ADDA5A286423620F8C6992ED3D9F84`)
- **Détails complets** : voir [mobile_app/docs/releases/taxi-mobile-v1.0.0.md](mobile_app/docs/releases/taxi-mobile-v1.0.0.md) et [mobile_app/CHANGELOG.md](mobile_app/CHANGELOG.md)
- **Résumé des réalisations** :
  - Création complète de l'application mobile Flutter (`mobile_app/`) clonant l'empreinte des deux sites web :
    - **City Taxis (`CT`)** : thème sombre Nocturne Luxe (`#060607` / `#E8C88A`, `taxiscity.ch`).
    - **Taxi Drive (`TD`)** : thème clair Suisse Executive (`#F6F4EF` / `#123047` / `#EBA43C`, `taxidrive.ch`).
  - Support bilingue intégral **Français / Anglais (`FR / EN`)**.
  - **Interface Utilisateur** (5 onglets) : Accueil (héro 24/7, flotte, services, paiements, avis, FAQ), Réserver (autocomplétion Photon, WhatsApp + SMTP prod), Forfaits Genève Aéroport (15 zones + calculateur officiel Police Nyon Région), Devis (6 catégories + véhicules jusqu'à 49 places), Contact 24/7.
  - **Interface Admin Pro** connectée en direct aux `admin.php` de production (`taxiscity.ch` et `taxidrive.ch`) sans aucune modification serveur : filtre par marque, 6 KPIs, recherche, filtres période/dates/type/statut, regroupement calendrier, mise à jour de statut temps réel, actions 1 clic (Appel, WhatsApp, E-mail, Copie, CSV).
  - Automatisation du nommage d'artefact `taxi-mobile-v<version>.apk` via Gradle (`build.gradle.kts`) et script `mobile_app/scripts/release.ps1`.
  - **Production VPS 100% intacte** : aucune modification sur GTM, SMTP, `admin.php`, `submit.php` ou `index.html` en prod.
  - Vérifications : `flutter analyze` (0 issue), `flutter test` (6/6 passés), APK release compilé.

---

## 2026-12-27 — Synchronisation Prod VPS → Git & Sécurisation Déploiement (`1de0aef`)
- **Commit Git** : `1de0aef` sur `origin/main`
- **Réalisations** :
  - Vérification Git (`origin/main` était à `c9f7b29` du 11/11/2026) et comparaison SHA-256 fichier par fichier avec les vrais docroots Apache en production sur le VPS (`198.244.189.144` : `/var/www/citytaxis` et `/var/www/taxidrive`).
  - Importation des **19 fichiers réellement en production** (décembre 2026) dans `deploy/citytaxis/` et `deploy/taxidrive/` :
    - City Taxis : `index.html`, `admin.php`, `api/submit.php`, `sitemap.xml`, `taxi-nyon/taxi-aeroport-geneve.html`, `Aeroport de Geneve.jpg`, `api/mail_queue.php`, `api/send_queue.php`, `api/booking-submit.js`, `api/.htaccess`, `api/private/.htaccess`.
    - Taxi Drive : `index.html` (GTM `GTM-M5FPCGLP`), `api/submit.php`, `api/smtp-client.php`, `api/smtp-test.php`, `api/config.example.php`, `api/.htaccess`, `.gitignore`, `google91a01b52126f8693.html`.
  - Exclusion stricte des secrets et données live dans `.gitignore` (`api/private/mail-config.php`, `api/config.php`, `submissions.log`, `statuses.json`, `delivery.log`, `api/private/*.json`, `*.lock`).
  - Sécurisation de `scratch/deploy_vps.py` (`--exclude "api/private/"` et `--exclude "api/config.php"`) pour éviter toute suppression future des identifiants SMTP ou de la file de réservations en prod.
  - **Zéro écriture sur le serveur de production**.
