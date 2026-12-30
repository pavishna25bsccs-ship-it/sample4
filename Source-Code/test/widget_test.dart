import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:packsmart/app.dart';
import 'package:packsmart/providers/app_controller.dart';
import 'package:packsmart/services/repositories.dart';
import 'package:packsmart/services/storage_service.dart';

Future<PackSmartController> _createTestController() async {
  final storage = InMemoryStorageService();
  final controller = PackSmartController(
    trips: TripsProvider(TripRepository(storage)),
    templates: TemplatesProvider(TemplateRepository(storage)),
    settings: SettingsProvider(SettingsRepository(storage)),
  );
  await controller.initialize();
  return controller;
}

void main() {
  testWidgets('PackSmart shell renders tabs, loads sample trip, and navigates', (tester) async {
    final controller = await _createTestController();
    await tester.pumpWidget(PackSmartApp(controller: controller));
    await tester.pumpAndSettle();

    final navBar = find.byType(NavigationBar);
    expect(find.text('PackSmart'), findsOneWidget);
    expect(find.descendant(of: navBar, matching: find.text('Trips')), findsOneWidget);
    expect(find.descendant(of: navBar, matching: find.text('Templates')), findsOneWidget);
    expect(find.descendant(of: navBar, matching: find.text('Settings')), findsOneWidget);

    // Load sample trip from welcome hero
    await tester.tap(find.text('Try sample trip'));
    await tester.pumpAndSettle();
    expect(find.text('Kyoto Spring Escape'), findsWidgets);

    // Navigate to Templates tab
    await tester.tap(find.descendant(of: navBar, matching: find.text('Templates')));
    await tester.pumpAndSettle();
    expect(find.text('Weekend Getaway'), findsOneWidget);

    // Navigate to Settings tab
    await tester.tap(find.descendant(of: navBar, matching: find.text('Settings')));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('100% offline & private'), 300);
    expect(find.text('100% offline & private'), findsOneWidget);
  });

  testWidgets('Checklist toggles packed state and updates progress count', (tester) async {
    final controller = await _createTestController();
    await controller.trips.loadSampleTrip();

    await tester.pumpWidget(PackSmartApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open checklist'));
    await tester.pumpAndSettle();

    final trip = controller.trips.allTrips.first;
    expect(find.textContaining('0 of ${trip.totalItems} packed'), findsOneWidget);

    // Tap first item checkbox
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    expect(find.textContaining('1 of ${trip.totalItems} packed'), findsOneWidget);
  });
}
