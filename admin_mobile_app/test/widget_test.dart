import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:taxi_admin_mobile/core/admin_theme.dart';
import 'package:taxi_admin_mobile/core/i18n.dart';
import 'package:taxi_admin_mobile/main.dart';
import 'package:taxi_admin_mobile/models/submission.dart';
import 'package:taxi_admin_mobile/services/admin_api_service.dart';
import 'package:taxi_admin_mobile/state/admin_controller.dart';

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

    test('Exports clean CSV', () {
      final sub = AdminSubmission(
        id: 'id1',
        brand: TaxiSourceBrand.taxiDrive,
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

  group('Admin App UI — Dark/Light Toggle & FR/EN', () {
    testWidgets('Login screen renders and toggles Light/Dark & FR/EN cleanly',
        (tester) async {
      final controller = AdminController();
      await tester.pumpWidget(TaxiAdminApp(controller: controller));
      await tester.pumpAndSettle();

      expect(controller.isDarkMode, isTrue);
      expect(controller.lang, AdminLang.fr);
      expect(find.text('Gestion des Réservations'), findsOneWidget);

      await tester.tap(find.byKey(const Key('admin_theme_toggle')));
      await tester.pumpAndSettle();
      expect(controller.isDarkMode, isFalse);

      await tester.tap(find.byKey(const Key('admin_lang_toggle')));
      await tester.pumpAndSettle();
      expect(controller.lang, AdminLang.en);
      expect(find.text('Booking Management'), findsOneWidget);
    });
  });
}
