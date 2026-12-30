import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../providers/app_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
    required this.onOpenBackup,
    required this.onOpenGuide,
  });

  final PackSmartController controller;
  final VoidCallback onOpenBackup;
  final VoidCallback onOpenGuide;

  Future<void> _confirmClearAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear all local data?'),
        content: const Text(
          'This permanently deletes all trips, checklists, and custom templates stored on this device. Export a backup first if you want to keep them.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete all'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await controller.trips.clearAll();
    await controller.templates.clearAll();
    await controller.settings.reset();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All local PackSmart data cleared')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final settings = controller.settings.settings;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text('Appearance', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: scheme.primary)),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Theme mode', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  SegmentedButton<AppThemeChoice>(
                    segments: AppThemeChoice.values
                        .map((c) => ButtonSegment(value: c, label: Text(c.label)))
                        .toList(),
                    selected: {settings.themeChoice},
                    onSelectionChanged: (selection) =>
                        controller.settings.setThemeChoice(selection.first),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text('Packing defaults', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: scheme.primary)),
          const SizedBox(height: 8),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.scale_outlined),
                  title: const Text('Weight units'),
                  subtitle: Text(settings.weightUnit.label),
                  trailing: SegmentedButton<WeightUnit>(
                    segments: const [
                      ButtonSegment(value: WeightUnit.metric, label: Text('kg')),
                      ButtonSegment(value: WeightUnit.imperial, label: Text('lb')),
                    ],
                    selected: {settings.weightUnit},
                    onSelectionChanged: (selection) =>
                        controller.settings.setWeightUnit(selection.first),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.local_laundry_service_outlined),
                  title: const Text('Clothing laundry cap'),
                  subtitle: Text('Max ${settings.laundryCycleDays} days of daily clothes generated'),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Slider(
                    value: settings.laundryCycleDays.toDouble(),
                    min: AppConstants.minLaundryCycleDays.toDouble(),
                    max: AppConstants.maxLaundryCycleDays.toDouble(),
                    divisions: AppConstants.maxLaundryCycleDays - AppConstants.minLaundryCycleDays,
                    label: '${settings.laundryCycleDays} days',
                    onChanged: (v) => controller.settings.setLaundryCycleDays(v.round()),
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile.adaptive(
                  secondary: const Icon(Icons.vibration_outlined),
                  value: settings.hapticsEnabled,
                  onChanged: controller.settings.setHapticsEnabled,
                  title: const Text('Haptic feedback'),
                  subtitle: const Text('Subtle tap feel when checking items'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('Data & help', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: scheme.primary)),
          const SizedBox(height: 8),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.import_export_outlined),
                  title: const Text('Offline backup & restore'),
                  subtitle: const Text('Export or import JSON via clipboard'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: onOpenBackup,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.menu_book_outlined),
                  title: const Text('Packing guide'),
                  subtitle: const Text('Offline carry-on tips & heuristics'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: onOpenGuide,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.science_outlined),
                  title: const Text('Add sample trip'),
                  subtitle: const Text('Generate a Kyoto demo trip to explore'),
                  onTap: () async {
                    await controller.trips.loadSampleTrip(
                      laundryCycleDays: settings.laundryCycleDays,
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Added sample trip "Kyoto Spring Escape"')),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.delete_forever_outlined, color: scheme.error),
                  title: Text('Clear all local data', style: TextStyle(color: scheme.error)),
                  onTap: () => _confirmClearAll(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Card(
            child: ListTile(
              leading: Icon(Icons.wifi_off_outlined, color: scheme.primary),
              title: const Text('100% offline & private'),
              subtitle: const Text(
                'PackSmart v${AppConstants.appVersion} stores all trips, bags, notes, and templates locally on this device. No account, tracking, or internet required.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
