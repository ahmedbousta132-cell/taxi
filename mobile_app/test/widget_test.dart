import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swiss_taxi_mobile/core/brand.dart';
import 'package:swiss_taxi_mobile/core/i18n.dart';
import 'package:swiss_taxi_mobile/core/taxi_data.dart';
import 'package:swiss_taxi_mobile/main.dart';
import 'package:swiss_taxi_mobile/models/submission.dart';
import 'package:swiss_taxi_mobile/services/admin_api_service.dart';
import 'package:swiss_taxi_mobile/services/taxi_api_service.dart';
import 'package:swiss_taxi_mobile/state/app_controller.dart';

void main() {
  group('TaxiData & Pricing Logic', () {
    test('Official Police Nyon Region meter formula', () {
      // Base 6.40 + 10km * 2.80 (inside city day) + 2 luggage * 1.00 = 36.40
      final dayInside = TaxiData.estimateLocalMeter(
        km: 10,
        insideCity: true,
        nightOrHoliday: false,
        luggageCount: 2,
        electricDiscount: false,
      );
      expect(dayInside, closeTo(36.40, 0.01));

      // Night outside 10km: 6.40 + 10 * 4.00 = 46.40; electric -10% = 41.76
      final nightOutsideElec = TaxiData.estimateLocalMeter(
        km: 10,
        insideCity: false,
        nightOrHoliday: true,
        luggageCount: 0,
        electricDiscount: true,
      );
      expect(nightOutsideElec, closeTo(41.76, 0.01));
    });

    test('Airport forfait Geneva City +10 and Electric -10%', () {
      final nyon = TaxiData.airportForfaits.firstWhere(
        (f) => f.zoneFr == 'Nyon Ville',
      );
      expect(nyon.computePrice(genevaCity: false, electric: false), 85);
      expect(nyon.computePrice(genevaCity: true, electric: false), 95);
      expect(nyon.computePrice(genevaCity: false, electric: true), 77);
    });
  });

  group('Admin HTML RAW_SUBMISSIONS Parser', () {
    test('Parses valid JSON array even when notes contain brackets', () {
      const sampleHtml = '''
      <script>
        const RAW_SUBMISSIONS = [{"id":"abc123","timestamp":"2026-12-24 09:30:00","status":"Confirmé","data":{"Type de demande":"Reservation","Nom":"Jean [VIP]; Test","Telephone":"+41 78 719 44 44","Ville":"Nyon","Destination ville":"Genève Aéroport"}}];
      </script>
      ''';
      final parsed = AdminApiService.parseRawSubmissionsFromHtml(
        sampleHtml,
        TaxiBrand.cityTaxis,
      );
      expect(parsed.length, 1);
      expect(parsed.first.id, 'abc123');
      expect(parsed.first.clientName, 'Jean [VIP]; Test');
      expect(parsed.first.status, 'Confirmé');
      expect(parsed.first.brand, TaxiBrand.cityTaxis);
      expect(parsed.first.destination, 'Genève Aéroport');
    });

    test('Exports clean CSV', () {
      final sub = AdminSubmission(
        id: 'id1',
        brand: TaxiBrand.taxiDrive,
        timestamp: '2026-12-24 10:00:00',
        status: 'Nouveau',
        data: {
          'Type de demande': 'Devis',
          'Nom': 'Sophie Martin',
          'Telephone': '+41 78 000 00 00',
          'Ville': 'Coppet',
          'Destination ville': 'Verbier',
        },
      );
      final csv = AdminSubmission.toCsv([sub]);
      expect(csv, contains('Taxi Drive'));
      expect(csv, contains('Sophie Martin'));
      expect(csv, contains('Verbier'));
    });
  });

  group('WhatsApp Builder', () {
    test('Builds bilingual booking summary', () {
      final textFr = TaxiApiService.buildBookingWhatsappText(
        brand: TaxiBrand.cityTaxis,
        lang: AppLang.fr,
        fields: {'Nom': 'Alice', 'Ville': 'Nyon', 'Destination ville': 'GVA'},
      );
      expect(textFr, contains('City Taxis'));
      expect(textFr, contains('Alice'));

      final textEn = TaxiApiService.buildBookingWhatsappText(
        brand: TaxiBrand.taxiDrive,
        lang: AppLang.en,
        fields: {'Nom': 'Alice', 'Ville': 'Nyon', 'Destination ville': 'GVA'},
      );
      expect(textEn, contains('Taxi Drive'));
      expect(textEn, contains('New Ride Booking'));
    });
  });

  group('UI Smoke & Interactive Flows', () {
    testWidgets('Brand switch, FR/EN toggle, navigation & admin login render cleanly',
        (tester) async {
      final controller = AppController();
      await tester.pumpWidget(SwissTaxiApp(controller: controller));
      await tester.pumpAndSettle();

      // Default City Taxis FR
      expect(controller.brand, TaxiBrand.cityTaxis);
      expect(find.text('City Taxis'), findsOneWidget);
      expect(find.text('Taxi Drive'), findsOneWidget);

      // Switch to Taxi Drive
      await tester.tap(find.text('Taxi Drive'));
      await tester.pumpAndSettle();
      expect(controller.brand, TaxiBrand.taxiDrive);

      // Switch FR -> EN
      await tester.tap(find.text('FR'));
      await tester.pumpAndSettle();
      expect(controller.lang, AppLang.en);
      expect(find.text('EN'), findsOneWidget);

      // Switch to Rates tab and tap a forfait -> jumps to Book tab
      await tester.tap(find.text('Rates'));
      await tester.pumpAndSettle();
      expect(find.text('Flat Rates & Calculator'), findsOneWidget);

      // Open Admin screen via shield icon
      await tester.tap(find.byIcon(Icons.admin_panel_settings_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Booking Management'), findsOneWidget);
      expect(find.text('Sign in to dashboard'), findsOneWidget);
    });
  });
}
