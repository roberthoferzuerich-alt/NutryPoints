import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yazio/features/releases/screens/release_screen.dart';

void main() {
  group('Release-Daten & ReleaseScreen', () {
    test('assets/md/releases.json parst sauber und stimmt mit pubspec.yaml überein', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      final match = RegExp(
        r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+)',
        multiLine: true,
      ).firstMatch(pubspec);
      expect(match, isNotNull);
      final pubspecVersion = match!.group(1)!;

      final jsonStr = File('assets/md/releases.json').readAsStringSync();
      final releases = ReleaseEntry.parseList(jsonStr);

      expect(releases, isNotEmpty);
      expect(releases.first.version, pubspecVersion);
      expect(releases.first.changes, isNotEmpty);
    });

    testWidgets('ReleaseScreen rendert Titel, Aktuell-Badge und Versionsnummer', (
      tester,
    ) async {
      final jsonStr = File('assets/md/releases.json').readAsStringSync();
      final releases = ReleaseEntry.parseList(jsonStr);

      await tester.pumpWidget(
        MaterialApp(
          home: ReleaseScreen(loader: () async => releases),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Releases & Neuerungen'), findsOneWidget);
      expect(find.text('Aktuell'), findsOneWidget);
      expect(find.text('v${releases.first.version}'), findsAtLeastNWidgets(1));
    });
  });
}
