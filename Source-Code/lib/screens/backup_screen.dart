import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../providers/app_controller.dart';
import '../services/backup_service.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key, required this.controller});

  final PackSmartController controller;

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  final _backupService = const BackupService();
  final _importCtrl = TextEditingController();
  bool _replaceExisting = false;
  String? _statusMessage;
  bool _isError = false;

  @override
  void dispose() {
    _importCtrl.dispose();
    super.dispose();
  }

  String _generateExportJson() => _backupService.encodeBackup(
        trips: widget.controller.trips.allTrips,
        customTemplates: widget.controller.templates.customTemplates,
        settings: widget.controller.settings.settings,
      );

  Future<void> _copyBackup() async {
    final json = _generateExportJson();
    await Clipboard.setData(ClipboardData(text: json));
    if (!mounted) return;
    setState(() {
      _isError = false;
      _statusMessage =
          'Copied backup (${widget.controller.trips.allTrips.length} trips, ${widget.controller.templates.customTemplates.length} custom templates) to clipboard.';
    });
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData('text/plain');
    if (data?.text != null) {
      setState(() => _importCtrl.text = data!.text!);
    }
  }

  Future<void> _importBackup() async {
    try {
      final BackupPayload payload = _backupService.decodeAndValidate(_importCtrl.text);
      if (_replaceExisting) {
        await widget.controller.trips.replaceAllTrips(payload.trips);
        await widget.controller.templates.replaceAllCustom(payload.customTemplates);
        await widget.controller.settings.update(payload.settings);
      } else {
        await widget.controller.trips.mergeTrips(payload.trips);
        await widget.controller.templates.mergeCustom(payload.customTemplates);
      }
      if (!mounted) return;
      setState(() {
        _isError = false;
        _statusMessage =
            'Imported ${payload.trips.length} trips and ${payload.customTemplates.length} custom templates (${_replaceExisting ? 'replaced' : 'merged'}).';
      });
    } on FormatException catch (e) {
      setState(() {
        _isError = true;
        _statusMessage = e.message;
      });
    } catch (e) {
      setState(() {
        _isError = true;
        _statusMessage = 'Invalid backup JSON: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tripsCount = widget.controller.trips.allTrips.length;
    final tplCount = widget.controller.templates.customTemplates.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Offline Backup & Restore')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.download_outlined, color: scheme.primary),
                      const SizedBox(width: 8),
                      Text('Export backup (JSON)', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Currently stored locally: $tripsCount trips and $tplCount custom templates. Save the copied JSON in your Notes or Files app.',
                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: _copyBackup,
                    icon: const Icon(Icons.copy_outlined),
                    label: const Text('Copy JSON backup to clipboard'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(Icons.upload_outlined, color: scheme.primary),
                      const SizedBox(width: 8),
                      Text('Import backup (JSON)', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _importCtrl,
                    maxLines: 6,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                    decoration: const InputDecoration(
                      hintText: 'Paste PackSmart JSON backup here…',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _pasteFromClipboard,
                      icon: const Icon(Icons.content_paste_outlined),
                      label: const Text('Paste from clipboard'),
                    ),
                  ),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    value: _replaceExisting,
                    onChanged: (v) => setState(() => _replaceExisting = v),
                    title: const Text('Replace existing local data'),
                    subtitle: const Text('Off = merge new IDs without deleting current trips'),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: _importBackup,
                    icon: const Icon(Icons.restore_outlined),
                    label: const Text('Validate & import backup'),
                  ),
                ],
              ),
            ),
          ),
          if (_statusMessage != null) ...[
            const SizedBox(height: 14),
            Card(
              color: _isError
                  ? scheme.errorContainer
                  : scheme.primaryContainer.withValues(alpha: 0.65),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(
                      _isError ? Icons.error_outline : Icons.check_circle_outline,
                      color: _isError ? scheme.onErrorContainer : scheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _statusMessage!,
                        style: TextStyle(
                          color: _isError ? scheme.onErrorContainer : scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
