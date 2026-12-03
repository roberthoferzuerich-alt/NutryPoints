import 'dart:convert';
import 'dart:io';

void main(List<String> args) {
  int errors = 0;

  void ok(String msg) => stdout.writeln('[OK] $msg');
  void fail(String msg) {
    stderr.writeln('[FEHLER] $msg');
    errors++;
  }

  // Optional --tag argument
  String? cliTag;
  for (int i = 0; i < args.length; i++) {
    if (args[i] == '--tag' && i + 1 < args.length) {
      cliTag = args[i + 1];
    }
  }
  final envRef = Platform.environment['GITHUB_REF_NAME'];
  final effectiveTag = cliTag ?? (envRef != null && envRef.startsWith('v') ? envRef : null);

  // 1. pubspec.yaml prüfen
  final pubspecFile = File('pubspec.yaml');
  String? pubspecVersion;
  if (!pubspecFile.existsSync()) {
    fail('pubspec.yaml nicht gefunden.');
  } else {
    final content = pubspecFile.readAsStringSync();
    final match = RegExp(r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+(?:\+[0-9]+)?)\s*$', multiLine: true)
        .firstMatch(content);
    if (match == null) {
      fail('Keine gültige Semver-Version in pubspec.yaml gefunden.');
    } else {
      final rawVersion = match.group(1)!;
      pubspecVersion = rawVersion.split('+').first;
      ok('pubspec.yaml Version: $rawVersion (Semver: $pubspecVersion)');
    }
  }

  // 2. Tag-Übereinstimmung prüfen
  if (effectiveTag != null && pubspecVersion != null) {
    final normalizedTag =
        effectiveTag.startsWith('v') ? effectiveTag.substring(1) : effectiveTag;
    if (normalizedTag != pubspecVersion) {
      fail('Tag ($effectiveTag) stimmt nicht mit pubspec.yaml ($pubspecVersion) überein.');
    } else {
      ok('Tag ($effectiveTag) stimmt mit pubspec.yaml überein.');
    }
  }

  // 3. assets/md/releases.json prüfen
  final releasesFile = File('assets/md/releases.json');
  if (!releasesFile.existsSync()) {
    fail('assets/md/releases.json nicht gefunden.');
  } else {
    try {
      final decoded = jsonDecode(releasesFile.readAsStringSync());
      if (decoded is! List || decoded.isEmpty) {
        fail('assets/md/releases.json muss ein nicht-leeres JSON-Array sein.');
      } else {
        final seenVersions = <String>{};
        const allowedTypes = {'feature', 'improvement', 'fix'};
        for (int i = 0; i < decoded.length; i++) {
          final item = decoded[i];
          if (item is! Map<String, dynamic>) {
            fail('Eintrag #$i in releases.json ist kein Objekt.');
            continue;
          }
          final v = item['version'] as String?;
          final date = item['date'] as String?;
          final title = item['title'] as String?;
          final summary = item['summary'] as String?;
          final changes = item['changes'];

          if (v == null || v.isEmpty) {
            fail('Eintrag #$i hat keine gültige version.');
          } else if (!seenVersions.add(v)) {
            fail('Doppelte Version in releases.json: $v');
          }
          if (date == null || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(date)) {
            fail('Eintrag #$i hat kein gültiges Datum (YYYY-MM-DD): $date');
          }
          if (title == null || title.isEmpty) {
            fail('Eintrag #$i hat keinen Titel.');
          }
          if (summary == null || summary.isEmpty) {
            fail('Eintrag #$i hat keine Zusammenfassung.');
          }
          if (changes is! List || changes.isEmpty) {
            fail('Eintrag #$i hat keine changes-Liste.');
          } else {
            for (final c in changes) {
              if (c is! Map<String, dynamic> ||
                  !allowedTypes.contains(c['type']) ||
                  (c['text'] as String? ?? '').isEmpty) {
                fail('Ungültiger change-Eintrag in Version $v: $c');
              }
            }
          }
        }

        final firstVersion = (decoded.first as Map<String, dynamic>)['version'] as String?;
        if (pubspecVersion != null && firstVersion != pubspecVersion) {
          fail(
            'Neuester Eintrag in releases.json ($firstVersion) stimmt nicht mit pubspec.yaml ($pubspecVersion) überein.',
          );
        } else {
          ok('assets/md/releases.json ist valide (${decoded.length} Einträge, aktuell: v$firstVersion).');
        }
      }
    } catch (e) {
      fail('Fehler beim Parsen von assets/md/releases.json: $e');
    }
  }

  // 4. RELEASE_NOTES.md prüfen
  final notesFile = File('RELEASE_NOTES.md');
  if (!notesFile.existsSync()) {
    fail('RELEASE_NOTES.md nicht gefunden.');
  } else {
    final notesContent = notesFile.readAsStringSync().trim();
    if (notesContent.isEmpty) {
      fail('RELEASE_NOTES.md ist leer.');
    } else if (pubspecVersion != null && !notesContent.contains(pubspecVersion)) {
      fail('RELEASE_NOTES.md erwähnt die aktuelle Version ($pubspecVersion) nicht.');
    } else {
      ok('RELEASE_NOTES.md existiert und erwähnt v$pubspecVersion.');
    }
  }

  if (errors > 0) {
    stderr.writeln('\nRelease-Prüfung mit $errors Fehler(n) fehlgeschlagen.');
    exit(1);
  }
  stdout.writeln('\nRelease-Prüfung erfolgreich bestanden.');
}
