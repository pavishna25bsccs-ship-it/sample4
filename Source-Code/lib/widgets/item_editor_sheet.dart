import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../core/seed_catalog.dart';
import '../models/models.dart';
import '../utils/formatters.dart';
import '../utils/id_generator.dart';

Future<PackingItem?> showItemEditorSheet(
  BuildContext context, {
  required List<LuggageBag> bags,
  required WeightUnit weightUnit,
  PackingItem? existing,
  String? initialCategoryId,
}) {
  return showModalBottomSheet<PackingItem>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => _ItemEditorSheet(
      bags: bags,
      weightUnit: weightUnit,
      existing: existing,
      initialCategoryId: initialCategoryId,
    ),
  );
}

class _ItemEditorSheet extends StatefulWidget {
  const _ItemEditorSheet({
    required this.bags,
    required this.weightUnit,
    this.existing,
    this.initialCategoryId,
  });

  final List<LuggageBag> bags;
  final WeightUnit weightUnit;
  final PackingItem? existing;
  final String? initialCategoryId;

  @override
  State<_ItemEditorSheet> createState() => _ItemEditorSheetState();
}

class _ItemEditorSheetState extends State<_ItemEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _weightCtrl;
  late final TextEditingController _noteCtrl;

  late String _categoryId;
  late int _quantity;
  late bool _isEssential;
  String? _bagId;

  @override
  void initState() {
    super.initState();
    final item = widget.existing;
    _nameCtrl = TextEditingController(text: item?.name ?? '');
    final initialWeight = item != null && item.unitWeightGrams > 0
        ? AppFormatters.gramsToDisplayUnit(item.unitWeightGrams, widget.weightUnit)
            .toStringAsFixed(widget.weightUnit == WeightUnit.imperial ? 1 : 0)
        : '';
    _weightCtrl = TextEditingController(text: initialWeight);
    _noteCtrl = TextEditingController(text: item?.note ?? '');
    _categoryId = item?.categoryId ?? widget.initialCategoryId ?? 'clothing';
    _quantity = item?.quantity ?? 1;
    _isEssential = item?.isEssential ?? false;
    _bagId = item?.bagId ?? (widget.bags.isNotEmpty ? widget.bags.first.id : null);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _weightCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final parsedWeight = double.tryParse(_weightCtrl.text.trim()) ?? 0;
    final grams = AppFormatters.displayUnitToGrams(parsedWeight, widget.weightUnit);
    final existing = widget.existing;
    final result = PackingItem(
      id: existing?.id ?? IdGenerator.next('item'),
      name: _nameCtrl.text.trim(),
      categoryId: _categoryId,
      quantity: _quantity,
      unitWeightGrams: grams,
      isPacked: existing?.isPacked ?? false,
      isEssential: _isEssential,
      bagId: _bagId,
      note: _noteCtrl.text.trim(),
      source: existing?.source ?? 'custom',
    );
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final isEditing = widget.existing != null;
    final unitSuffix = AppFormatters.itemUnitSuffix(widget.weightUnit);

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isEditing ? 'Edit item' : 'Add packing item',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameCtrl,
                autofocus: !isEditing,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Item name',
                  hintText: 'e.g. Travel adapter',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter an item name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<String>(
                      initialValue: _categoryId,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: SeedCatalog.categories
                          .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _categoryId = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _weightCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Unit wt ($unitSuffix)',
                        hintText: '0',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (widget.bags.isNotEmpty) ...[
                DropdownButtonFormField<String?>(
                  initialValue: widget.bags.any((b) => b.id == _bagId) ? _bagId : null,
                  decoration: const InputDecoration(labelText: 'Assigned bag'),
                  items: [
                    const DropdownMenuItem<String?>(value: null, child: Text('Unassigned')),
                    ...widget.bags.map(
                      (b) => DropdownMenuItem<String?>(value: b.id, child: Text(b.name)),
                    ),
                  ],
                  onChanged: (v) => setState(() => _bagId = v),
                ),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  const Text('Quantity', style: TextStyle(fontWeight: FontWeight.w600)),
                  const Spacer(),
                  IconButton.outlined(
                    onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                    icon: const Icon(Icons.remove),
                    tooltip: 'Decrease quantity',
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text('$_quantity', style: Theme.of(context).textTheme.titleMedium),
                  ),
                  IconButton.outlined(
                    onPressed: () => setState(() => _quantity++),
                    icon: const Icon(Icons.add),
                    tooltip: 'Increase quantity',
                  ),
                ],
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: _isEssential,
                onChanged: (v) => setState(() => _isEssential = v),
                title: const Text('Mark as essential'),
                subtitle: const Text('Highlighted for pre-departure checks'),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _noteCtrl,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  hintText: 'e.g. Keep in easy-access pocket',
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _save,
                child: Text(isEditing ? 'Save changes' : 'Add item'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
