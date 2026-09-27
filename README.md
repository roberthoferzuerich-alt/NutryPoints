# NutriPoints 🥗 – Modern Mobile Health & Nutrition Tracker (Flutter)

[![Flutter Version](https://img.shields.io/badge/Flutter-3.12%2B-blue.svg)](https://flutter.dev)
[![Dart Version](https://img.shields.io/badge/Dart-3.0%2B-0175C2.svg)](https://dart.dev)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-iOS%20%7C%20Android%20%7C%20Web%20%7C%20Desktop-lightgrey.svg)](https://flutter.dev)

**NutriPoints** ist eine eigenständige, moderne und datenschutzfreundliche Gesundheits- und Ernährungstracker-App. Sie kombiniert ein intuitives, hochmodernes UI/UX-Design mit fundierten wissenschaftlichen Schweizer Nährwertstandards (BLV / ETH Zürich / SGE) und smarten Schnellerfassungsfunktionen (< 30 Sekunden).

---

## 📋 Inhaltsverzeichnis

- [✨ Key Features](#-key-features)
- [🇨🇭 Schweizer Nährwert- & Früchtedatenbank (BLV / SGE)](#-schweizer-nährwert--früchtedatenbank-blv--sge)
- [🏗️ Architektur & Ordnerstruktur](#️-architektur--ordnerstruktur)
- [⚙️ State Management & Datenfluss](#️-state-management--datenfluss)
- [📦 Wichtigste Packages & Abhängigkeiten](#-wichtigste-packages--abhängigkeiten)
- [📱 Hauptmodule & Screens im Detail](#-hauptmodule--screens-im-detail)
- [⚡ Schnelleinstieg & Installation](#-schnelleinstieg--installation)
- [🧪 Testing & Qualitätssicherung](#-testing--qualitätssicherung)
- [🔒 Datenschutz & Sicherheit](#-datenschutz--sicherheit)

---

## ✨ Key Features

- **🚀 Hürdenloses Onboarding**: Direktes Starten ohne Registrierungszwang oder Konto ("Ohne Konto starten").
- **📊 Interaktiver Kalorien-Gauge**: CustomPainter `CalorieArcGauge` mit Live-Anzeige verbleibender Kalorien, gegessener Energie und verbrannter Kalorien durch Aktivitäten.
- **⚡ Schnellerfassung (< 30s)**: Lebensmittelsuche mit Live-Portionsrechner, Barcode-Scanner (`mobile_scanner`), KI-Kamera-Mahlzeitenerfassung und Favoritensystem.
- **🇨🇭 Schweizer BLV-Integration**: Direkte Anbindung und Offline-Cache der offiziellen Schweizer Nährwertdatenbank (BLV/ETH Zürich) inkl. heimischer Früchte und Spezialitäten.
- **🧮 Schweizer Nährwert-Auto-Kalkulator (SGE / BLV)**: WOD/DACH/SGE-basierter Rechner für ideale Makro- und Mikronährstoffverteilungen.
- **🍳 Cookmate Rezept-Import & Smart Matching**: Import von Rezepten (JSON/XML) mit automatischem Abgleich zur Schweizer BLV-Datenbank.
- **💧 Wasser-Tracker**: Interaktiver Wasserglas-Zähler zur Erfassung der täglichen Hydratation.
- **📈 Fortschritt & Visualisierung**: Interaktive Diagramme mit `fl_chart` für Gewichtsverlauf, Kalorienbilanz und Hydratation.
- **🏆 Gamification & Streaks**: NutriPoints Belohnungssystem, Tages-Streaks und meilensteinbasierte Badges.
- **📄 PDF Export & Berichte**: Erstellung von detaillierten Nährwert- und Fortschrittsberichten (`pdf`, `printing`, `syncfusion_flutter_pdf`).

---

## 🇨🇭 Schweizer Nährwert- & Früchtedatenbank (BLV / SGE)

NutriPoints zeichnet sich durch eine tiefgreifende Integration von Schweizer Ernährungsstandards aus:

### 🧀 Schweizer Lebensmittel-Spezialitäten
- **Käse & Milchprodukte**: Emmentaler AOP, Le Gruyère AOP, Appenzeller AOP, Schweizer Magerquark.
- **Fleisch & Tradition**: Schweizer Bündnerfleisch, Cervelat, St. Galler Kalbsbratwurst AOP, Züri Gschnätzlets.
- **Klassiker & Gebäck**: Schweizer Sonntagszopf, Frisch-Birchermüesli, Cailler Schokolade, Ovomaltine.
- **Getränke**: Rivella Rot, Rivella Blau (Zero), Schweizer Eistee, Alpenkräuter-Tees.

### 🍎 Vollständiges Schweizer Obst- & Früchtesortiment
- **Äpfel & Birnen**: Schweizer Gala, Boskoop, Gravensteiner, Braeburn, Williams Birnen, Kaiser Alexander Birnen.
- **Steinobst**: Walliser Aprikosen AOP (Luizet), Fellenberg Zwetschgen, Schweizer Süss- & Sauerkirschen, Pflaumen, Mirabellen, Reineclauden.
- **Beeren**: Schweizer Erdbeeren, Himbeeren, Brombeeren, Waldheidelbeeren, Rote/Schwarze/Weisse Meerträubli (Johannisbeeren), Stachelbeeren, Holunderbeeren, Sanddorn.
- **Spezialitäten**: Tessiner Edelkastanien (Marroni), Chasselas Tafeltrauben, Quitten, Rhabarber, Walliser Feigen.

---

## 🏗️ Architektur & Ordnerstruktur

Das Projekt folgt einer strikten **Layered Architecture (Schichten-Architektur)** für optimale Wartbarkeit, Testbarkeit und Skalierbarkeit:

```text
lib/
├── core/                        # Globale Basis-Komponenten & Konfiguration
│   ├── theme/                   # AppColors, Typography, Theme-Daten
│   ├── widgets/                 # Wiederverwendbare UI-Widgets (CustomButton, CustomCard, etc.)
│   └── utils/                   # Helper, Formatierer, Mathematische Funktionen
├── data/                        # Datenhaltung, Modelle & Externe APIs
│   ├── models/                  # Data Models (FoodEntry, Meal, UserProfile, Recipe, etc.)
│   ├── mock/                    # Mock-Daten für Entwicklung & Fallback
│   ├── repositories/            # Repository-Muster zur Abstraktion von Datenquellen
│   └── services/                # Services (OpenFoodFacts, SwissFoodAPI, CookmateImporter, LocalStorage, etc.)
├── state/                       # Provider für globales State Management (Business Logic)
│   ├── journal_provider.dart    # Verwaltung von Tageseinträgen & Mahlzeiten
│   ├── profile_provider.dart    # Nutzerprofil & Nährwertziele
│   ├── food_search_provider.dart# Suche, Barcode-Scanner & KI-Parsing
│   ├── gamification_provider.dart# NutriPoints, Streaks & Badges
│   ├── weight_provider.dart     # Gewichts-Tracking & Trenddaten
│   ├── water_provider.dart      # Hydratations-Tracking
│   ├── step_provider.dart       # Schrittzähler & Aktivität
│   ├── recipe_provider.dart     # Rezepte & Entdecken-Verwaltung
│   └── theme_settings_provider.dart # Theme- & UI-Einstellungen
└── presentation/                # Benutzeroberfläche (UI-Views & Widgets)
    ├── heute/                   # Das zentrale Dashboard mit CalorieArcGauge
    ├── tagebuch/                # Tages-Detailansicht aller Mahlzeiten
    ├── fortschritt/             # Auswertung, Diagramme (fl_chart) & Statistiken
    ├── entdecken/               # Rezeptwelten & Ernährungs-Tipps
    ├── profil/                  # Profil-Einstellungen & Schweizer Nährwert-Rechner
    ├── onboarding/              # Willkommens-Flow & Zielkonfiguration
    ├── food_entry/              # Lebensmittelsuche, Barcode- & KI-Scanner
    └── main_navigation.dart     # Bottom Navigation Bar
```

---

## ⚙️ State Management & Datenfluss

Das State Management beruht konsequent auf dem **`provider`** Package (`^6.1.5`).

- **Unidirektionaler Datenfluss**:
  `UI Widgets` ➔ `Provider (Actions)` ➔ `Repositories / Services` ➔ `Provider (NotifyListeners)` ➔ `UI Update`
- **Lokale Speicherung**: Daten werden mit `shared_preferences` lokal auf dem Gerät persistiert.
- **Reaktives UI**: Trennung von Benutzeroberfläche und Geschäftslogik stellt sicher, dass UI-Widgets schlank und performant bleiben.

---

## 📦 Wichtigste Packages & Abhängigkeiten

| Package | Version | Verwendungszweck |
| :--- | :--- | :--- |
| `provider` | `^6.1.5` | Zustandsverwaltung / State Management |
| `fl_chart` | `^1.2.0` | Interaktive Diagramme (Gewichtsverlauf, Kalorien, Wasser) |
| `google_fonts` | `^8.2.1` | Typografie & Design-Alignment |
| `mobile_scanner` | `^7.4.0` | Barcode-Scanning für Lebensmittel |
| `shared_preferences` | `^2.5.5` | Lokale Datenpersistenz |
| `pdf` / `printing` / `syncfusion_flutter_pdf` | `^3.13.0` | PDF-Export & Druckfunktion für Nährwertberichte |
| `file_picker` | `^12.1.0` | Import von Cookmate-Rezeptdateien |
| `intl` | `^0.20.3` | Datumsausgabe & Lokalisierung |

---

## 📱 Hauptmodule & Screens im Detail

1. **Dashboard ("Heute")**:
   - Halbkreisförmige Kalorienanzeige (`CalorieArcGauge`) mit Aufschlüsselung nach Makronährstoffen.
   - Schnellzugriff auf Mahlzeiten (Frühstück, Mittagessen, Abendessen, Snacks).
   - Wasserzähler mit Quick-Click Gläsern und Schrittzähler-Integration.

2. **Tagebuch**:
   - Übersicht aller geloggten Speisen nach Datum.
   - Live-Nährwertberechnung und einfache Verwaltung/Löschen von Einträgen.

3. **Fortschritt**:
   - Gewichtsverlaufsgraphik mit Zielwert-Linie.
   - Wöchentliche Kalorienbilanz und Hydratationsanalyse.

4. **Entdecken**:
   - Inspiration mit Rezepten inklusive Vorbereitungszeit, Nährwerten und "Zum Tagebuch hinzufügen"-Funktion.

5. **Profil & Schweizer Nährwert-Rechner**:
   - Personalisierbare Ziele für Kalorien, Wasser, Gewicht und Makros.
   - Automatische Nährwertzielberechnung nach offiziellen SGE/BLV-Standards.

---

## ⚡ Schnelleinstieg & Installation

### Voraussetzungen
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (Version 3.12.2 oder neuer)
- Dart SDK 3.0+
- Android Studio / VS Code mit Flutter Extension

### Schritte zum Ausführen

```bash
# 1. Repository klonen
git clone https://github.com/roberthoferzuerich-alt/NutryPoints.git
cd NutryPoints

# 2. Abhängigkeiten installieren
flutter pub get

# 3. App im Entwicklungsmodus starten
flutter run
```

---

## 🧪 Testing & Qualitätssicherung

```bash
# Unit- & Widget-Tests ausführen
flutter test

# Statische Code-Analyse ausführen
flutter analyze
```

---

## 🔒 Datenschutz & Sicherheit

- **Local First**: Sämtliche Daten (Tagebuch, Gewicht, Einstellungen) bleiben standardmäßig lokal auf dem Gerät des Benutzers gespeichert.
- **Kein Tracking**: Keine Erfassung von personenbezogenen Daten ohne explizite Zustimmung.

---

**Entwickelt mit ❤️ in Flutter für eine gesunde Ernährung nach Schweizer Qualitätsstandards.**
