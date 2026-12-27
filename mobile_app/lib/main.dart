import 'package:material_ui/material_ui.dart';

import 'screens/admin_screen.dart';
import 'screens/booking_screen.dart';
import 'screens/contact_screen.dart';
import 'screens/home_screen.dart';
import 'screens/quote_screen.dart';
import 'screens/rates_screen.dart';
import 'state/app_controller.dart';
import 'widgets/brand_header.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AppController();
  await controller.init();
  runApp(SwissTaxiApp(controller: controller));
}

class SwissTaxiApp extends StatelessWidget {
  const SwissTaxiApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final palette = controller.palette;
        return MaterialApp(
          title: 'Swiss Taxi — City Taxis & Taxi Drive',
          debugShowCheckedModeBanner: false,
          theme: palette.toThemeData(),
          home: MainShell(controller: controller),
        );
      },
    );
  }
}

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.controller});

  final AppController controller;

  void _openAdmin(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AdminScreen(controller: controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final p = controller.palette;
        final s = controller.strings;

        return Scaffold(
          backgroundColor: p.scaffoldBg,
          body: Column(
            children: [
              BrandHeader(
                controller: controller,
                onOpenAdmin: () => _openAdmin(context),
              ),
              Expanded(
                child: IndexedStack(
                  index: controller.tabIndex,
                  children: [
                    HomeScreen(controller: controller),
                    BookingScreen(controller: controller),
                    RatesScreen(controller: controller),
                    QuoteScreen(controller: controller),
                    ContactScreen(controller: controller),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: p.surface,
              border: Border(top: BorderSide(color: p.border, width: 0.9)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: p.isDark ? 0.35 : 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: NavigationBar(
              selectedIndex: controller.tabIndex,
              onDestinationSelected: controller.setTab,
              backgroundColor: p.surface,
              indicatorColor: p.accentSoft,
              elevation: 0,
              height: 66,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              destinations: [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined, color: p.textMuted),
                  selectedIcon: Icon(
                    Icons.home_rounded,
                    color: p.isDark ? p.primary : p.secondary,
                  ),
                  label: s.navHome,
                ),
                NavigationDestination(
                  icon: Icon(Icons.local_taxi_outlined, color: p.textMuted),
                  selectedIcon: Icon(
                    Icons.local_taxi_rounded,
                    color: p.isDark ? p.primary : p.secondary,
                  ),
                  label: s.navBook,
                ),
                NavigationDestination(
                  icon: Icon(Icons.flight_takeoff_outlined, color: p.textMuted),
                  selectedIcon: Icon(
                    Icons.flight_takeoff_rounded,
                    color: p.isDark ? p.primary : p.secondary,
                  ),
                  label: s.navRates,
                ),
                NavigationDestination(
                  icon: Icon(Icons.request_quote_outlined, color: p.textMuted),
                  selectedIcon: Icon(
                    Icons.request_quote_rounded,
                    color: p.isDark ? p.primary : p.secondary,
                  ),
                  label: s.navQuote,
                ),
                NavigationDestination(
                  icon: Icon(Icons.support_agent_outlined, color: p.textMuted),
                  selectedIcon: Icon(
                    Icons.support_agent_rounded,
                    color: p.isDark ? p.primary : p.secondary,
                  ),
                  label: s.navContact,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
