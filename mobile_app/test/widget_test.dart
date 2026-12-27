import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:swiss_taxi_mobile/core/i18n.dart';
import 'package:swiss_taxi_mobile/core/taxi_data.dart';
import 'package:swiss_taxi_mobile/main.dart';
import 'package:swiss_taxi_mobile/services/taxi_api_service.dart';
import 'package:swiss_taxi_mobile/state/app_controller.dart';

void main() {
  group('City Taxis Data & Pricing Logic', () {
    test('All 50 City Taxis communes & hubs are present', () {
      expect(TaxiData.allCommunes.length, greaterThanOrEqualTo(49));
      expect(
        TaxiData.allCommunes.any((c) => c.name == 'Genève Aéroport'),
        isTrue,
      );
      expect(TaxiData.allCommunes.any((c) => c.name == 'Nyon'), isTrue);
      expect(TaxiData.allCommunes.any((c) => c.name == 'Coppet'), isTrue);
      expect(TaxiData.allCommunes.any((c) => c.name == 'Rolle'), isTrue);
    });

    test('Official Police Nyon Region meter formula', () {
      final dayInside = TaxiData.estimateLocalMeter(
        km: 10,
        insideCity: true,
        nightOrHoliday: false,
        luggageCount: 2,
        electricDiscount: false,
      );
      expect(dayInside, closeTo(36.40, 0.01));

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

  group('WhatsApp Builder', () {
    test('Builds bilingual City Taxis booking summary', () {
      final textFr = TaxiApiService.buildBookingWhatsappText(
        lang: AppLang.fr,
        fields: {'Nom': 'Alice', 'Ville': 'Nyon', 'Destination ville': 'GVA'},
      );
      expect(textFr, contains('City Taxis'));
      expect(textFr, contains('Alice'));

      final textEn = TaxiApiService.buildBookingWhatsappText(
        lang: AppLang.en,
        fields: {'Nom': 'Alice', 'Ville': 'Nyon', 'Destination ville': 'GVA'},
      );
      expect(textEn, contains('City Taxis'));
      expect(textEn, contains('New Ride Booking'));
    });
  });

  group('City Taxis Client UI — Dark/Light Toggle & Bilingual', () {
    testWidgets('Dark/Light mode toggle, FR/EN toggle & no Admin button in client app',
        (tester) async {
      final controller = AppController();
      await tester.pumpWidget(CityTaxisApp(controller: controller));
      await tester.pumpAndSettle();

      // Default City Taxis Dark Mode & FR
      expect(controller.isDarkMode, isTrue);
      expect(find.text('City Taxis'), findsOneWidget);
      expect(find.text('Taxi Drive'), findsNothing);
      expect(find.byIcon(Icons.admin_panel_settings_rounded), findsNothing);

      // Toggle Dark -> Light Mode
      await tester.tap(find.byKey(const Key('theme_mode_toggle')));
      await tester.pumpAndSettle();
      expect(controller.isDarkMode, isFalse);

      // Toggle Light -> Dark Mode
      await tester.tap(find.byKey(const Key('theme_mode_toggle')));
      await tester.pumpAndSettle();
      expect(controller.isDarkMode, isTrue);

      // Switch FR -> EN
      await tester.tap(find.byKey(const Key('lang_toggle')));
      await tester.pumpAndSettle();
      expect(controller.lang, AppLang.en);
      expect(find.text('EN'), findsOneWidget);

      // Navigate to Rates tab
      await tester.tap(find.text('Rates'));
      await tester.pumpAndSettle();
      expect(find.text('Flat Rates & Calculator'), findsOneWidget);
    });
  });
}
