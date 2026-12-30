import 'package:material_ui/material_ui.dart';

import 'core/app_constants.dart';
import 'models/models.dart';
import 'providers/app_controller.dart';
import 'screens/backup_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/templates_screen.dart';
import 'screens/trip_detail_screen.dart';
import 'screens/trip_wizard_screen.dart';
import 'screens/trips_screen.dart';
import 'theme/app_theme.dart';

class PackSmartApp extends StatefulWidget {
  const PackSmartApp({super.key, required this.controller});

  final PackSmartController controller;

  @override
  State<PackSmartApp> createState() => _PackSmartAppState();
}

class _PackSmartAppState extends State<PackSmartApp> {
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();
  int _selectedIndex = 0;

  void _openTripDetail(String tripId) {
    _navKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => TripDetailScreen(
          controller: widget.controller,
          tripId: tripId,
          onEditTrip: (trip) => _openTripWizard(existingTrip: trip),
        ),
      ),
    );
  }

  Future<void> _openTripWizard({Trip? existingTrip, PackingTemplate? initialTemplate}) async {
    final tripId = await _navKey.currentState?.push<String>(
      MaterialPageRoute<String>(
        builder: (_) => TripWizardScreen(
          controller: widget.controller,
          existingTrip: existingTrip,
          initialTemplate: initialTemplate,
        ),
      ),
    );
    if (tripId != null && existingTrip == null) {
      _openTripDetail(tripId);
    }
  }

  void _openBackup() {
    _navKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => BackupScreen(controller: widget.controller),
      ),
    );
  }

  void _openGuide() {
    _navKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => const GuideScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final merged = Listenable.merge([
      widget.controller.settings,
      widget.controller.trips,
      widget.controller.templates,
    ]);

    return ListenableBuilder(
      listenable: merged,
      builder: (context, _) {
        final destinations = <Widget>[
          HomeScreen(
            controller: widget.controller,
            onCreateTrip: () => _openTripWizard(),
            onOpenTrip: _openTripDetail,
            onOpenTripsTab: () => setState(() => _selectedIndex = 1),
            onOpenTemplatesTab: () => setState(() => _selectedIndex = 2),
            onOpenGuide: _openGuide,
          ),
          TripsScreen(
            controller: widget.controller,
            onCreateTrip: () => _openTripWizard(),
            onEditTrip: (trip) => _openTripWizard(existingTrip: trip),
            onOpenTrip: _openTripDetail,
          ),
          TemplatesScreen(
            controller: widget.controller,
            onUseTemplate: (tpl) => _openTripWizard(initialTemplate: tpl),
          ),
          SettingsScreen(
            controller: widget.controller,
            onOpenBackup: _openBackup,
            onOpenGuide: _openGuide,
          ),
        ];

        return MaterialApp(
          navigatorKey: _navKey,
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: widget.controller.settings.themeMode,
          home: Scaffold(
            body: IndexedStack(index: _selectedIndex, children: destinations),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) => setState(() => _selectedIndex = index),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.luggage_outlined),
                  selectedIcon: Icon(Icons.luggage),
                  label: 'Trips',
                ),
                NavigationDestination(
                  icon: Icon(Icons.style_outlined),
                  selectedIcon: Icon(Icons.style),
                  label: 'Templates',
                ),
                NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings),
                  label: 'Settings',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
