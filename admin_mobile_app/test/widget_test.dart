import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taxi_admin_mobile/core/admin_theme.dart';
import 'package:taxi_admin_mobile/core/analytics_engine.dart';
import 'package:taxi_admin_mobile/core/i18n.dart';
import 'package:taxi_admin_mobile/main.dart';
import 'package:taxi_admin_mobile/models/submission.dart';
import 'package:taxi_admin_mobile/services/admin_api_service.dart';
import 'package:taxi_admin_mobile/state/admin_controller.dart';

class _FakeAdminApi extends AdminApiService {
  _FakeAdminApi(this._items);
  final List<AdminSubmission> _items;

  @override
  Future<AdminLoginResult> login(String password) async =>
      const AdminLoginResult(success: true);

  @override
  Future<List<AdminSubmission>> fetchAllSubmissions() async => _items;
}

void main() {
  group('Admin HTML RAW_SUBMISSIONS Parser', () {
    test('Parses valid JSON array even with brackets in notes', () {
      const sampleHtml = '''
      <script>
        const RAW_SUBMISSIONS = [{"id":"abc123","timestamp":"2026-12-24 09:30:00","status":"Confirmé","data":{"Type de demande":"Reservation","Nom":"Jean [VIP]; Test","Telephone":"+41 78 719 44 44","Ville":"Nyon","Destination ville":"Genève Aéroport"}}];
      </script>
      ''';
      final parsed = AdminApiService.parseRawSubmissionsFromHtml(
        sampleHtml,
        TaxiSourceBrand.cityTaxis,
      );
      expect(parsed.length, 1);
      expect(parsed.first.id, 'abc123');
      expect(parsed.first.clientName, 'Jean [VIP]; Test');
      expect(parsed.first.status, 'Confirmé');
      expect(parsed.first.brand, TaxiSourceBrand.cityTaxis);
    });

    test('Exports clean CSV with channel column', () {
      final sub = AdminSubmission(
        id: 'id1',
        brand: TaxiSourceBrand.cityTaxis,
        timestamp: '2026-12-24 10:00:00',
        status: 'Nouveau',
        data: {
          'Type de demande': 'Devis',
          'Nom': 'Sophie Martin',
          'Source': 'Application Mobile',
          'Ville': 'Coppet',
          'Destination ville': 'Verbier',
        },
      );
      final csv = AdminSubmission.toCsv([sub]);
      expect(csv, contains('City Taxis'));
      expect(csv, contains('Application Mobile'));
      expect(csv, contains('Verbier'));
    });
  });

  group('FareEstimator & AnalyticsEngine', () {
    final now = DateTime(2026, 12, 27, 16, 0);

    test('Estimates GVA flat rates, round trip, and completed-ride earnings', () {
      final pastConfirmed = AdminSubmission(
        id: 'r1',
        brand: TaxiSourceBrand.cityTaxis,
        timestamp: '2026-12-20 08:00:00',
        status: 'Confirmé',
        data: {
          'Type de demande': 'Reservation',
          'Nom': 'Marc',
          'Ville': 'Nyon',
          'Destination ville': 'Aéroport de Genève (GVA)',
          'Date': '22/12/2026',
          'Heure': '09:00',
          'Vehicule': 'Standard',
          'Trajet': 'Aller simple',
        },
      );
      expect(pastConfirmed.isCompletedRide(now), isTrue);
      expect(FareEstimator.estimate(pastConfirmed).amountChf, 85);

      final futureConfirmedRoundTrip = AdminSubmission(
        id: 'r2',
        brand: TaxiSourceBrand.cityTaxis,
        timestamp: '2026-12-26 10:00:00',
        status: 'Confirmé',
        data: {
          'Type de demande': 'Reservation',
          'Nom': 'Claire',
          'Ville': 'Coppet',
          'Destination ville': 'Genève Aéroport',
          'Date': '30/12/2026',
          'Heure': '14:00',
          'Vehicule': 'Standard',
          'Trajet': 'Aller-retour',
        },
      );
      expect(futureConfirmedRoundTrip.isCompletedRide(now), isFalse);
      expect(futureConfirmedRoundTrip.isUpcomingConfirmed(now), isTrue);
      expect(FareEstimator.estimate(futureConfirmedRoundTrip).amountChf, 150);

      // Manual real override takes precedence
      final overridden = FareEstimator.estimate(
        pastConfirmed,
        manualOverrides: {'r1': 110},
      );
      expect(overridden.amountChf, 110);
      expect(overridden.isManualOverride, isTrue);
    });

    test('Separates metrics by site, channel (Web/Mobile/Contact), and town', () {
      final items = [
        AdminSubmission(
          id: 'c1',
          brand: TaxiSourceBrand.cityTaxis,
          timestamp: '2026-12-21 10:00:00',
          status: 'Terminé',
          data: {
            'Type de demande': 'Reservation',
            'Nom': 'Client App',
            'Source': 'Application Mobile',
            'Ville': 'Rolle',
            'Destination ville': 'Genève Aéroport',
          },
        ),
        AdminSubmission(
          id: 'c2',
          brand: TaxiSourceBrand.cityTaxis,
          timestamp: '2026-12-22 11:00:00',
          status: 'Nouveau',
          data: {
            'Type de demande': 'Contact',
            'Nom': 'Contact Web',
            'Sujet': 'Compte entreprise',
            'Message': 'Bonjour',
          },
        ),
        AdminSubmission(
          id: 'd1',
          brand: TaxiSourceBrand.taxiDrive,
          timestamp: '2026-12-23 12:00:00',
          status: 'Terminé',
          data: {
            'Type de demande': 'Reservation',
            'Nom': 'Client Drive',
            'Ville': 'Nyon',
            'Destination ville': 'Genève Aéroport',
          },
        ),
      ];

      final city = AnalyticsEngine.computeSiteMetrics(
        items,
        TaxiSourceBrand.cityTaxis,
        now: now,
      );
      final drive = AnalyticsEngine.computeSiteMetrics(
        items,
        TaxiSourceBrand.taxiDrive,
        now: now,
      );

      expect(city.total, 2);
      expect(city.fromMobile, 1);
      expect(city.fromWeb, 1);
      expect(city.contacts, 1);
      expect(city.earnedChf, 120);

      expect(drive.total, 1);
      expect(drive.fromWeb, 1);
      expect(drive.fromMobile, 0);
      expect(drive.earnedChf, 85);

      final cityTowns = AnalyticsEngine.buildTownStats(
        items,
        brandFilter: TaxiSourceBrand.cityTaxis,
        now: now,
      );
      expect(cityTowns.any((t) => t.town == 'Rolle'), isTrue);
      expect(cityTowns.firstWhere((t) => t.town == 'Rolle').earnedChf, 120);
    });
  });

  group('Admin App UI — Login & 4-Tab Dashboard', () {
    testWidgets('Login toggles Light/Dark & FR/EN, and 4 tabs render cleanly',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final sampleItems = [
        AdminSubmission(
          id: 's1',
          brand: TaxiSourceBrand.cityTaxis,
          timestamp: '2026-12-24 09:00:00',
          status: 'Terminé',
          data: {
            'Type de demande': 'Reservation',
            'Nom': 'Marc Dupont',
            'Source': 'Application Mobile',
            'Ville': 'Nyon',
            'Destination ville': 'Genève Aéroport',
            'Date': '24/12/2026',
            'Heure': '10:00',
          },
        ),
        AdminSubmission(
          id: 's2',
          brand: TaxiSourceBrand.taxiDrive,
          timestamp: '2026-12-25 11:00:00',
          status: 'Nouveau',
          data: {
            'Type de demande': 'Contact',
            'Nom': 'Laura',
            'Sujet': 'Info',
            'Message': 'Question tarif',
          },
        ),
      ];

      final controller = AdminController(apiService: _FakeAdminApi(sampleItems));
      controller.toggleAutoRefresh(); // disable 30s Timer.periodic in widget test
      addTearDown(controller.dispose);
      await tester.pumpWidget(TaxiAdminApp(controller: controller));
      await tester.pumpAndSettle();

      // Login screen toggle checks
      expect(controller.isDarkMode, isTrue);
      await tester.tap(find.byKey(const Key('admin_theme_toggle')));
      await tester.pumpAndSettle();
      expect(controller.isDarkMode, isFalse);

      // Sign in via fake API
      await controller.login('test', rememberMe: false);
      await tester.pumpAndSettle();

      // 4 Bottom Tabs present
      expect(find.text('Demandes'), findsOneWidget);
      expect(find.text('Graphiques'), findsOneWidget);
      expect(find.text('Revenus'), findsOneWidget);
      expect(find.text('Sites & Villes'), findsOneWidget);

      // Switch across all 4 tabs with zero exceptions
      await tester.tap(find.text('Graphiques'));
      await tester.pumpAndSettle();
      expect(find.text('Évolution des demandes & revenus'), findsOneWidget);

      await tester.tap(find.text('Revenus'));
      await tester.pumpAndSettle();
      expect(find.text('Argent gagné (Courses réalisées)'), findsOneWidget);

      await tester.tap(find.text('Sites & Villes'));
      await tester.pumpAndSettle();
      expect(find.text('Statistiques séparées par site'), findsOneWidget);

      // Switch FR -> EN
      await tester.tap(find.byKey(const Key('admin_lang_toggle')));
      await tester.pumpAndSettle();
      expect(controller.lang, AdminLang.en);
      expect(find.text('Separated Stats by Site'), findsOneWidget);
    });
  });
}
