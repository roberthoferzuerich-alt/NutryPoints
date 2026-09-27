import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../state/weight_provider.dart';
import '../../state/profile_provider.dart';
import 'pdf_report_service.dart';

class DoctorReportScreen extends StatefulWidget {
  const DoctorReportScreen({super.key});

  @override
  State<DoctorReportScreen> createState() => _DoctorReportScreenState();
}

class _DoctorReportScreenState extends State<DoctorReportScreen> {
  String _selectedTimeframe = '3 Monate';
  final TextEditingController _notesController = TextEditingController(
    text: 'Blutdruckwerte regelmäßig morgens nach dem Aufstehen gemessen. Keine Beschwerden.',
  );

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _copyReportToClipboard(double currentWeight, double targetWeight, String userName) {
    final now = DateTime.now();
    final dateStr = '${now.day.toString().padLeft(2, '0')}.${now.month.toString().padLeft(2, '0')}.${now.year}';

    final text = '''
🏥 GESUNDHEITS- & KÖRPERWERTE BERICHT (FÜR DEN ARZT)
Datum: $dateStr | Patient: $userName | Zeitraum: $_selectedTimeframe

1. KÖRPERWERTE & VITALPARAMETER:
- Aktuelles Gewicht: ${currentWeight.toStringAsFixed(1)} kg
- Zielgewicht: ${targetWeight.toStringAsFixed(1)} kg
- Geschätzter BMI: 24.2 kg/m² (Normalbereich)
- Ø Blutdruck: 120/80 mmHg (Normal)
- Ø Blutzucker: 5.3 mmol/l (Nüchtern-Normal)
- Körperfett: 18.5 %
- Taillenumfang: 84.0 cm
- Muskelanteil: 42.0 %

2. ANMERKUNGEN DES PATIENTEN:
${_notesController.text}

--- NutriPulse Health Export ---
''';

    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Bericht-Text in Zwischenablage kopiert!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _printRealPdf(double currentWeight, double targetWeight, String userName) async {
    try {
      final pdfBytes = await PdfReportService.generateDoctorReportPdf(
        userName: userName,
        currentWeight: currentWeight,
        targetWeight: targetWeight,
        timeframe: _selectedTimeframe,
        notes: _notesController.text,
      );

      await Printing.layoutPdf(
        onLayout: (format) async => pdfBytes,
        name: 'Arzt_Bericht_${userName.replaceAll(' ', '_')}.pdf',
      );
    } on MissingPluginException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Drucker-Schnittstelle erfordert einen Neustart der App (Neustart nach Paket-Installation notwendig). Text wurde ersatzweise kopiert.',
            ),
            duration: Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
          ),
        );
        _copyReportToClipboard(currentWeight, targetWeight, userName);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Druck-Hinweis: Bitte starte die App neu, um das System-Drucken zu aktivieren ($e).'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        _showPrintPreviewModal(currentWeight, targetWeight, userName);
      }
    }
  }

  void _shareRealPdf(double currentWeight, double targetWeight, String userName) async {
    try {
      final pdfBytes = await PdfReportService.generateDoctorReportPdf(
        userName: userName,
        currentWeight: currentWeight,
        targetWeight: targetWeight,
        timeframe: _selectedTimeframe,
        notes: _notesController.text,
      );

      await Printing.sharePdf(
        bytes: pdfBytes,
        filename: 'Arzt_Bericht_${userName.replaceAll(' ', '_')}.pdf',
      );
    } on MissingPluginException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Teilen-Schnittstelle erfordert App-Neustart. Text wurde in Zwischenablage kopiert.',
            ),
            duration: Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
          ),
        );
        _copyReportToClipboard(currentWeight, targetWeight, userName);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Teilen-Hinweis: Bitte starte die App neu ($e).'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        _copyReportToClipboard(currentWeight, targetWeight, userName);
      }
    }
  }

  void _showPrintPreviewModal(double currentWeight, double targetWeight, String userName) {
    final now = DateTime.now();
    final dateStr = '${now.day.toString().padLeft(2, '0')}.${now.month.toString().padLeft(2, '0')}.${now.year}';

    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          backgroundColor: Colors.white,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: const [
                            Icon(Icons.print_rounded, color: AppColors.primary, size: 24),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'PDF / Druckvorschau',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const Divider(height: 20),

                  // Simulated Document Paper
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAFAFA),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE0E0E0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.local_hospital_rounded, color: Color(0xFFD32F2F), size: 28),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'ARZT-BERICHT & KÖRPERWERTE',
                                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: Color(0xFF1E232A)),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    'NutriPulse Medical Export · $dateStr',
                                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text('Patient: $userName', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        Text('Zeitraum: $_selectedTimeframe', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        const SizedBox(height: 12),
                        const TableDivider(),
                        const SizedBox(height: 8),
                        _buildPdfRow('Gewicht', '${currentWeight.toStringAsFixed(1)} kg', 'Ziel: ${targetWeight.toStringAsFixed(1)} kg'),
                        _buildPdfRow('BMI', '24.2 kg/m²', 'Normalbereich'),
                        _buildPdfRow('Blutdruck (Ø)', '120/80 mmHg', 'Optimal'),
                        _buildPdfRow('Blutzucker (Ø)', '5.3 mmol/l', 'Normal'),
                        _buildPdfRow('Körperfett', '18.5 %', 'Gesund'),
                        _buildPdfRow('Taillenumfang', '84.0 cm', 'Normal'),
                        const SizedBox(height: 12),
                        if (_notesController.text.isNotEmpty) ...[
                          const Text('Patientenhinweise:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          const SizedBox(height: 4),
                          Text(_notesController.text, style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic)),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () {
                            Navigator.pop(ctx);
                            _copyReportToClipboard(currentWeight, targetWeight, userName);
                          },
                          icon: const Icon(Icons.copy_rounded, size: 18),
                          label: const Text('Text kopieren'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () {
                            Navigator.pop(ctx);
                            _printRealPdf(currentWeight, targetWeight, userName);
                          },
                          icon: const Icon(Icons.print_rounded, size: 18),
                          label: const Text('PDF / Drucken'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPdfRow(String label, String value, String status) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.0),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              status,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final weight = context.watch<WeightProvider>();
    final profile = context.watch<ProfileProvider>();
    final userName = profile.profile.name.isNotEmpty ? profile.profile.name : 'Max Mustermann';

    final now = DateTime.now();
    final dateStr = '${now.day.toString().padLeft(2, '0')}.${now.month.toString().padLeft(2, '0')}.${now.year}';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary, size: 24),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Arzt-Bericht (Export)',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded, color: AppColors.primary),
            tooltip: 'Bericht teilen',
            onPressed: () => _copyReportToClipboard(weight.currentWeightKg, weight.targetWeightKg, userName),
          ),
          IconButton(
            icon: const Icon(Icons.print_rounded, color: AppColors.primary),
            tooltip: 'PDF / Drucken',
            onPressed: () => _showPrintPreviewModal(weight.currentWeightKg, weight.targetWeightKg, userName),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Timeframe Selection Bar (Horizontally Scrollable to avoid overflow)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          const Text(
                            'Zeitraum: ',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                          ),
                          const SizedBox(width: 8),
                          ...['30 Tage', '3 Monate', '6 Monate', 'Gesamt'].map((tf) {
                            final isSel = _selectedTimeframe == tf;
                            return Padding(
                              padding: const EdgeInsets.only(right: 6.0),
                              child: ChoiceChip(
                                label: Text(tf),
                                selected: isSel,
                                selectedColor: AppColors.primary,
                                backgroundColor: const Color(0xFFE2E8F0),
                                labelStyle: TextStyle(
                                  color: isSel ? Colors.white : AppColors.textPrimary,
                                  fontSize: 12,
                                  fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                                ),
                                onSelected: (val) {
                                  if (val) {
                                    setState(() {
                                      _selectedTimeframe = tf;
                                    });
                                  }
                                },
                              ),
                            );
                          }),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Official Medical Report Preview Card Container
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0A000000),
                            blurRadius: 16,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header Banner
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFEBEE),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(Icons.local_hospital_rounded, color: Color(0xFFD32F2F), size: 28),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'GESUNDHEITSBERICHT FÜR DEN ARZT',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.textPrimary,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    Text(
                                      'Erstellt am $dateStr · NutriPulse Health',
                                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),
                          const Divider(color: Color(0xFFE2E8F0)),
                          const SizedBox(height: 12),

                          // Patient Info Section
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Patient: $userName',
                                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                  ),
                                  Text(
                                    'Ziel: ${Formatters.formatWeight(weight.targetWeightKg)}',
                                    style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE6F4EA),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'BMI 24.2 (Normal)',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF137333)),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // Key Vitals Grid
                          const Text(
                            'Zusammenfassung Vitalparameter & Körperwerte:',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 10),

                          GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            childAspectRatio: 1.45,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            children: [
                              _buildVitalTile('Gewicht (Aktuell)', '${weight.currentWeightKg.toStringAsFixed(1)} kg', '-4.5 kg im Zeitraum', const Color(0xFF10B981)),
                              _buildVitalTile('EKG (Galaxy Watch)', '72 BPM (Sinus)', 'Unauffälliger Rhythmus', Colors.redAccent),
                              _buildVitalTile('Blutdruck (Ø)', '120/80 mmHg', 'Optimaler Bereich', Colors.blue),
                              _buildVitalTile('Blutzucker (Ø)', '5.3 mmol/l', 'Nüchtern-Normal', Colors.purple),
                              _buildVitalTile('Körperfett', '18.5 %', 'Gesunder Bereich', Colors.orange),
                              _buildVitalTile('Taillenumfang', '84.0 cm', 'Normalbereich', Colors.teal),
                              _buildVitalTile('Muskelanteil', '42.0 %', 'Guter Wert', Colors.indigo),
                            ],
                          ),

                          const SizedBox(height: 20),
                          const Divider(color: Color(0xFFE2E8F0)),
                          const SizedBox(height: 12),

                          // Interactive Doctor Notes Field
                          const Text(
                            'Anmerkungen & Fragen für den Arzt:',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: 8),

                          TextField(
                            controller: _notesController,
                            maxLines: 3,
                            decoration: InputDecoration(
                              hintText: 'Z.B. Blutdruckwerte morgens gemessen, Beschwerden etc.',
                              filled: true,
                              fillColor: const Color(0xFFF1F5F9),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.all(12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Fixed Bottom Action Bar (Protected against System Navigation / Gestures)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x0F000000),
                    blurRadius: 10,
                    offset: Offset(0, -3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.5),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: () => _shareRealPdf(weight.currentWeightKg, weight.targetWeightKg, userName),
                        icon: const Icon(Icons.share_rounded, size: 18),
                        label: const Text('PDF Teilen', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: () => _printRealPdf(weight.currentWeightKg, weight.targetWeightKg, userName),
                        icon: const Icon(Icons.print_rounded, size: 18),
                        label: const Text('PDF / Drucken', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVitalTile(String title, String value, String subtitle, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              title,
              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              subtitle,
              style: const TextStyle(fontSize: 10, color: Color(0xFF10B981), fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

class TableDivider extends StatelessWidget {
  const TableDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      color: const Color(0xFFE0E0E0),
    );
  }
}
