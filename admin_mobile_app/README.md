# Taxi Admin Mobile — Application Admin Dédiée (Flutter)

Application mobile Flutter dédiée à l'équipe dispatch / administration pour gérer en temps réel les réservations et devis de **City Taxis (`taxiscity.ch`)** et **Taxi Drive (`taxidrive.ch`)**, totalement séparée de l'application client (`mobile_app`).

## Caractéristiques
- **Identifiant séparé** (`ch.swisstaxi.admin.taxi_admin_mobile`) : installable côte à côte avec l'application client `City Taxis` sur le même téléphone Android ou iOS.
- **Connexion directe aux `admin.php` en production** : zéro modification sur le serveur VPS (GTM, SMTP et `admin.php` intacts).
- **Mode Sombre & Mode Clair** + **Bilingue FR / EN**.
- **Auto-sync 30s** + Pull-to-Refresh + badge compteur de nouvelles demandes (`Nouveau`).
- **Session persistante optionnelle** (« Rester connecté sur cet appareil »).
- **Tableau de bord complet** : filtre par marque (`Tous`, `City Taxis`, `Taxi Drive`), 6 KPIs, recherche instantanée, filtres période/plage de dates/type/statut, regroupement calendrier (Liste/Jour/Semaine/Mois/Année), changement de statut en direct, appel/WhatsApp/e-mail/copie en 1 clic et export CSV.

## Build & Release
```powershell
.\scripts\release.ps1
```
Sortie : `releases/taxi-admin-v<version>.apk` (tag Git `taxi-admin-v<version>`).
