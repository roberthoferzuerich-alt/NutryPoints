import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ReleaseChange {
  final String type;
  final String text;

  const ReleaseChange({required this.type, required this.text});

  factory ReleaseChange.fromJson(Map<String, dynamic> json) {
    return ReleaseChange(
      type: (json['type'] as String? ?? 'improvement').toLowerCase(),
      text: json['text'] as String? ?? '',
    );
  }
}

class ReleaseEntry {
  final String version;
  final String date;
  final String title;
  final String summary;
  final List<ReleaseChange> changes;

  const ReleaseEntry({
    required this.version,
    required this.date,
    required this.title,
    required this.summary,
    required this.changes,
  });

  factory ReleaseEntry.fromJson(Map<String, dynamic> json) {
    final rawChanges = json['changes'] as List<dynamic>? ?? const [];
    return ReleaseEntry(
      version: json['version'] as String? ?? '',
      date: json['date'] as String? ?? '',
      title: json['title'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      changes: rawChanges
          .whereType<Map<String, dynamic>>()
          .map(ReleaseChange.fromJson)
          .toList(),
    );
  }

  /// Formats `YYYY-MM-DD` to `DD.MM.YYYY`.
  String get formattedDate {
    final parts = date.split('-');
    if (parts.length == 3) {
      return '${parts[2]}.${parts[1]}.${parts[0]}';
    }
    return date;
  }

  static List<ReleaseEntry> parseList(String jsonStr) {
    final decoded = jsonDecode(jsonStr);
    if (decoded is! List) {
      throw const FormatException('releases.json muss ein JSON-Array sein.');
    }
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(ReleaseEntry.fromJson)
        .toList();
  }
}

class ReleaseScreen extends StatefulWidget {
  static const String routeName = '/releases';
  final Future<List<ReleaseEntry>> Function()? loader;

  const ReleaseScreen({super.key, this.loader});

  @override
  State<ReleaseScreen> createState() => _ReleaseScreenState();
}

class _ReleaseScreenState extends State<ReleaseScreen> {
  late Future<List<ReleaseEntry>> _releasesFuture;

  @override
  void initState() {
    super.initState();
    _releasesFuture = widget.loader != null ? widget.loader!() : _loadAssets();
  }

  Future<List<ReleaseEntry>> _loadAssets() async {
    final jsonStr = await rootBundle.loadString('assets/md/releases.json');
    return ReleaseEntry.parseList(jsonStr);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Releases & Neuerungen')),
      body: FutureBuilder<List<ReleaseEntry>>(
        future: _releasesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Release-Daten konnten nicht geladen werden: ${snapshot.error}',
                  style: textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final releases = snapshot.data ?? const [];
          if (releases.isEmpty) {
            return Center(
              child: Text(
                'Noch keine Releases vorhanden.',
                style: textTheme.bodyMedium,
              ),
            );
          }

          final latest = releases.first;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Header-Karte (primaryContainer)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.new_releases_outlined,
                          color: colorScheme.onPrimaryContainer,
                          size: 28,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'NutriPoints',
                            style: textTheme.titleLarge?.copyWith(
                              color: colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.primary,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'v${latest.version}',
                            style: textTheme.labelLarge?.copyWith(
                              color: colorScheme.onPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 16,
                      runSpacing: 6,
                      children: [
                        Text(
                          'Stand: ${latest.formattedDate}',
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                        Text(
                          '${releases.length} ${releases.length == 1 ? 'Release' : 'Releases'}',
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Chronologische Release-Karten
              for (int i = 0; i < releases.length; i++) ...[
                _ReleaseCard(entry: releases[i], isLatest: i == 0),
                if (i < releases.length - 1) const SizedBox(height: 14),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ReleaseCard extends StatelessWidget {
  final ReleaseEntry entry;
  final bool isLatest;

  const _ReleaseCard({required this.entry, required this.isLatest});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'v${entry.version}',
                  style: textTheme.titleLarge?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 10),
                if (isLatest)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Aktuell',
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                const Spacer(),
                Text(entry.formattedDate, style: textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              entry.title,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (entry.summary.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(entry.summary, style: textTheme.bodyMedium),
            ],
            if (entry.changes.isNotEmpty) ...[
              const SizedBox(height: 12),
              for (final change in entry.changes) ...[
                _ChangeRow(change: change),
                const SizedBox(height: 8),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _ChangeRow extends StatelessWidget {
  final ReleaseChange change;

  const _ChangeRow({required this.change});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final (String label, Color badgeColor) = switch (change.type) {
      'feature' => ('Neu', Colors.green),
      'fix' => ('Behoben', Colors.orange),
      _ => ('Verbessert', Colors.blue),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 82,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: badgeColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: textTheme.labelSmall?.copyWith(
              color: badgeColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(change.text, style: textTheme.bodyMedium)),
      ],
    );
  }
}
