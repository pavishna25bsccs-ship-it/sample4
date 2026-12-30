import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../providers/app_controller.dart';
import '../widgets/common_widgets.dart';

class TripsScreen extends StatefulWidget {
  const TripsScreen({
    super.key,
    required this.controller,
    required this.onCreateTrip,
    required this.onEditTrip,
    required this.onOpenTrip,
  });

  final PackSmartController controller;
  final VoidCallback onCreateTrip;
  final ValueChanged<Trip> onEditTrip;
  final ValueChanged<String> onOpenTrip;

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Trip> _filter(List<Trip> trips) {
    if (_query.isEmpty) return trips;
    final q = _query.toLowerCase();
    return trips
        .where(
          (t) =>
              t.name.toLowerCase().contains(q) ||
              t.destination.toLowerCase().contains(q) ||
              t.tripType.label.toLowerCase().contains(q),
        )
        .toList();
  }

  Future<void> _handleDelete(Trip trip) async {
    final removed = await widget.controller.trips.deleteTrip(trip.id);
    if (removed == null || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${removed.name}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => widget.controller.trips.restoreTrip(removed),
          ),
        ),
      );
  }

  Future<void> _saveAsTemplate(Trip trip) async {
    await widget.controller.templates.addTemplate(
      name: trip.name,
      description: 'Saved from ${trip.destination} (${trip.durationDays} days).',
      tripType: trip.tripType,
      climate: trip.climate,
      items: trip.items,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved "${trip.name}" to custom templates')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final upcoming = _filter(widget.controller.trips.upcomingTrips);
    final past = _filter(widget.controller.trips.pastTrips);
    final archived = _filter(widget.controller.trips.archivedTrips);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Trips'),
          actions: [
            IconButton(
              onPressed: widget.onCreateTrip,
              icon: const Icon(Icons.add_circle_outline),
              tooltip: 'Create trip',
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: 'Upcoming (${upcoming.length})'),
              Tab(text: 'Past (${past.length})'),
              Tab(text: 'Archived (${archived.length})'),
            ],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _query = v.trim()),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: 'Search trips or destinations',
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildTripList(upcoming, 'No upcoming trips', 'Create a trip to generate your smart packing checklist.'),
                  _buildTripList(past, 'No past trips', 'Completed trips automatically appear here for easy reuse.'),
                  _buildTripList(archived, 'Archive is empty', 'Archive finished trips to keep your dashboard tidy.'),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: widget.onCreateTrip,
          icon: const Icon(Icons.add),
          label: const Text('New trip'),
        ),
      ),
    );
  }

  Widget _buildTripList(List<Trip> trips, String emptyTitle, String emptySubtitle) {
    if (trips.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Align(
          alignment: Alignment.topCenter,
          child: EmptyStateCard(
            icon: Icons.luggage_outlined,
            title: _query.isNotEmpty ? 'No matching trips' : emptyTitle,
            subtitle: _query.isNotEmpty ? 'Try a different search keyword.' : emptySubtitle,
            actionLabel: _query.isNotEmpty ? null : 'Create trip',
            onAction: _query.isNotEmpty ? null : widget.onCreateTrip,
          ),
        ),
      );
    }

    final unit = widget.controller.settings.weightUnit;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: trips.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final trip = trips[index];
        return TripSummaryCard(
          trip: trip,
          weightUnit: unit,
          onTap: () => widget.onOpenTrip(trip.id),
          trailing: PopupMenuButton<String>(
            tooltip: 'Trip options',
            onSelected: (action) async {
              switch (action) {
                case 'edit':
                  widget.onEditTrip(trip);
                case 'duplicate':
                  await widget.controller.trips.duplicateTrip(trip);
                case 'template':
                  await _saveAsTemplate(trip);
                case 'archive':
                  await widget.controller.trips.setArchived(trip.id, !trip.isArchived);
                case 'delete':
                  await _handleDelete(trip);
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit trip')),
              const PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
              const PopupMenuItem(value: 'template', child: Text('Save as template')),
              PopupMenuItem(
                value: 'archive',
                child: Text(trip.isArchived ? 'Unarchive' : 'Archive'),
              ),
              const PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        );
      },
    );
  }
}
