# Release `taxi-mobile-v1.0.0`

- **Date** : 2026-12-27
- **Tag Git** : `taxi-mobile-v1.0.0`
- **Version Flutter (`pubspec.yaml`)** : `1.0.0+1`
- **Plateforme livrée** : Android (Release APK) · iOS préconfiguré (`Info.plist`)
- **Artefact Android** : `taxi-mobile-v1.0.0.apk`
  - Emplacement local : `mobile_app/releases/taxi-mobile-v1.0.0.apk` (et `mobile_app/build/app/outputs/flutter-apk/taxi-mobile-v1.0.0.apk`)
  - Taille : `53.73 MB` (`56 343 670` octets)
  - SHA-256 : `A0735F5DFFDC37400EC19C57EB0ACA3502ADDA5A286423620F8C6992ED3D9F84`

---

## 1. Objectif de la version
Créer la première version complète de l'application mobile Flutter clone des deux sites web en production (**City Taxis** `taxiscity.ch` et **Taxi Drive** `taxidrive.ch`), en conservant l'empreinte visuelle de chaque marque, les fonctionnalités client + admin, le bilinguisme FR/EN et **sans aucune modification sur le serveur de production (VPS / GTM / SMTP)**.

---

## 2. Fonctionnalités réalisées

### Empreinte double marque & Bilingue
- Sélecteur permanent **City Taxis (`CT`) | Taxi Drive (`TD`)** dans la barre supérieure (`lib/widgets/brand_header.dart`) :
  - **City Taxis** : dark luxury `#060607`, cartes `#0E1015`, accents Or Champagne `#E8C88A`, cible `https://taxiscity.ch`.
  - **Taxi Drive** : light executive `#F6F4EF`, cartes `#FFFFFF`, Bleu Alpin `#123047` & Ambre `#EBA43C`, cible `https://taxidrive.ch`.
- Bascule instantanée **FR / EN** (`lib/core/i18n.dart`), sauvegardée via `SharedPreferences`.

### Interface Utilisateur
1. **Accueil (`lib/screens/home_screen.dart`)** :
   - Carte héro brandée avec visuels officiels (`citytaxis_hero.jpg` / `taxidrive_hero.jpg`), badge `Nyon • Disponible 24/7`, appel direct `+41 78 719 44 44`, boutons Réserver & WhatsApp.
   - Accès rapides (Forfaits GVA, Devis gratuit, Appeler 24/7, WhatsApp).
   - Carrousel de flotte (Standard, Premium Mercedes, Van Mercedes, Minibus 8–16, Autocar 49 places).
   - Grille de 6 services, moyens de paiement (TWINT, Apple Pay, Visa, Mastercard, CHF/EUR, Facture Pro), avis clients et FAQ.
2. **Réserver (`lib/screens/booking_screen.dart`)** :
   - Autocomplétion d'adresse en direct via Photon/Komoot biaisée sur Nyon/Genève (`lib/widgets/address_autocomplete_field.dart`).
   - Bouton inverser départ/destination, raccourcis Genève Aéroport & Nyon Gare, champ N° de vol conditionnel.
   - Sélecteurs date/heure suisses (`dd/MM/yyyy`, `HH:mm`), véhicule illustré, passagers, Aller simple / Aller-retour.
   - Soumission via **WhatsApp** (`wa.me/41787194444`) ou **E-mail SMTP prod** (`POST /api/submit.php`) avec repli WhatsApp en cas d'erreur réseau/SMTP.
3. **Forfaits & Calculateur (`lib/screens/rates_screen.dart`)** :
   - 15 zones forfaits Genève Aéroport (GVA) avec recherche par commune, options `+10 CHF Genève Ville` et `−10% Véhicule électrique`.
   - Calculateur officiel Police Nyon Région (prise en charge `6.40 CHF`, jour `2.80`/`3.80 CHF/km`, nuit/dimanche/férié `3.20`/`4.00 CHF/km`, bagages `+1 CHF/pc`, électrique `−10%`).
   - Bouton de pré-remplissage direct vers l'onglet Réserver.
4. **Devis (`lib/screens/quote_screen.dart`)** :
   - 6 catégories de course (Aéroport, Local, Longue distance, Chauffeur privé, Station de ski, Groupe/Événement), 6 catégories de véhicule, envoi WhatsApp ou SMTP prod.
5. **Contact (`lib/screens/contact_screen.dart`)** :
   - Appel 24/7, WhatsApp, E-mail `swisstaxibooking@gmail.com`, zone de couverture et formulaire de contact direct.

### Interface Admin Pro (`lib/screens/admin_screen.dart` & `lib/services/admin_api_service.dart`)
- Connexion par session PHP (`PHPSESSID`) aux deux `admin.php` live (`taxiscity.ch/admin.php` et `taxidrive.ch/admin.php`) sans rien changer côté serveur.
- Vue combinée `Tous` ou filtrée `City Taxis` / `Taxi Drive`.
- 6 KPIs (Total, Aujourd'hui, Semaine, Mois, Réservations, Devis).
- Recherche temps réel, filtres période (Tous, Aujourd'hui, Hier, Semaine, Mois, Année, Plage personnalisée), type et statut.
- Regroupement calendrier (Liste, Jour, Semaine, Mois, Année).
- Changement de statut en direct (`POST admin.php?api=update_status`) : `Nouveau`, `Contacté`, `Confirmé`, `Terminé`, `Annulé`.
- Actions rapides par fiche : Appeler, WhatsApp pré-rempli, E-mail, Copier résumé, Export CSV.

---

## 3. Contrôles & Qualité
- **Analyse statique** : `flutter analyze` → `No issues found!`.
- **Tests automatisés** (`test/widget_test.dart`) : `6/6` passés (barème Nyon, forfaits +10/−10%, parseur HTML `RAW_SUBMISSIONS`, export CSV, messages WhatsApp FR/EN, smoke test UI double marque + FR/EN + navigation + Admin).
- **Vérification prod (lecture seule uniquement)** : authentification & lecture validées sur `taxiscity.ch/admin.php` (99 entrées) et `taxidrive.ch/admin.php` (50 entrées). Aucune donnée ni configuration modifiée en prod.

---

## 4. Prochaine étape (iOS)
- Générer l'artefact `taxi-mobile-v1.0.0.ipa` depuis macOS/Xcode ou CI (Codemagic / GitHub Actions macOS) — `ios/Runner/Info.plist` est déjà prêt.
