# NutriPoints Release Notes

## v1.1.0 (2026-12-31)

**NutriPoints 1.1 – Modernes UI-Redesign**

### Neu
- **Design-System & Dark-Mode-Schnellschalter:** Neue Farb-, Abstands- und Radien-Tokens mit `Plus Jakarta Sans`, vollständiger Light-/Dark-Mode-Unterstützung und manuellem Umschalter im Header
- **Animierter Kalorien-Ring:** Vollkreis-Ring mit grünem Verlauf, Count-Up-Animation und Schweizer Zahlenformat (`1'950`)
- **Schwebende Glassmorphism-Navigation:** Abgerundete Bottom-Bar mit `BackdropFilter`-Blur, Safe-Area-Support und animiertem Pill-Indikator

### Verbessert
- **Makro-Balken:** Dickere, abgerundete Pill-Balken mit Makro-Farbcode und flüssiger Füll-Animation
- **Ansicht „Heute“:** Dynamische Tageszeit-Begrüßung, Punkte- und Streak-Pills, veredelte Tages-Tipp-Karte mit Verlauf und Intervallfasten-Karte mit rundem Fortschrittsring
- **Mahlzeiten:** Farbiges Icon-Badge, Kalorien-Fortschritt je Mahlzeit, freundlicher Empty-State und runder „+“-Button mit Hover-/Press-Feedback
- **Responsive & Barrierefreiheit:** Zweispalten-Dashboard ab `780 px`, `44 px` Mindest-Touch-Targets, `Semantics`-Labels und Respektierung von `prefers-reduced-motion`

---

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
