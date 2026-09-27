import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/custom_card.dart';

class DocumentationScreen extends StatelessWidget {
  const DocumentationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Benutzeranleitung',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        children: [
          // Banner
          CustomCard(
            backgroundColor: AppColors.primaryLight,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.menu_book_rounded, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'NutriPulse Anleitung',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Alle Funktionen, Bildschirme und Bedienungsschritte im Überblick.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Section 1: Onboarding
          _buildDocCard(
            title: '1. Erster Start & Onboarding',
            icon: Icons.rocket_launch_rounded,
            content: 'NutriPulse erfordert beim ersten Start kein Konto, keine E-Mail und keinen Fragebogen.\n\n'
                '• Button "Ohne Konto starten": Startet sofort mit voreingestellten neutralen Standardzielen.\n'
                '• Optionale Zielauswahl: Gesünder essen, Gewicht reduzieren, Gewicht halten oder Muskeln aufbauen.\n'
                '• Überspringen: Kann mit "Später festlegen" übersprungen werden.',
          ),

          const SizedBox(height: 12),

          // Section 2: Heute (Dashboard)
          _buildDocCard(
            title: '2. Bildschirm: Heute (Dashboard)',
            icon: Icons.today_rounded,
            content: 'Das zentrale Dashboard zeigt deinen täglichen Fortschritt:\n\n'
                '• Kalorien-Halbkreis-Ring: Zeigt große verbleibende Kalorien ("Übrig"), gegessene und verbrannte Kalorien.\n'
                '• Makronährstoff-Balken: Fortschritt für Kohlenhydrate, Eiweiß und Fett.\n'
                '• Ernährung / Mahlzeiten: Frühstück, Mittagessen, Abendessen und Snacks. Tippe auf "+", um Lebensmittel hinzuzufügen.\n'
                '• Wasserzähler: Tippe auf die Gläser (+250 ml), um getrunkenes Wasser schnell zu dokumentieren.\n'
                '• Körperwerte / Gewicht: Passe dein Gewicht mit "-" und "+" Buttons direkt an.',
          ),

          const SizedBox(height: 12),

          // Section 3: Tagebuch
          _buildDocCard(
            title: '3. Bildschirm: Tagebuch',
            icon: Icons.book_rounded,
            content: 'Detaillierte Tagesübersicht:\n\n'
                '• Datumswähler (< Datum >): Wechsel zwischen Tagen mit Pfeilen oder Kalender-Dialog.\n'
                '• Mahlzeiten-Details: Zeigt Portionsgrößen, Makros und Kalorien pro Gericht.\n'
                '• Löschfunktion: Tippe auf "X", um Einträge zu entfernen.\n'
                '• Tagesabschluss: Summe aller Nährwerte am unteren Rand.',
          ),

          const SizedBox(height: 12),

          // Section 4: Schweizer BLV Nährwert- & Früchtedatenbank
          _buildDocCard(
            title: '4. Schweizer Nährwertdatenbank (BLV / ETH)',
            icon: Icons.flag_rounded,
            content: 'Integrierte offizielle Schweizer Referenzen:\n\n'
                '• Schweizer Früchte & Beeren: Gala, Boskoop & Braeburn Äpfel, Williams Birnen, Fellenberg Zwetschgen, Walliser Aprikosen AOP, Kirschen, Erdbeeren, Himbeeren, Meerträubli, Tessiner Marroni u.v.m.\n'
                '• Spezialitäten & Käse: Emmentaler AOP, Gruyère AOP, Appenzeller AOP, Bündnerfleisch, Cervelat, Sonntagszopf, Birchermüesli, Rivella, Cailler.\n'
                '• Cookmate Import: Rezepte importieren und automatisch mit der Schweizer BLV-Datenbank abgleichen.\n'
                '• Vorlagen-Picker: Beim Erstellen eigener Lebensmittel Schweizer Referenzwerte direkt übernehmen.',
          ),

          const SizedBox(height: 12),

          // Section 5: Lebensmittelsuche
          _buildDocCard(
            title: '5. Lebensmittel-Schnellerfassung (< 30s)',
            icon: Icons.search_rounded,
            content: 'Schneller Erfassungsprozess:\n\n'
                '• Suchleiste: Suche nach Begriffen wie "Schweizer Erdbeeren", "Zwetschgen" oder "Haferflocken".\n'
                '• Barcode-Scanner & Kamera KI: Scanne Barcodes oder erstelle KI-Mahlzeitenerfassungen.\n'
                '• Portionsrechner: Wähle Gramm/Menge mit "-" / "+" oder Direkteingabe.\n'
                '• Eigenes Lebensmittel: Erstelle eigene Gerichte über das "+"-Icon oben rechts.',
          ),

          const SizedBox(height: 12),

          // Section 6: Fortschritt
          _buildDocCard(
            title: '6. Bildschirm: Fortschritt',
            icon: Icons.insights_rounded,
            content: 'Grafische Auswertungen:\n\n'
                '• Gewichtsverlauf: Interaktiver Linienchart mit Gewichts-Trend.\n'
                '• Kalorienübersicht: Wochentages-Balkendiagramm.\n'
                '• Streak-Zähler & NutriPoints: Belohnungspunkte, Badges und geführte Tagebuch-Tage.',
          ),

          const SizedBox(height: 12),

          // Section 7: Entdecken & Rezepte
          _buildDocCard(
            title: '7. Bildschirm: Entdecken (Rezepte)',
            icon: Icons.explore_rounded,
            content: 'Inspiration & gesunde Rezepte:\n\n'
                '• Kategoriefilter: Frühstück, Schnell, Proteinreich, Vegetarisch.\n'
                '• Rezeptdetail: Nährwerte, Zutatenliste und Zubereitungsschritte.\n'
                '• "Zum Tagebuch hinzufügen": Übernimmt das Rezept direkt in deine Tages-Mahlzeiten.',
          ),

          const SizedBox(height: 12),

          // Section 8: Profil & Einstellungen
          _buildDocCard(
            title: '8. Bildschirm: Profil & Einstellungen',
            icon: Icons.settings_rounded,
            content: 'Verwaltung deiner Ziele:\n\n'
                '• Schweizer Nährwert-Rechner: Berechne Makro- & Mikronährstoffziele (SGE / BLV) automatisch.\n'
                '• Ziele bearbeiten: Passe Kalorien, Wasser, Zielgewicht und Makros freiwillig an.\n'
                '• Einheiten: Switch zwischen Metrisch (kg/ml) und Imperial (lb/oz).\n'
                '• Benachrichtigungen & Datenschutz: Daten bleiben lokal gespeichert.',
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildDocCard({
    required String title,
    required IconData icon,
    required String content,
  }) {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(color: AppColors.cardBorder, height: 1),
          const SizedBox(height: 10),
          Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
