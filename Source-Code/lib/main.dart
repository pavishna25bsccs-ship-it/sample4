import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'providers/app_controller.dart';
import 'services/repositories.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = await SharedPreferencesStorageService.create();
  final controller = PackSmartController(
    trips: TripsProvider(TripRepository(storage)),
    templates: TemplatesProvider(TemplateRepository(storage)),
    settings: SettingsProvider(SettingsRepository(storage)),
  );
  await controller.initialize();

  runApp(PackSmartApp(controller: controller));
}
