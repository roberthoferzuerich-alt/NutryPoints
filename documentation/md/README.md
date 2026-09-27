# Nutri Points - Modern Mobile Health & Nutrition Tracker App (Flutter)

Nutri Points ist eine eigenständige, moderne Gesundheits- und Ernährungstracker-App, entwickelt in Flutter mit Provider State Management und Vorbereitung für eine spätere Laravel REST API Integration.

## Screenshots & Visual Alignment
Das App-Design basiert auf den bereitgestellten Referenz-Screenshots:
- **Hintergrund & Karten**: Soft-Grau Canvas, weiße abgerundete Karten mit feinem Rahmen.
- **Farben**: Tiefes Emerald-Grün (`#006C4C`), dunkle Pill-Buttons (`#1F2421`), Soft-Grau & Wasser-Blau.
- **Halbkreis Kalorien-Gauge**: `CalorieArcGauge` (CustomPainter) mit Anzeige von *"2'029 Übrig"*, Gegessen & Verbrannt.
- **Mahlzeiten**: Kreisförmige Icon-Badges (Kaffeetasse, Nudelschüssel, Salat, Apfel) mit schwarzen `+` Buttons.
- **Wasserzähler**: Interaktiver Wasserglas-Tracker.
- **Körperwerte**: Gewichtstracker mit `-` und `+` Buttons.

## Features
- **Hürdenloses Onboarding**: Ohne Pflichtregistrierung direkt ausprobieren ("Ohne Konto starten"). Optionale Zielauswahl ("Gesünder essen", "Gewicht reduzieren", "Gewicht halten", "Muskeln aufbauen").
- **Schweizer BLV Nährwertdatenbank & Früchte**: Integrierte Schweizer Referenzdatenbank (BLV / ETH Zürich) für Spezialitäten (Emmentaler, Bündnerfleisch, Cervelat, Birchermüesli, Rivella etc.) und vollständige heimische Schweizer Früchte & Beeren (Gala/Boskoop/Braeburn Äpfel, Williams Birnen, Fellenberg Zwetschgen, Walliser Aprikosen AOP, Meerträubli, Tessiner Marroni u.v.m.).
- **Schweizer Nährwert-Auto-Kalkulator (SGE / BLV)**: Wissenschaftliche Berechnung von Nährwertzielen nach Schweizer Standards.
- **Cookmate Import & Smart Matching**: Rezepte importieren und mit der Schweizer BLV-Datenbank abgleichen.
- **Bottom Navigation (5 Tabs)**: Heute, Tagebuch, Fortschritt, Entdecken, Profil.
- **Schnellerfassung (< 30s)**: Lebensmittelsuche, Barcode-Scanner, KI Kamera Scanner, Favoriten, Schnelleingabe, Portionswahl mit Live-Makros.
- **Fortschritt & Charts**: Gewichtsverlauf (`fl_chart`), Kalorienübersicht, Streak- & NutriPoints Gamification.
- **Entdecken**: Rezepte mit Zutaten, Zubereitung & Button zum Tagebuch hinzufügen.
- **Profil**: Anpassbare Ziele (Kalorien, Wasser, Gewicht, Makros), Schweizer Nährwertrechner, Einheiten (kg/lb, ml/fl oz), freiwillige Notiz.

## Ausführen

```bash
# 1. Abhängigkeiten installieren
flutter pub get

# 2. App starten
flutter run

# 3. Tests ausführen
flutter test
```
