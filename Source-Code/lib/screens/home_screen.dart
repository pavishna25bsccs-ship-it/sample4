import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/models.dart';
import '../providers/app_controller.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onCreateTrip,
    required this.onOpenTrip,
    required this.onOpenTripsTab,
    required this.onOpenTemplatesTab,
    required this.onOpenGuide,
  });

  final PackSmartController controller;
  final VoidCallback onCreateTrip;
  final ValueChanged<String> onOpenTrip;
  final VoidCallback onOpenTripsTab;
  final VoidCallback onOpenTemplatesTab;
  final VoidCallback onOpenGuide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final nextTrip = controller.trips.nextTrip;
    final activeTrips = controller.trips.activeTrips;
    final unit = controller.settings.weightUnit;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(Icons.luggage, color: scheme.onPrimary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppConstants.appName,
                      style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      AppConstants.appTagline,
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                onPressed: onOpenGuide,
                tooltip: 'Packing guide',
                icon: const Icon(Icons.menu_book_outlined),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (nextTrip == null)
            _WelcomeHeroCard(
              onCreateTrip: onCreateTrip,
              onLoadSample: () => controller.trips.loadSampleTrip(
                laundryCycleDays: controller.settings.settings.laundryCycleDays,
              ),
            )
          else
            _NextTripHeroCard(
              trip: nextTrip,
              weightUnit: unit,
              onResume: () => onOpenTrip(nextTrip.id),
            ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: onCreateTrip,
                  icon: const Icon(Icons.add),
                  label: const Text('New trip'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onOpenTemplatesTab,
                  icon: const Icon(Icons.style_outlined),
                  label: const Text('Templates'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: _QuickStatCard(
                  icon: Icons.flight_takeoff_outlined,
                  label: 'Active trips',
                  value: '${activeTrips.length}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickStatCard(
                  icon: Icons.star_outline,
                  label: 'Essentials left',
                  value: '${activeTrips.fold<int>(0, (s, t) => s + t.remainingEssentials)}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickStatCard(
                  icon: Icons.wifi_off_outlined,
                  label: 'Storage',
                  value: 'Offline',
                ),
              ),
            ],
          ),
          if (activeTrips.isNotEmpty) ...[
            const SizedBox(height: 24),
            Row(
              children: [
                Text(
                  'Your trips',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                TextButton(
                  onPressed: onOpenTripsTab,
                  child: const Text('See all'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final trip in activeTrips.take(3)) ...[
              TripSummaryCard(
                trip: trip,
                weightUnit: unit,
                onTap: () => onOpenTrip(trip.id),
              ),
              const SizedBox(height: 10),
            ],
          ] else ...[
            const SizedBox(height: 22),
            EmptyStateCard(
              icon: Icons.explore_outlined,
              title: 'Ready for your next trip?',
              subtitle:
                  'Everything stays saved privately on this device. Start from a smart checklist or explore built-in templates.',
              actionLabel: 'Browse templates',
              onAction: onOpenTemplatesTab,
            ),
          ],
        ],
      ),
    );
  }
}

class _WelcomeHeroCard extends StatelessWidget {
  const _WelcomeHeroCard({
    required this.onCreateTrip,
    required this.onLoadSample,
  });

  final VoidCallback onCreateTrip;
  final VoidCallback onLoadSample;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.primary, const Color(0xFF115E59)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              '100% OFFLINE · NO ACCOUNT NEEDED',
              style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.4),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Pack smarter for every journey',
            style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w800, height: 1.2),
          ),
          const SizedBox(height: 8),
          const Text(
            'Auto-generate tailored packing lists by trip type, weather, duration, and activities — complete with bag weight limits.',
            style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.4),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: onCreateTrip,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: scheme.primary,
                ),
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Plan first trip'),
              ),
              TextButton(
                onPressed: onLoadSample,
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                child: const Text('Try sample trip'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NextTripHeroCard extends StatelessWidget {
  const _NextTripHeroCard({
    required this.trip,
    required this.weightUnit,
    required this.onResume,
  });

  final Trip trip;
  final WeightUnit weightUnit;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pct = (trip.packingProgress * 100).round();
    final countdown = AppFormatters.countdownLabel(trip.startDate, trip.endDate);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.primary, const Color(0xFF115E59)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  countdown.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  trip.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  '${trip.destination} · ${AppFormatters.formatWeight(trip.totalWeightGrams, weightUnit)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: onResume,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: scheme.primary,
                    minimumSize: const Size(0, 42),
                  ),
                  icon: const Icon(Icons.checklist_outlined),
                  label: const Text('Open checklist'),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          ProgressRing(
            progress: trip.packingProgress,
            size: 84,
            strokeWidth: 8,
            color: Colors.white,
            trackColor: Colors.white24,
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$pct%',
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
                ),
                Text(
                  '${trip.packedItems}/${trip.totalItems}',
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickStatCard extends StatelessWidget {
  const _QuickStatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: scheme.primary),
            const SizedBox(height: 8),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
