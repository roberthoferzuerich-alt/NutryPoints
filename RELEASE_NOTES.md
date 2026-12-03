# NutriPoints Release Notes

## v1.0.0 (2026-12-03)

**NutriPoints 1.0 – Großes Funktions-Update**

### Neu
- **Dark Mode & Mehrsprachigkeit:** Umschaltbares Erscheinungsbild (System, Hell, Dunkel) und App-Sprache (Deutsch, Français, Italiano, English) in den Profil-Einstellungen
- **JSON-Backup & Wiederherstellung:** Vollständiger Export und Import sämtlicher lokaler Nutzerdaten als JSON-Datei oder über die Zwischenablage
- **Intervallfasten-Timer:** Pläne von 12:12 bis 20:4 mit Fortschrittsring, Stoffwechselphasen, Historie und Schnellzugriff auf dem Heute-Dashboard
- **Mahlzeiten-Vorlagen & Quick-Add:** Mahlzeiten aus dem Tagebuch als Vorlagen speichern und mit einem Klick wiederverwenden sowie direkte Kalorien-/Makro-Schnelleingabe
- **Wochenplaner & Einkaufsliste:** Wochenplan (Mo–So) aus Rezepten, Vorlagen oder eigenen Gerichten mit automatisch generierter, kategorisierter Einkaufsliste
- **Wochen- & Monats-Nährwerttrends:** 7- und 30-Tage-Auswertung mit Kalorienverlauf, Makro-Durchschnitten und Mikronährstoff-Ampel
- **Wochen-Challenges & neue Abzeichen:** Erweiterte Gamification mit wöchentlichen Zielen und NutriPoints-Belohnungen
- **Lokale Erinnerungen:** Konfigurierbare Benachrichtigungen für Wasser, Mahlzeiten, Wiegen und Fasten-Ende
- **Release-Übersicht & Release-Prüfung:** Neuer Release-Screen im Profil-Menü, direkte Web-Route (`#/releases` & `?view=releases`) und automatisierte Prüfung beim Bauen

### Verbessert
- Automatische, verlustfreie Migration lokaler `SharedPreferences`-Daten in eine lokale SQLite-Datenbank
- Einheitliche Material-3-Oberflächen mit Theme-bewussten Karten und Dialogen
