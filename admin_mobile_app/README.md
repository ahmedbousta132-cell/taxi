# Taxi Admin Mobile — Application Admin Dédiée (Flutter)

Application mobile Flutter dédiée à l'équipe dispatch / administration pour piloter en temps réel les réservations, devis, contacts, graphiques et revenus estimés de **City Taxis (`taxiscity.ch`)** et **Taxi Drive (`taxidrive.ch`)**, totalement séparée de l'application client (`mobile_app`).

## 4 Onglets principaux
1. **Demandes** : recherche globale instantanée, filtres par site (`Tous`, `City Taxis`, `Taxi Drive`), par canal (`🌐 Site Web`, `📱 App Mobile`), par type (`Réservations`, `Devis`, `Contacts`), par période / plage personnalisée, par statut, regroupement calendrier (Liste/Jour/Semaine/Mois/Année), badge prix CHF estimé/réel cliquable, mise à jour de statut en direct (`?api=update_status`), appel/WhatsApp/e-mail/copie en 1 clic et export CSV.
2. **Graphiques** : évolution des demandes & revenus (7j, 30j, 6m, 12m, tout), donut des statuts, répartition par canal (Site Web City Taxis, Site Web Taxi Drive, App Mobile) et répartition par type (Réservations, Devis, Contacts).
3. **Revenus** : estimation automatique en CHF de **l'argent gagné sur les courses déjà réalisées** (`Terminé` ou `Confirmé` dont la date est passée), **Confirmé à venir** et **Potentiel en attente**, graphique mensuel des revenus gagnés, comparatif par site, et saisie/correction du prix réel encaissé par course.
4. **Sites & Villes** : statistiques séparées **City Taxis (`taxiscity.ch`)** vs **Taxi Drive (`taxidrive.ch`)**, origine des contacts (Sites Web, App Mobile, Page Contact) et classement **multi-villes** (recherche par ville + tap sur une ville pour ouvrir directement ses demandes).

## Build & Release
```powershell
.\scripts\release.ps1
```
Sortie : `releases/taxi-admin-v<version>.apk` (tag Git `taxi-admin-v<version>`).
Historique : [CHANGELOG.md](CHANGELOG.md) et `docs/releases/`.
