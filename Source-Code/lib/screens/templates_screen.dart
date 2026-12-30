import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/models.dart';
import '../providers/app_controller.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';

class TemplatesScreen extends StatelessWidget {
  const TemplatesScreen({
    super.key,
    required this.controller,
    required this.onUseTemplate,
  });

  final PackSmartController controller;
  final ValueChanged<PackingTemplate> onUseTemplate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final builtIn = controller.templates.builtInTemplates;
    final custom = controller.templates.customTemplates;
    final unit = controller.settings.weightUnit;

    return Scaffold(
      appBar: AppBar(title: const Text('Templates')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          if (custom.isNotEmpty) ...[
            Text('My templates', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            for (final tpl in custom) ...[
              _TemplateCard(
                template: tpl,
                weightUnit: unit,
                onUse: () => onUseTemplate(tpl),
                onDuplicate: () => controller.templates.duplicateTemplate(tpl),
                onDelete: () => controller.templates.deleteTemplate(tpl.id),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 12),
          ],
          Text('Built-in starter packs', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(
            'Start a new trip from any offline template and customize it freely.',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          for (final tpl in builtIn) ...[
            _TemplateCard(
              template: tpl,
              weightUnit: unit,
              onUse: () => onUseTemplate(tpl),
              onDuplicate: () async {
                await controller.templates.duplicateTemplate(tpl);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Copied "${tpl.name}" to My templates')),
                );
              },
            ),
            const SizedBox(height: 10),
          ],
          if (custom.isEmpty) ...[
            const SizedBox(height: 8),
            const EmptyStateCard(
              icon: Icons.bookmark_add_outlined,
              title: 'Save your own templates',
              subtitle: 'Open any trip menu and tap "Save as template" to reuse your favorite packing setup.',
            ),
          ],
        ],
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    required this.template,
    required this.weightUnit,
    required this.onUse,
    required this.onDuplicate,
    this.onDelete,
  });

  final PackingTemplate template;
  final WeightUnit weightUnit;
  final VoidCallback onUse;
  final VoidCallback onDuplicate;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final totalGrams = template.items.fold<int>(0, (s, i) => s + i.totalWeightGrams);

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
                    color: template.tripType.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(template.tripType.icon, color: template.tripType.color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        template.name,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        template.isBuiltIn ? 'Built-in' : 'Custom template',
                        style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'duplicate') onDuplicate();
                    if (value == 'delete' && onDelete != null) onDelete!();
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'duplicate', child: Text('Copy to My templates')),
                    if (!template.isBuiltIn && onDelete != null)
                      const PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),
            if (template.description.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                template.description,
                style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                StatPill(icon: Icons.checklist_outlined, label: '${template.items.length} items'),
                StatPill(
                  icon: Icons.scale_outlined,
                  label: AppFormatters.formatWeight(totalGrams, weightUnit),
                  color: scheme.secondary,
                ),
                StatPill(
                  icon: template.climate.icon,
                  label: template.climate.label,
                  color: scheme.tertiary,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonalIcon(
                onPressed: onUse,
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('Use template'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
