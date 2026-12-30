import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/models.dart';
import '../providers/app_controller.dart';
import '../services/packing_rule_engine.dart';
import '../utils/formatters.dart';

class TripWizardScreen extends StatefulWidget {
  const TripWizardScreen({
    super.key,
    required this.controller,
    this.existingTrip,
    this.initialTemplate,
  });

  final PackSmartController controller;
  final Trip? existingTrip;
  final PackingTemplate? initialTemplate;

  @override
  State<TripWizardScreen> createState() => _TripWizardScreenState();
}

class _TripWizardScreenState extends State<TripWizardScreen> {
  final _basicsKey = GlobalKey<FormState>();
  final _engine = const PackingRuleEngine();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _destCtrl;
  late final TextEditingController _notesCtrl;

  late DateTime _startDate;
  late DateTime _endDate;
  late TripType _tripType;
  late ClimateType _climate;
  late TransportMode _transport;
  late int _travelers;
  late Set<ActivityType> _activities;
  bool _mergeNewSuggestions = true;
  int _step = 0;

  bool get _isEditing => widget.existingTrip != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingTrip;
    final template = widget.initialTemplate;
    final now = DateTime.now();

    _nameCtrl = TextEditingController(text: existing?.name ?? template?.name ?? '');
    _destCtrl = TextEditingController(text: existing?.destination ?? '');
    _notesCtrl = TextEditingController(text: existing?.notes ?? '');

    _startDate = existing?.startDate ?? now.add(const Duration(days: 7));
    _endDate = existing?.endDate ?? now.add(const Duration(days: 11));
    _tripType = existing?.tripType ?? template?.tripType ?? TripType.leisure;
    _climate = existing?.climate ?? template?.climate ?? ClimateType.mild;
    _transport = existing?.transport ?? TransportMode.flight;
    _travelers = existing?.travelers ?? widget.controller.settings.settings.defaultTravelers;
    _activities = {...(existing?.activities ?? const [])};
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _destCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  int get _durationDays => AppFormatters.tripDays(_startDate, _endDate);

