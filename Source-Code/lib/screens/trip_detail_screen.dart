import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../core/seed_catalog.dart';
import '../models/models.dart';
import '../providers/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/id_generator.dart';
import '../widgets/common_widgets.dart';
import '../widgets/item_editor_sheet.dart';

class TripDetailScreen extends StatefulWidget {
  const TripDetailScreen({
    super.key,
    required this.controller,
    required this.tripId,
    required this.onEditTrip,
  });

  final PackSmartController controller;
  final String tripId;
  final ValueChanged<Trip> onEditTrip;

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _quickAddCtrl = TextEditingController();
  final TextEditingController _taskCtrl = TextEditingController();
  late final TextEditingController _notesCtrl;

  String _searchQuery = '';
  ChecklistFilter _filter = ChecklistFilter.all;
  ChecklistSort _sort = ChecklistSort.category;
  String? _selectedCategoryId;
  String? _selectedBagId;
  final Set<String> _collapsedGroups = {};
  bool _notesInitialized = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _quickAddCtrl.dispose();
    _taskCtrl.dispose();
    if (_notesInitialized) _notesCtrl.dispose();
    super.dispose();
  }

  void _ensureNotesController(Trip trip) {
    if (!_notesInitialized) {
      _notesCtrl = TextEditingController(text: trip.notes);
      _notesInitialized = true;
    }
  }

  void _maybeHaptic() {
    if (widget.controller.settings.settings.hapticsEnabled) {
      HapticFeedback.selectionClick();
    }
  }

  List<PackingItem> _applyFiltersAndSort(Trip trip) {
    var list = List<PackingItem>.from(trip.items);

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list
          .where(
            (i) =>
                i.name.toLowerCase().contains(q) ||
                i.note.toLowerCase().contains(q),
          )
          .toList();
    }

    switch (_filter) {
      case ChecklistFilter.all:
        break;
      case ChecklistFilter.unpacked:
        list = list.where((i) => !i.isPacked).toList();
      case ChecklistFilter.packed:
        list = list.where((i) => i.isPacked).toList();
      case ChecklistFilter.essentials:
        list = list.where((i) => i.isEssential).toList();
    }

    if (_selectedCategoryId != null) {
      list = list.where((i) => i.categoryId == _selectedCategoryId).toList();
    }
    if (_selectedBagId != null) {
      list = list.where((i) => i.bagId == _selectedBagId).toList();
    }

    switch (_sort) {
      case ChecklistSort.category:
        list.sort((a, b) {
          final orderA = SeedCatalog.categoryById(a.categoryId).sortOrder;
          final orderB = SeedCatalog.categoryById(b.categoryId).sortOrder;
          final cmp = orderA.compareTo(orderB);
          return cmp != 0 ? cmp : a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });
      case ChecklistSort.unpackedFirst:
        list.sort((a, b) {
          if (a.isPacked != b.isPacked) return a.isPacked ? 1 : -1;
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });
      case ChecklistSort.alphabetical:
        list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      case ChecklistSort.heaviestFirst:
        list.sort((a, b) => b.totalWeightGrams.compareTo(a.totalWeightGrams));
      case ChecklistSort.bag:
        list.sort((a, b) => (a.bagId ?? '~').compareTo(b.bagId ?? '~'));
    }

    return list;
  }

  Future<void> _quickAddItem(Trip trip) async {
    final name = _quickAddCtrl.text.trim();
    if (name.isEmpty) return;
    await widget.controller.trips.addItem(
      trip.id,
      PackingItem(
        id: IdGenerator.next('item'),
        name: name,
        categoryId: _selectedCategoryId ?? 'gear',
        bagId: _selectedBagId ?? (trip.bags.isNotEmpty ? trip.bags.first.id : null),
        source: 'custom',
      ),
    );
    _quickAddCtrl.clear();
  }

  Future<void> _openItemEditor(Trip trip, {PackingItem? existing, String? categoryId}) async {
    final result = await showItemEditorSheet(
      context,
      bags: trip.bags,
      weightUnit: widget.controller.settings.weightUnit,
      existing: existing,
      initialCategoryId: categoryId ?? _selectedCategoryId,
    );
    if (result == null) return;
    if (existing != null) {
      await widget.controller.trips.updateItem(trip.id, result);
    } else {
      await widget.controller.trips.addItem(trip.id, result);
    }
  }

  Future<void> _deleteItemWithUndo(Trip trip, PackingItem item) async {
    final removed = await widget.controller.trips.deleteItem(trip.id, item.id);
    if (removed == null || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed "${removed.name}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => widget.controller.trips.addItem(trip.id, removed),
          ),
        ),
      );
  }

  Future<void> _copyPlainText(Trip trip) async {
    final text = widget.controller.trips.backupService.formatTripAsPlainText(
      trip,
      widget.controller.settings.weightUnit,
    );
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Checklist copied to clipboard as plain text')),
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
      SnackBar(content: Text('Saved "${trip.name}" as a reusable template')),
    );
  }

  Future<void> _showBagDialog(Trip trip, {LuggageBag? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final unit = widget.controller.settings.weightUnit;
    final initialLimit = existing != null
        ? AppFormatters.gramsToBagLimitDisplay(existing.weightLimitGrams, unit).toStringAsFixed(1)
        : AppFormatters.gramsToBagLimitDisplay(BagType.carryOn.defaultLimitGrams, unit).toStringAsFixed(1);
    final limitCtrl = TextEditingController(text: initialLimit);
    var type = existing?.type ?? BagType.carryOn;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Add bag' : 'Edit bag'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Bag name', hintText: 'e.g. Carry-On Spinner'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<BagType>(
                initialValue: type,
                decoration: const InputDecoration(labelText: 'Bag type'),
                items: BagType.values
                    .map((t) => DropdownMenuItem(value: t, child: Text(t.label)))
                    .toList(),
                onChanged: (v) {
                  if (v == null) return;
                  setDialogState(() {
                    type = v;
                    if (existing == null) {
                      limitCtrl.text = AppFormatters.gramsToBagLimitDisplay(v.defaultLimitGrams, unit)
                          .toStringAsFixed(1);
                    }
                  });
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: limitCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Weight limit (${AppFormatters.bagLimitUnitSuffix(unit)})',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Save')),
          ],
        ),
      ),
    );

    if (saved == true && nameCtrl.text.trim().isNotEmpty) {
      final parsed = double.tryParse(limitCtrl.text.trim()) ?? 0;
      final limitGrams = AppFormatters.bagLimitDisplayToGrams(parsed, unit);
      final bag = LuggageBag(
        id: existing?.id ?? IdGenerator.next('bag'),
        name: nameCtrl.text.trim(),
        type: type,
        weightLimitGrams: limitGrams,
      );
      if (existing == null) {
        await widget.controller.trips.addBag(trip.id, bag);
      } else {
        await widget.controller.trips.updateBag(trip.id, bag);
      }
    }
    nameCtrl.dispose();
    limitCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.controller.trips, widget.controller.settings]),
      builder: (context, _) {
        final trip = widget.controller.trips.byId(widget.tripId);
        if (trip == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Trip')),
            body: const Center(child: Text('This trip is no longer available.')),
          );
        }
        _ensureNotesController(trip);

        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(trip.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(
                    '${trip.destination} · ${AppFormatters.dateRange(trip.startDate, trip.endDate)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: 'Copy checklist',
                  onPressed: () => _copyPlainText(trip),
                  icon: const Icon(Icons.copy_all_outlined),
                ),
                PopupMenuButton<String>(
                  tooltip: 'More actions',
                  onSelected: (value) async {
                    switch (value) {
                      case 'edit':
                        widget.onEditTrip(trip);
                      case 'pack_all':
                        await widget.controller.trips.setAllPacked(trip.id, true);
                      case 'uncheck_all':
                        await widget.controller.trips.setAllPacked(trip.id, false);
                      case 'save_template':
                        await _saveAsTemplate(trip);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit trip details')),
                    PopupMenuItem(value: 'pack_all', child: Text('Mark all packed')),
                    PopupMenuItem(value: 'uncheck_all', child: Text('Uncheck all items')),
                    PopupMenuItem(value: 'save_template', child: Text('Save as template')),
                  ],
                ),
              ],
              bottom: TabBar(
                tabs: [
                  Tab(text: 'Checklist (${trip.packedItems}/${trip.totalItems})'),
                  Tab(text: 'Bags (${trip.bags.length})'),
                  Tab(text: 'Departure (${trip.doneDepartureTasks}/${trip.departureTasks.length})'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _buildChecklistTab(context, trip),
                _buildBagsTab(context, trip),
                _buildDepartureTab(context, trip),
              ],
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => _openItemEditor(trip),
              icon: const Icon(Icons.add),
              label: const Text('Add item'),
            ),
          ),
        );
      },
    );
  }

  Widget _buildChecklistTab(BuildContext context, Trip trip) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final unit = widget.controller.settings.weightUnit;
    final filtered = _applyFiltersAndSort(trip);
    final totalLimit = trip.bags.fold<int>(0, (s, b) => s + b.weightLimitGrams);
    final overTotal = totalLimit > 0 && trip.totalWeightGrams > totalLimit;
    final pct = (trip.packingProgress * 100).round();

    final grouped = <String, List<PackingItem>>{};
    final groupOrder = <String>[];
    if (_sort == ChecklistSort.category) {
      for (final item in filtered) {
        if (!grouped.containsKey(item.categoryId)) {
          grouped[item.categoryId] = [];
          groupOrder.add(item.categoryId);
        }
        grouped[item.categoryId]!.add(item);
      }
    } else if (_sort == ChecklistSort.bag) {
      for (final item in filtered) {
        final key = item.bagId ?? '__unassigned__';
        if (!grouped.containsKey(key)) {
          grouped[key] = [];
          groupOrder.add(key);
        }
        grouped[key]!.add(item);
      }
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${trip.packedItems} of ${trip.totalItems} packed ($pct%)',
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Text(
                        totalLimit > 0
                            ? '${AppFormatters.formatWeight(trip.totalWeightGrams, unit)} / ${AppFormatters.formatWeight(totalLimit, unit)}'
                            : AppFormatters.formatWeight(trip.totalWeightGrams, unit),
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: overTotal ? AppTheme.dangerRed : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: trip.packingProgress,
                      minHeight: 7,
                      backgroundColor: scheme.surfaceContainerHighest,
                    ),
                  ),
                  if (trip.remainingEssentials > 0) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 15, color: AppTheme.accentAmber),
                        const SizedBox(width: 5),
                        Text(
                          '${AppFormatters.plural(trip.remainingEssentials, 'essential item')} remaining',
                          style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _searchQuery = v.trim()),
                  decoration: InputDecoration(
                    isDense: true,
                    prefixIcon: const Icon(Icons.search, size: 20),
                    hintText: 'Search items',
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<ChecklistSort>(
                tooltip: 'Sort items',
                initialValue: _sort,
                onSelected: (v) => setState(() => _sort = v),
                icon: const Icon(Icons.sort),
                itemBuilder: (_) => ChecklistSort.values
                    .map((s) => PopupMenuItem(value: s, child: Text(s.label)))
                    .toList(),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              ...ChecklistFilter.values.map(
                (f) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(f.label),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                ),
              ),
              if (_selectedCategoryId != null || _selectedBagId != null)
                ActionChip(
                  avatar: const Icon(Icons.clear, size: 16),
                  label: const Text('Clear group filter'),
                  onPressed: () => setState(() {
                    _selectedCategoryId = null;
                    _selectedBagId = null;
                  }),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _quickAddCtrl,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _quickAddItem(trip),
                  decoration: const InputDecoration(
                    isDense: true,
                    hintText: 'Quick add item…',
                    prefixIcon: Icon(Icons.playlist_add, size: 20),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: 'Quick add',
                onPressed: () => _quickAddItem(trip),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(20),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: EmptyStateCard(
                      icon: Icons.search_off_outlined,
                      title: 'No matching items',
                      subtitle: 'Try adjusting your search or filter chips.',
                      actionLabel: 'Reset filters',
                      onAction: () => setState(() {
                        _searchCtrl.clear();
                        _searchQuery = '';
                        _filter = ChecklistFilter.all;
                        _selectedCategoryId = null;
                        _selectedBagId = null;
                      }),
                    ),
                  ),
                )
              : (_sort == ChecklistSort.category || _sort == ChecklistSort.bag)
                  ? ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                      itemCount: groupOrder.length,
                      itemBuilder: (context, index) {
                        final key = groupOrder[index];
                        final items = grouped[key]!;
                        final isCategory = _sort == ChecklistSort.category;
                        final cat = isCategory ? SeedCatalog.categoryById(key) : null;
                        final bag = !isCategory
                            ? trip.bags.where((b) => b.id == key).firstOrNull
                            : null;
                        final title = isCategory ? cat!.name : (bag?.name ?? 'Unassigned');
                        final icon = isCategory ? cat!.icon : (bag?.type.icon ?? Icons.help_outline);
                        final tint = isCategory ? cat!.color : scheme.primary;
                        final done = items.where((i) => i.isPacked).length;
                        final collapsed = _collapsedGroups.contains(key);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Card(
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              children: [
                                InkWell(
                                  onTap: () => setState(() {
                                    if (collapsed) {
                                      _collapsedGroups.remove(key);
                                    } else {
                                      _collapsedGroups.add(key);
                                    }
                                  }),
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 34,
                                          height: 34,
                                          decoration: BoxDecoration(
                                            color: tint.withValues(alpha: 0.14),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Icon(icon, size: 19, color: tint),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            title,
                                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                          ),
                                        ),
                                        Text(
                                          '$done/${items.length}',
                                          style: theme.textTheme.labelMedium?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        if (isCategory)
                                          IconButton(
                                            tooltip: done == items.length ? 'Uncheck category' : 'Pack category',
                                            icon: Icon(
                                              done == items.length ? Icons.remove_done : Icons.done_all,
                                              size: 19,
                                            ),
                                            onPressed: () => widget.controller.trips.setCategoryPacked(
                                              trip.id,
                                              key,
                                              done != items.length,
                                            ),
                                          ),
                                        Icon(collapsed ? Icons.expand_more : Icons.expand_less),
                                      ],
                                    ),
                                  ),
                                ),
                                if (!collapsed) ...[
                                  const Divider(height: 1),
                                  for (final item in items) _buildItemTile(context, trip, item, unit),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Card(
                          clipBehavior: Clip.antiAlias,
                          child: _buildItemTile(context, trip, filtered[index], unit),
                        ),
                      ),
                    ),
        ),
      ],
    );
  }

  Widget _buildItemTile(BuildContext context, Trip trip, PackingItem item, WeightUnit unit) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bag = trip.bags.where((b) => b.id == item.bagId).firstOrNull;
    final metaParts = <String>[
      if (item.quantity > 1) 'Qty ${item.quantity}',
      if (item.totalWeightGrams > 0) AppFormatters.formatWeight(item.totalWeightGrams, unit),
      if (bag != null) bag.name,
      if (item.note.isNotEmpty) item.note,
    ];

    return ListTile(
      contentPadding: const EdgeInsets.only(left: 6, right: 4),
      leading: Checkbox(
        value: item.isPacked,
        onChanged: (_) {
          _maybeHaptic();
          widget.controller.trips.toggleItemPacked(trip.id, item.id);
        },
      ),
      title: Row(
        children: [
          if (item.isEssential) ...[
            const Icon(Icons.star, size: 15, color: AppTheme.accentAmber),
            const SizedBox(width: 4),
          ],
          Expanded(
            child: Text(
              item.name,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                decoration: item.isPacked ? TextDecoration.lineThrough : null,
                color: item.isPacked ? scheme.onSurfaceVariant : null,
              ),
            ),
          ),
        ],
      ),
      subtitle: metaParts.isNotEmpty
          ? Text(
              metaParts.join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            )
          : null,
      onTap: () {
        _maybeHaptic();
        widget.controller.trips.toggleItemPacked(trip.id, item.id);
      },
      trailing: PopupMenuButton<String>(
        tooltip: 'Item options',
        onSelected: (action) {
          switch (action) {
            case 'edit':
              _openItemEditor(trip, existing: item);
            case 'inc':
              widget.controller.trips.adjustItemQuantity(trip.id, item.id, 1);
            case 'dec':
              widget.controller.trips.adjustItemQuantity(trip.id, item.id, -1);
            case 'delete':
              _deleteItemWithUndo(trip, item);
          }
        },
        itemBuilder: (_) => [
          const PopupMenuItem(value: 'edit', child: Text('Edit')),
          const PopupMenuItem(value: 'inc', child: Text('Quantity +1')),
          if (item.quantity > 1) const PopupMenuItem(value: 'dec', child: Text('Quantity -1')),
          const PopupMenuItem(value: 'delete', child: Text('Delete')),
        ],
      ),
    );
  }

  Widget _buildBagsTab(BuildContext context, Trip trip) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final unit = widget.controller.settings.weightUnit;
    final unassigned = trip.items.where((i) => i.bagId == null || !trip.bags.any((b) => b.id == i.bagId)).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        OutlinedButton.icon(
          onPressed: () => _showBagDialog(trip),
          icon: const Icon(Icons.add),
          label: const Text('Add luggage bag'),
        ),
        const SizedBox(height: 12),
        if (trip.bags.isEmpty)
          const EmptyStateCard(
            icon: Icons.luggage_outlined,
            title: 'No bags configured',
            subtitle: 'Add a carry-on, checked bag, or daypack to track weight limits.',
          )
        else
          for (final bag in trip.bags) ...[
            Builder(
              builder: (context) {
                final bagWeight = trip.weightForBag(bag.id);
                final count = trip.items.where((i) => i.bagId == bag.id).length;
                final ratio = bag.weightLimitGrams > 0 ? (bagWeight / bag.weightLimitGrams) : 0.0;
                final over = bag.weightLimitGrams > 0 && bagWeight > bag.weightLimitGrams;
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: (over ? AppTheme.dangerRed : scheme.primary).withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(bag.type.icon, color: over ? AppTheme.dangerRed : scheme.primary),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(bag.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                                  Text(
                                    '${bag.type.label} · ${AppFormatters.plural(count, 'item')}',
                                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (v) {
                                if (v == 'edit') {
                                  _showBagDialog(trip, existing: bag);
                                } else if (v == 'delete') {
                                  widget.controller.trips.deleteBag(trip.id, bag.id);
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(value: 'edit', child: Text('Edit')),
                                PopupMenuItem(value: 'delete', child: Text('Delete')),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Text(
                              AppFormatters.formatWeight(bagWeight, unit),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: over ? AppTheme.dangerRed : null,
                              ),
                            ),
                            if (bag.weightLimitGrams > 0)
                              Text(
                                ' / ${AppFormatters.formatWeight(bag.weightLimitGrams, unit)} limit',
                                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            const Spacer(),
                            if (over)
                              const StatPill(
                                icon: Icons.warning_amber_rounded,
                                label: 'Over limit',
                                color: AppTheme.dangerRed,
                              ),
                          ],
                        ),
                        if (bag.weightLimitGrams > 0) ...[
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: ratio.clamp(0.0, 1.0),
                              minHeight: 7,
                              color: over ? AppTheme.dangerRed : scheme.primary,
                              backgroundColor: scheme.surfaceContainerHighest,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
          ],
        if (unassigned.isNotEmpty)
          Card(
            child: ListTile(
              leading: const Icon(Icons.inventory_2_outlined),
              title: Text(AppFormatters.plural(unassigned.length, 'unassigned item')),
              subtitle: Text(
                'Total weight: ${AppFormatters.formatWeight(unassigned.fold<int>(0, (s, i) => s + i.totalWeightGrams), unit)}',
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDepartureTab(BuildContext context, Trip trip) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _taskCtrl,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) {
                      widget.controller.trips.addDepartureTask(trip.id, _taskCtrl.text);
                      _taskCtrl.clear();
                    },
                    decoration: const InputDecoration(
                      isDense: true,
                      hintText: 'Add pre-departure task…',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: () {
                    widget.controller.trips.addDepartureTask(trip.id, _taskCtrl.text);
                    _taskCtrl.clear();
                  },
                  icon: const Icon(Icons.add),
                  tooltip: 'Add task',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < trip.departureTasks.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                ListTile(
                  leading: Checkbox(
                    value: trip.departureTasks[i].isDone,
                    onChanged: (_) {
                      _maybeHaptic();
                      widget.controller.trips.toggleDepartureTask(trip.id, trip.departureTasks[i].id);
                    },
                  ),
                  title: Text(
                    trip.departureTasks[i].title,
                    style: TextStyle(
                      decoration: trip.departureTasks[i].isDone ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, size: 20),
                    tooltip: 'Delete task',
                    onPressed: () =>
                        widget.controller.trips.deleteDepartureTask(trip.id, trip.departureTasks[i].id),
                  ),
                  onTap: () {
                    _maybeHaptic();
                    widget.controller.trips.toggleDepartureTask(trip.id, trip.departureTasks[i].id);
                  },
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text('Offline trip notes', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _notesCtrl,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'Booking references, hotel address, emergency contacts, gate notes…',
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.tonalIcon(
                    onPressed: () async {
                      await widget.controller.trips.updateNotes(trip.id, _notesCtrl.text);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Trip notes saved offline')),
                      );
                    },
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Save notes'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
