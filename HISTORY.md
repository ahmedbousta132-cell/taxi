# Historique du Projet — Taxi (City Taxis & Taxi Drive)

Ce fichier conserve l'historique chronologique complet de toutes les opérations réalisées sur le projet **City Taxis (`taxiscity.ch`)**, **Taxi Drive (`taxidrive.ch`)** et l'application mobile Flutter **Swiss Taxi (`mobile_app`)**.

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
