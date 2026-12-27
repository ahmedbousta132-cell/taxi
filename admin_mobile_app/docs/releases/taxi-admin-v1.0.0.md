# Release `taxi-admin-v1.0.0` — Taxi Admin (Application dédiée)

- **Date** : 2026-12-27
- **Tag Git** : `taxi-admin-v1.0.0`
- **Version Flutter (`pubspec.yaml`)** : `1.0.0+1`
- **Identifiant Android / iOS** : `ch.swisstaxi.admin.taxi_admin_mobile` (installable en parallèle de l'application client `City Taxis`)
- **Artefact Android** : `taxi-admin-v1.0.0.apk`
  - Emplacement local : `admin_mobile_app/releases/taxi-admin-v1.0.0.apk` (et `admin_mobile_app/build/app/outputs/flutter-apk/taxi-admin-v1.0.0.apk`)
  - Taille : `49.32 MB` (`51 714 710` octets)
  - SHA-256 : `6FFD7475A7C4D9692DD0E900328FF85307D521D583C61EB328B1DBCCC1F3D1F2`

---

## 1. Objectif
Séparer totalement l'interface d'administration dans une **application mobile Flutter dédiée** (`admin_mobile_app/`) pour l'équipe dispatch et chauffeurs, tout en conservant la connexion directe aux deux `admin.php` de production (**City Taxis** `taxiscity.ch` et **Taxi Drive** `taxidrive.ch`) sans toucher une seule ligne en prod.

---

## 2. Fonctionnalités réalisées
- **Authentification Pro & Session persistante** :
  - Connexion live aux sessions PHP (`PHPSESSID`) de `taxiscity.ch/admin.php` et `taxidrive.ch/admin.php`.
  - Option « Rester connecté sur cet appareil » (effacée immédiatement à la déconnexion).
- **Mode Sombre & Mode Clair + Bilingue FR / EN** :
  - Toggle instantané Sombre Pro (`#08090C` / `#E8C88A`) ↔ Clair Pro (`#F6F4EF` / `#123047` / `#EBA43C`) idéal pour la lecture en plein jour.
  - Bascule instantanée Français / Anglais.
- **Synchronisation temps réel** :
  - Auto-sync toutes les 30 secondes (bouton ON/OFF dans la barre supérieure), horodatage `Sync HH:mm:ss`, Pull-to-Refresh et pastille jaune du nombre de demandes `Nouveau`.
- **Pilotage & Filtres complets** :
  - Filtre de source : `Tous (CT+TD)`, `City Taxis`, `Taxi Drive`.
  - 6 cartes KPI (Total, Aujourd'hui, Semaine, Mois, Réservations, Devis).
  - Recherche instantanée (nom, tél, e-mail, ville, destination, notes, statut, date).
  - Filtres période (`Tous`, `Aujourd'hui`, `Hier`, `Semaine`, `Mois`, `Année`, `Plage personnalisée`), type (`Réservations`, `Devis`) et statut (`Nouveau`, `Contacté`, `Confirmé`, `Terminé`, `Annulé`).
  - Regroupement calendrier (`Liste`, `Par jour`, `Par semaine`, `Par mois`, `Par année`).
- **Actions en 1 clic** :
  - Mise à jour de statut en direct sur la prod (`POST admin.php?api=update_status`).
  - Appel téléphonique direct, message WhatsApp pré-rempli, e-mail, copie du résumé formaté et export CSV dans le presse-papier.

---

## 3. Contrôles & Qualité
- `flutter analyze` : **`No issues found!`** (0 erreur, 0 avertissement).
- `flutter test` (`test/widget_test.dart`) : **`3/3` tests passés** (parseur `RAW_SUBMISSIONS` avec crochets, export CSV, écran login + toggle Sombre/Clair + FR/EN).
- Gradle export automatique `taxi-admin-v1.0.0.apk` vérifié.
- **Production VPS 100% intacte** (zéro modification serveur).
