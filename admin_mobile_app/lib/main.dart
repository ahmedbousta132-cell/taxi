import 'package:material_ui/material_ui.dart';

import 'screens/admin_home_screen.dart';
import 'state/admin_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AdminController();
  await controller.init();
  runApp(TaxiAdminApp(controller: controller));
}

class TaxiAdminApp extends StatelessWidget {
  const TaxiAdminApp({super.key, required this.controller});

  final AdminController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'Taxi Admin — City Taxis & Taxi Drive',
          debugShowCheckedModeBanner: false,
          theme: controller.palette.toThemeData(),
          home: AdminHomeScreen(controller: controller),
        );
      },
    );
  }
}
