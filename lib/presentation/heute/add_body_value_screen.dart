import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class BodyMetricCategory {
  final String icon;
  final String name;
  final String unit;
  final double defaultValue;

  const BodyMetricCategory({
    required this.icon,
    required this.name,
    required this.unit,
    required this.defaultValue,
  });
}

class AddBodyValueScreen extends StatelessWidget {
  const AddBodyValueScreen({super.key});

  static const List<BodyMetricCategory> categories = [
    BodyMetricCategory(icon: '🫀', name: 'EKG / Puls', unit: 'BPM', defaultValue: 72.0),
    BodyMetricCategory(icon: '🦶', name: 'Körperfett', unit: '%', defaultValue: 18.5),
    BodyMetricCategory(icon: '⏱️', name: 'Blutdruck', unit: 'mmHg', defaultValue: 120),
    BodyMetricCategory(icon: '💉', name: 'Blutzucker', unit: 'mmol/l', defaultValue: 5.3),
    BodyMetricCategory(icon: '💪', name: 'Muskelanteil', unit: '%', defaultValue: 42.0),
    BodyMetricCategory(icon: '📏', name: 'Taillenumfang', unit: 'cm', defaultValue: 84.0),
    BodyMetricCategory(icon: '📏', name: 'Hüftumfang', unit: 'cm', defaultValue: 92.0),
    BodyMetricCategory(icon: '📏', name: 'Brustumfang', unit: 'cm', defaultValue: 98.0),
    BodyMetricCategory(icon: '📏', name: 'Oberschenkelumfang', unit: 'cm', defaultValue: 56.0),
    BodyMetricCategory(icon: '📏', name: 'Oberarmumfang', unit: 'cm', defaultValue: 34.0),
  ];

  void _openValueInputDialog(BuildContext context, BodyMetricCategory cat) {
    if (cat.name == 'Blutdruck') {
      final systolicController = TextEditingController(text: '120');
      final diastolicController = TextEditingController(text: '80');

      showDialog(
        context: context,
        builder: (ctx) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(
              children: [
                Text(cat.icon, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${cat.name} eingeben',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Systolischer / Diastolischer Wert in mmHg:',
                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Systolisch (oben)',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 4),
                          TextField(
                            controller: systolicController,
                            keyboardType: TextInputType.number,
                            autofocus: true,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            decoration: InputDecoration(
                              hintText: '120',
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: Color(0xFF10B981), width: 2),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(left: 8, right: 8, bottom: 10),
                      child: Text(
                        '/',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Diastolisch (unten)',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 4),
                          TextField(
                            controller: diastolicController,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            decoration: InputDecoration(
                              hintText: '80',
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: Color(0xFF10B981), width: 2),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Abbrechen', style: TextStyle(color: AppColors.textSecondary)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.darkButton,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  final sys = int.tryParse(systolicController.text.trim());
                  final dia = int.tryParse(diastolicController.text.trim());
                  if (sys != null && dia != null) {
                    Navigator.pop(ctx);
                    Navigator.pop(context, {
                      'name': cat.name,
                      'value': '$sys/$dia',
                      'unit': cat.unit,
                    });
                  }
                },
                child: const Text('Speichern', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      );
      return;
    }

    final controller = TextEditingController(text: cat.defaultValue.toStringAsFixed(1));

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Text(cat.icon, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${cat.name} eingeben',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Wert in ${cat.unit}:',
                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                autofocus: true,
                decoration: InputDecoration(
                  suffixText: cat.unit,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFF10B981), width: 2),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Abbrechen', style: TextStyle(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.darkButton,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                final val = double.tryParse(controller.text);
                if (val != null) {
                  Navigator.pop(ctx);
                  Navigator.pop(context, {'name': cat.name, 'value': val, 'unit': cat.unit});
                }
              },
              child: const Text('Speichern', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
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
          'Körperwert hinzufügen',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: ListView.separated(
          itemCount: categories.length,
          separatorBuilder: (context, index) => const Divider(
            height: 1,
            thickness: 1,
            color: Color(0xFFE2E8F0),
            indent: 16,
            endIndent: 16,
          ),
          itemBuilder: (context, index) {
            final cat = categories[index];
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              leading: Text(
                cat.icon,
                style: const TextStyle(fontSize: 22),
              ),
              title: Text(
                cat.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textPrimary,
                size: 24,
              ),
              onTap: () => _openValueInputDialog(context, cat),
            );
          },
        ),
      ),
    );
  }
}
