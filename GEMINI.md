# Spracheinstellungen
Antworte immer auf Deutsch.

# Projektkontext: NutriPoints
Dieses Projekt ist eine Flutter-App zum Thema Ernährungstracking und Gesundheit.

## Architektur & Ordnerstruktur
Das Projekt verwendet eine Schichten-Architektur (Layered Architecture):
- `core/`: Beinhaltet das Theme, wiederverwendbare Widgets, Utils und L10n.
- `data/`: Beinhaltet Models, externe Services (z.B. OpenFoodFacts, SwissFood) und Repositories.
- `state/`: Beinhaltet die Provider für das State Management.
- `presentation/`: UI-Code, aufgeteilt in die Haupt-Features (`heute`, `tagebuch`, `fortschritt`, `profil`, `entdecken`, `food_entry`).

## State Management
- Wir nutzen strikt das **`provider`**-Package (Version ^6.1.5).
- Sämtlicher globaler State und Geschäftslogik liegen im Ordner `lib/state/` (z.B. `journal_provider.dart`, `profile_provider.dart`).
- Neue Logik sollte als Provider implementiert und UI-Widgets so einfach wie möglich gehalten werden (strikte Trennung von UI und Logik).

## Code-Style & Best Practices
- Greife für die UI auf unsere wiederverwendbaren Widgets in `core/widgets/` zurück (wie `custom_button.dart`, `custom_card.dart`).
- Nutze `google_fonts` für die Typografie und die im `core/theme/` definierten Farben (`app_colors.dart`).
- Verwende strikte Null-Safety und deklariere Variablen, wenn möglich, `final`.
- Asynchrone Operationen in den Services/Providern immer sauber mit `try-catch` abfangen.

## Wichtige Packages (Referenz)
- Charts & Graphen: `fl_chart`
- PDF Generierung: `pdf`, `printing`, `syncfusion_flutter_pdf`
- Kamera & Scanner: `mobile_scanner`
- Speicherung: `shared_preferences`