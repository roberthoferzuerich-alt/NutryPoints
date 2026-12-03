import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/custom_card.dart';
import '../../data/services/backup_service.dart';

class BackupRestoreScreen extends StatefulWidget {
  const BackupRestoreScreen({super.key});

  @override
  State<BackupRestoreScreen> createState() => _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends State<BackupRestoreScreen> {
  final BackupService _backupService = BackupService();
  bool _isBusy = false;
  String? _statusMessage;

  Future<void> _exportToFile() async {
    setState(() {
      _isBusy = true;
      _statusMessage = null;
    });
    try {
      final jsonStr = await _backupService.exportBackupJson();
      final dateStamp = DateFormat('yyyy-MM-dd_HHmm').format(DateTime.now());
      final fileName = 'nutripoints_backup_$dateStamp.json';

      if (kIsWeb) {
        await Clipboard.setData(ClipboardData(text: jsonStr));
        if (!mounted) return;
        setState(() {
          _statusMessage =
              'Backup-JSON wurde in die Zwischenablage kopiert (Web-Modus).';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Backup-JSON in die Zwischenablage kopiert.'),
          ),
        );
        return;
      }

      final outputUri = await FilePicker.saveFile(
        dialogTitle: 'NutriPoints Backup speichern',
        fileName: fileName,
        type: FileType.custom,
        allowedExtensions: ['json'],
        bytes: Uint8List.fromList(utf8.encode(jsonStr)),
      );

      if (outputUri == null) {
        if (!mounted) return;
        setState(() => _statusMessage = 'Export abgebrochen.');
        return;
      }

      final file = File.fromUri(outputUri);
      if (!await file.exists() || await file.length() == 0) {
        await file.writeAsString(jsonStr, flush: true);
      }

      if (!mounted) return;
      setState(() {
        _statusMessage = 'Backup erfolgreich gespeichert unter:\n${file.path}';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Backup erfolgreich gespeichert!')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _statusMessage = 'Fehler beim Export: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Fehler beim Export: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _copyJsonToClipboard() async {
    setState(() => _isBusy = true);
    try {
      final jsonStr = await _backupService.exportBackupJson();
      await Clipboard.setData(ClipboardData(text: jsonStr));
      if (!mounted) return;
      setState(() {
        _statusMessage = 'Backup-JSON in die Zwischenablage kopiert.';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Backup in die Zwischenablage kopiert!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Fehler: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _importFromFile() async {
    setState(() {
      _isBusy = true;
      _statusMessage = null;
    });
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result.isEmpty) {
        if (!mounted) return;
        setState(() => _statusMessage = 'Import abgebrochen.');
        return;
      }

      final picked = result.single;
      final path = picked.path;
      if (path == null) {
        throw const FormatException('Dateipfad konnte nicht gelesen werden.');
      }
      final content = await File(path).readAsString();

      final preview = _backupService.parsePreview(content);
      if (!mounted) return;

      final exportedText = preview.exportedAt != null
          ? DateFormat('dd.MM.yyyy HH:mm').format(preview.exportedAt!.toLocal())
          : 'Unbekannt';

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Backup wiederherstellen?'),
          content: Text(
            'Exportiert am: $exportedText\n'
            'Enthaltene Datensätze: ${preview.keyCount}\n\n'
            'Bestehende Einträge mit gleichem Schlüssel werden überschrieben. '
            'Für vollständige Aktualisierung der Ansicht die App anschließend kurz neu starten.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Abbrechen'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Wiederherstellen'),
            ),
          ],
        ),
      );

      if (confirmed != true) return;

      final importResult = await _backupService.importBackupJson(content);
      if (!mounted) return;
      setState(() {
        _statusMessage =
            '${importResult.importedKeyCount} Datensätze erfolgreich wiederhergestellt.';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${importResult.importedKeyCount} Datensätze wiederhergestellt!',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _statusMessage = 'Import fehlgeschlagen: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Import fehlgeschlagen: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Datensicherung & Export')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CustomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.cloud_download_outlined,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Backup exportieren',
                        style: textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Speichere dein komplettes Tagebuch, Profil, Gewicht, Wasser, Schritte, eigene Lebensmittel und Einstellungen als JSON-Datei.',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isBusy ? null : _exportToFile,
                    icon: _isBusy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_alt_rounded),
                    label: const Text('Als JSON-Datei speichern'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _isBusy ? null : _copyJsonToClipboard,
                    icon: const Icon(Icons.copy_rounded),
                    label: const Text('JSON in Zwischenablage kopieren'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          CustomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.restore_rounded,
                        color: AppColors.warning,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Backup wiederherstellen',
                        style: textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Wähle eine zuvor exportierte NutriPoints-JSON-Datei aus, um deine Daten wiederherzustellen.',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _isBusy ? null : _importFromFile,
                    icon: const Icon(Icons.upload_file_rounded),
                    label: const Text('JSON-Backup importieren'),
                  ),
                ),
              ],
            ),
          ),
          if (_statusMessage != null) ...[
            const SizedBox(height: 16),
            CustomCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, color: colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(_statusMessage!, style: textTheme.bodyMedium),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
