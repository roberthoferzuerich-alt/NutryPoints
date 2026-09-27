import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../state/weight_provider.dart';
import 'add_body_value_screen.dart';
import 'doctor_report_screen.dart';
import 'ekg_waveform_widget.dart';

class BodyValuesScreen extends StatefulWidget {
  const BodyValuesScreen({super.key});

  @override
  State<BodyValuesScreen> createState() => _BodyValuesScreenState();
}

class _BodyValuesScreenState extends State<BodyValuesScreen> {
  final Map<String, dynamic> _additionalValues = {
    'Körperfett': 18.5,
    'Bauchumfang': 84.0,
    'Brustumfang': 98.0,
    'Hüftumfang': 92.0,
    'Muskelmasse': 42.0,
  };

  void _navigateToAddBodyValue() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const AddBodyValueScreen()),
    );

    if (result != null && mounted) {
      final String name = result['name'] ?? '';
      final dynamic val = result['value'];
      final String unit = result['unit'] ?? '';

      setState(() {
        _additionalValues[name] = val;
      });

      final String displayVal = val is double ? val.toStringAsFixed(1) : val.toString();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$name ($displayVal $unit) gespeichert!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    final weight = context.watch<WeightProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary, size: 24),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Körperwerte',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.assignment_outlined, color: AppColors.primary, size: 26),
            tooltip: 'Arzt-Bericht erstellen',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DoctorReportScreen()),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Card 1: Gewicht (Matching screenshot)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 20.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x06000000),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Gewicht',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Ziel: ${Formatters.formatWeight(weight.targetWeightKg)}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Minus Button (Green outlined circular button matching screenshot)
                              InkWell(
                                onTap: () => weight.decrementWeight(),
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: const Color(0xFF10B981), width: 2),
                                  ),
                                  child: const Icon(
                                    Icons.remove_rounded,
                                    color: Color(0xFF10B981),
                                    size: 22,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),

                              // Current Weight Text (Shrink-proof with FittedBox)
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    Formatters.formatWeight(weight.currentWeightKg),
                                    style: const TextStyle(
                                      fontSize: 34,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.textPrimary,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),

                              // Plus Button (Green outlined circular button matching screenshot)
                              InkWell(
                                onTap: () => weight.incrementWeight(),
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: const Color(0xFF10B981), width: 2),
                                  ),
                                  child: const Icon(
                                    Icons.add_rounded,
                                    color: Color(0xFF10B981),
                                    size: 22,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Card 1b: Galaxy Watch EKG Waveform Card
                    const EkgWaveformWidget(),

                    const SizedBox(height: 20),

                    // Card 2: Mint Green Motivation Banner (Matching screenshot)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F8F5),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          // Scale Icon Box
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF2ECC71), Color(0xFF27AE60)],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x2227AE60),
                                  blurRadius: 8,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.scale_rounded,
                              color: Colors.white,
                              size: 30,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Text matching screenshot
                          const Text(
                            'Kontrolliere regelmäßig deinen\nFortschritt, aber mach dich nicht\nverrückt.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E232A),
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Card 2b: Arzt-Bericht Banner Card
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const DoctorReportScreen()),
                        );
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFBBF7D0)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDCFCE7),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(Icons.local_hospital_rounded, color: Color(0xFF166534), size: 26),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'Arzt-Bericht erstellen',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF166534),
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Druckfertige Zusammenfassung aller Vitalwerte für den Arztbesuch',
                                    style: TextStyle(fontSize: 12, color: Color(0xFF15803D)),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF166534), size: 18),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Card 3: Additional Logged Body Values Section
                    const Text(
                      'Weitere Werte',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),

                    ..._additionalValues.entries.map((entry) {
                      String unit = 'kg';
                      if (entry.key == 'Körperfett' || entry.key == 'Muskelmasse' || entry.key == 'Muskelanteil') {
                        unit = '%';
                      } else if (entry.key.contains('umfang')) {
                        unit = 'cm';
                      } else if (entry.key == 'Blutdruck') {
                        unit = 'mmHg';
                      } else if (entry.key == 'Blutzucker') {
                        unit = 'mmol/l';
                      }
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              entry.key,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              entry.value is double
                                  ? '${(entry.value as double).toStringAsFixed(1)} $unit'
                                  : '${entry.value} $unit',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF10B981),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),

            // Bottom Fixed Action Button (Protected against System Navigation bar)
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 12.0, bottom: 16.0),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x08000000),
                      blurRadius: 8,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF212529),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    onPressed: _navigateToAddBodyValue,
                    child: const Text(
                      'Mehr hinzufügen',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