  List<PackingItem> _previewGeneratedItems() {
    if (widget.initialTemplate != null && !_isEditing) {
      return widget.initialTemplate!.items;
    }
    final previewBags = _engine.createDefaultBags(durationDays: _durationDays, transport: _transport);
    return _engine.generateItems(
      durationDays: _durationDays,
      tripType: _tripType,
      climate: _climate,
      transport: _transport,
      travelers: _travelers,
      activities: _activities.toList(),
      bags: previewBags,
      laundryCycleDays: widget.controller.settings.settings.laundryCycleDays,
    );
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  void _nextStep() {
    if (_step == 0 && !(_basicsKey.currentState?.validate() ?? false)) return;
    if (_step < 3) {
      setState(() => _step++);
    } else {
      _submit();
    }
  }

  Future<void> _submit() async {
    final laundryDays = widget.controller.settings.settings.laundryCycleDays;
    if (_isEditing) {
      await widget.controller.trips.updateTripDetailsAndMerge(
        existing: widget.existingTrip!,
        name: _nameCtrl.text,
        destination: _destCtrl.text,
        startDate: _startDate,
        endDate: _endDate,
        tripType: _tripType,
        climate: _climate,
        transport: _transport,
        travelers: _travelers,
        activities: _activities.toList(),
        mergeNewSuggestions: _mergeNewSuggestions,
        laundryCycleDays: laundryDays,
        notes: _notesCtrl.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(widget.existingTrip!.id);
      return;
    }

    final created = await widget.controller.trips.createTrip(
      name: _nameCtrl.text,
      destination: _destCtrl.text,
      startDate: _startDate,
      endDate: _endDate,
      tripType: _tripType,
      climate: _climate,
      transport: _transport,
      travelers: _travelers,
      activities: _activities.toList(),
      laundryCycleDays: laundryDays,
      notes: _notesCtrl.text,
      customInitialItems: widget.initialTemplate?.items,
    );
    if (!mounted) return;
    Navigator.of(context).pop(created.id);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final stepTitles = ['Trip basics', 'Style & climate', 'Travel & activities', 'Review'];

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit trip' : 'Plan a new trip'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: List.generate(
                    4,
                    (i) => Expanded(
                      child: Container(
                        height: 5,
                        margin: EdgeInsets.only(right: i < 3 ? 6 : 0),
                        decoration: BoxDecoration(
                          color: i <= _step ? scheme.primary : scheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Step ${_step + 1} of 4 · ${stepTitles[_step]}',
                  style: theme.textTheme.labelLarge?.copyWith(color: scheme.primary, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
              child: switch (_step) {
                0 => _buildBasicsStep(context),
                1 => _buildStyleClimateStep(context),
                2 => _buildTravelActivitiesStep(context),
                _ => _buildReviewStep(context),
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
              child: Row(
                children: [
                  if (_step > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => _step--),
                        child: const Text('Back'),
                      ),
                    ),
                  if (_step > 0) const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: _nextStep,
                      icon: Icon(_step == 3 ? Icons.check : Icons.arrow_forward),
                      label: Text(_step == 3 ? (_isEditing ? 'Save trip' : 'Generate list') : 'Continue'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBasicsStep(BuildContext context) {
    return Form(
      key: _basicsKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.initialTemplate != null && !_isEditing) ...[
            Card(
              color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.45),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(Icons.style_outlined),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Starting from template "${widget.initialTemplate!.name}" (${widget.initialTemplate!.items.length} items)',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          TextFormField(
            controller: _nameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Trip name',
              hintText: 'e.g. Goa Beach Week',
              prefixIcon: Icon(Icons.label_outline),
            ),
            validator: (v) => v == null || v.trim().isEmpty ? 'Enter a trip name' : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _destCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Destination',
              hintText: 'e.g. Goa, India',
              prefixIcon: Icon(Icons.place_outlined),
            ),
            validator: (v) => v == null || v.trim().isEmpty ? 'Enter a destination' : null,
          ),
          const SizedBox(height: 14),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: const Icon(Icons.date_range_outlined),
              title: Text(AppFormatters.dateRange(_startDate, _endDate)),
              subtitle: Text(AppFormatters.plural(_durationDays, 'day')),
              trailing: const Icon(Icons.edit_calendar_outlined),
              onTap: _pickDateRange,
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _notesCtrl,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Trip notes (optional)',
              hintText: 'Hotel info, confirmation codes, reminders (stored offline)',
              prefixIcon: Icon(Icons.notes_outlined),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStyleClimateStep(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Trip type', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: TripType.values
              .map(
                (type) => ChoiceChip(
                  avatar: Icon(type.icon, size: 18),
                  label: Text(type.label),
                  selected: _tripType == type,
                  onSelected: (_) => setState(() => _tripType = type),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 24),
        Text('Expected climate', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        RadioGroup<ClimateType>(
          groupValue: _climate,
          onChanged: (v) {
            if (v != null) setState(() => _climate = v);
          },
          child: Column(
            children: ClimateType.values
                .map(
                  (climate) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: RadioListTile<ClimateType>(
                        value: climate,
                        secondary: Icon(climate.icon),
                        title: Text(climate.label, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(climate.hint),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildTravelActivitiesStep(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Transport mode', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: TransportMode.values
              .map(
                (mode) => ChoiceChip(
                  avatar: Icon(mode.icon, size: 18),
                  label: Text(mode.label),
                  selected: _transport == mode,
                  onSelected: (_) => setState(() => _transport = mode),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 22),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const Icon(Icons.groups_outlined),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Travelers', style: TextStyle(fontWeight: FontWeight.w700)),
                      Text('Scales clothing & personal items automatically', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
                IconButton.outlined(
                  onPressed: _travelers > 1 ? () => setState(() => _travelers--) : null,
                  icon: const Icon(Icons.remove),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text('$_travelers', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                ),
                IconButton.outlined(
                  onPressed: _travelers < AppConstants.maxTravelers ? () => setState(() => _travelers++) : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        Text('Planned activities', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ActivityType.values
              .map(
                (activity) => FilterChip(
                  avatar: Icon(activity.icon, size: 18),
                  label: Text(activity.label),
                  selected: _activities.contains(activity),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _activities.add(activity);
                      } else {
                        _activities.remove(activity);
                      }
                    });
                  },
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _buildReviewStep(BuildContext context) {
    final theme = Theme.of(context);
    final previewItems = _previewGeneratedItems();
    final totalGrams = previewItems.fold<int>(0, (s, i) => s + i.totalWeightGrams);
    final unit = widget.controller.settings.weightUnit;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_nameCtrl.text.trim(), style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('${_destCtrl.text.trim()} · ${AppFormatters.dateRange(_startDate, _endDate)}'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(label: Text(_tripType.label)),
                    Chip(label: Text(_climate.label)),
                    Chip(label: Text(_transport.label)),
                    Chip(label: Text(AppFormatters.plural(_durationDays, 'day'))),
                    Chip(label: Text(AppFormatters.plural(_travelers, 'traveler'))),
                  ],
                ),
                if (_activities.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Activities: ${_activities.map((a) => a.label).join(', ')}',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Icon(Icons.auto_awesome, color: theme.colorScheme.primary, size: 28),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isEditing ? 'Smart list update' : '${previewItems.length} items ready',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        _isEditing
                            ? 'Existing packed states and custom items are always preserved.'
                            : 'Estimated total weight: ${AppFormatters.formatWeight(totalGrams, unit)}',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_isEditing) ...[
          const SizedBox(height: 12),
          Card(
            child: SwitchListTile.adaptive(
              value: _mergeNewSuggestions,
              onChanged: (v) => setState(() => _mergeNewSuggestions = v),
              title: const Text('Add newly matching suggestions'),
              subtitle: const Text('Never deletes your custom items or check-offs'),
            ),
          ),
        ],
      ],
    );
  }
}
