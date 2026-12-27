# City Taxis Mobile — Application Client (Flutter)

Application mobile Flutter (Android & iOS) dédiée à **City Taxis (`taxiscity.ch`)**, couvrant Nyon, l'Aéroport de Genève (GVA), les **48 communes de La Côte** et toute la Suisse.

> L'interface d'administration a été séparée dans sa propre application dédiée : `../admin_mobile_app/`.

## Fonctionnalités
- **Mode Sombre & Mode Clair** : bouton de bascule instantané dans l'en-tête (`Sombre` Nocturne Luxe `#060607`/`#E8C88A` ↔ `Clair` Suisse Executive `#F6F4EF`/`#123047`/`#EBA43C`).
- **Bilingue FR / EN** : changement instantané français / anglais sur toute l'application.
- **49 communes & hubs (Près de chez vous)** : accès rapide et recherche sur les 48 communes de Nyon & La Côte + Genève Aéroport.
- **5 onglets fluides** :
  - **Accueil** : héro City Taxis 24/7, appel/WhatsApp direct, 49 communes, carrousel de flotte (Standard, Mercedes, Van, Minibus, Autocar), services, paiements (TWINT, Apple Pay, Visa/MC, CHF/EUR), avis et FAQ.
  - **Réserver** : autocomplétion d'adresse Photon/Komoot, inversion départ/destination, numéro de vol conditionnel, sélecteur de véhicule illustré, envoi **WhatsApp** ou **E-mail SMTP prod** (`https://taxiscity.ch/api/submit.php`).
  - **Forfaits & Calculateur** : 15 zones forfaits Genève Aéroport (GVA) avec options `+10 CHF Genève Ville` et `−10% Véhicule électrique`, plus calculateur officiel Police Nyon Région.
  - **Devis** : 6 catégories de courses, véhicules jusqu'à 49 places, WhatsApp ou SMTP prod.
  - **Contact** : centrale 24/7 (`+41 78 719 44 44`), WhatsApp, e-mail et message direct.

## Build & Release (artefact `taxi-mobile-v<version>.apk`)
```powershell
.\scripts\release.ps1
```
Sortie : `releases/taxi-mobile-v<version>.apk` (tag Git `taxi-mobile-v<version>`).
Historique complet : [CHANGELOG.md](CHANGELOG.md) et `docs/releases/`.
