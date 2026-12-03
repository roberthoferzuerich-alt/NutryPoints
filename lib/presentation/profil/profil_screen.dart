import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../../core/theme/app_colors.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/custom_button.dart';
import '../../state/profile_provider.dart';
import '../../state/theme_settings_provider.dart';
import '../../data/services/cookmate_importer_service.dart';
import '../../data/repositories/repositories.dart';
import '../../data/models/models.dart';
import '../../features/releases/screens/release_screen.dart';
import 'backup_restore_screen.dart';
import 'reminders_screen.dart';
import 'target_edit_dialog.dart';
import 'nutrition_targets_screen.dart';
import 'swiss_auto_calculator_dialog.dart';
import 'documentation_screen.dart';
import 'about_screen.dart';
import 'login_screen.dart';
import 'meal_colors_screen.dart';

class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  void _openLoginScreen(BuildContext context, {bool isRegistering = false}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LoginScreen(initialIsRegistering: isRegistering),
      ),
    );
  }

  void _showEditAccountDialog(
    BuildContext context,
    ProfileProvider profileProvider,
  ) {
    final nameController = TextEditingController(
      text: profileProvider.profile.name,
    );
    final emailController = TextEditingController(
      text: profileProvider.profile.email ?? '',
    );

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Konto bearbeiten',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Name',
                prefixIcon: const Icon(Icons.person_outline_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'E-Mail-Adresse',
                prefixIcon: const Icon(Icons.email_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text(
              'Abbrechen',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              final newName = nameController.text.trim();
              final newEmail = emailController.text.trim();
              if (newName.isNotEmpty && newEmail.isNotEmpty) {
                profileProvider.updateAccount(name: newName, email: newEmail);
                Navigator.pop(dialogCtx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Kontodaten erfolgreich aktualisiert!'),
                  ),
                );
              }
            },
            child: const Text(
              'Speichern',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirmation(
    BuildContext context,
    ProfileProvider profileProvider,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Abmelden?',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        content: const Text(
          'Möchtest du dich wirklich abmelden? Deine Daten bleiben lokal auf deinem Gerät gespeichert.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Abbrechen',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              profileProvider.logout();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Erfolgreich abgemeldet. Du bist jetzt als Gast unterwegs.',
                  ),
                ),
              );
            },
            child: const Text(
              'Abmelden',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _importCookmateBackup(BuildContext context) async {
    try {
      final result = await FilePicker.pickFiles(type: FileType.any);

      if (result.isEmpty) return;

      final path = result.single.path;
      if (path == null) return;

      final file = File(path);
      final rawData = await file.readAsString();

      final parsedRecipes = CookmateImporterService.parseMultipleCookmateExport(
        rawData,
      );

      if (parsedRecipes.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Keine Rezepte gefunden.')),
          );
        }
        return;
      }

      int newCount = 0;
      int skippedCount = 0;

      // Access the food repository
      final foodRepo = HybridFoodRepository();

      for (var recipe in parsedRecipes) {
        // Check if recipe already exists (by name matching exactly)
        final existing = await foodRepo.findLocalFood(name: recipe.title);
        if (existing != null) {
          skippedCount++;
        } else {
          final customFood = FoodItem(
            id: 'cookmate_${DateTime.now().microsecondsSinceEpoch}_${newCount}',
            name: recipe.title,
            brand: 'Cookmate Import',
            servingSize: 1,
            servingUnit: 'Portion',
            calories: recipe.totalCalories / recipe.servings,
            protein: recipe.proteinPerServing,
            carbs: recipe.carbsPerServing,
            fat: recipe.fatPerServing,
            dataSourceNote: 'Cookmate Backup',
            isCustom: true,
          );
          await foodRepo.addCustomFood(customFood);
          newCount++;
        }
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Import abgeschlossen! $newCount neue Rezepte hinzugefügt. $skippedCount wurden übersprungen (bereits vorhanden).',
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Fehler beim Importieren: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.watch<ProfileProvider>();
    final goals = profileProvider.goals;
    final isGuest = profileProvider.profile.isGuest;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          AppStrings.navProfil,
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.settings_rounded,
              color: AppColors.textPrimary,
              size: 26,
            ),
            tooltip: 'Einstellungen & Anleitung',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const DocumentationScreen()),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        children: [
          // Voluntary info note matching prompt requirements
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primaryTint),
            ),
            child: Row(
              children: const [
                Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    AppStrings.voluntaryInfoNote,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // User Header Card
          CustomCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: isGuest
                      ? AppColors.darkButton
                      : AppColors.primary,
                  child: Text(
                    profileProvider.profile.name.isNotEmpty
                        ? profileProvider.profile.name[0].toUpperCase()
                        : 'N',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profileProvider.profile.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isGuest
                            ? 'Gastkonto (Lokal)'
                            : (profileProvider.profile.email ?? 'Konto Aktiv'),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isGuest
                              ? FontWeight.normal
                              : FontWeight.w600,
                          color: isGuest
                              ? AppColors.textSecondary
                              : AppColors.primary,
                        ),
                      ),
                      if (profileProvider.profile.primaryGoal != null) ...[
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            profileProvider.profile.primaryGoal!,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Dedicated Account Section Card
          const Text(
            'Lokales Benutzerkonto',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),

          if (isGuest)
            CustomCard(
              backgroundColor: AppColors.surface,
              child: Column(
                children: [
                  const Icon(
                    Icons.account_circle_rounded,
                    size: 40,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Lokales Konto einrichten',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Richte ein lokales Benutzerkonto ein, um dein persönliches Profil zu verwalten. Alle Daten bleiben zu 100% auf deinem Gerät gespeichert.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 16),
                  DarkPillButton(
                    label: 'Anmelden',
                    height: 46,
                    onPressed: () =>
                        _openLoginScreen(context, isRegistering: false),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: AppColors.primary,
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                      ),
                      onPressed: () =>
                          _openLoginScreen(context, isRegistering: true),
                      child: const Text(
                        'Neues Konto anlegen',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: const [
                          Icon(
                            Icons.verified_user_rounded,
                            color: AppColors.primary,
                            size: 22,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Lokales Konto',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0F7FA),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Aktiv • Lokal',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0288D1),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(color: AppColors.cardBorder, height: 1),
                  const SizedBox(height: 12),
                  _buildAccountRow(
                    Icons.person_outline_rounded,
                    'Name',
                    profileProvider.profile.name,
                  ),
                  const SizedBox(height: 10),
                  _buildAccountRow(
                    Icons.email_outlined,
                    'E-Mail / ID',
                    profileProvider.profile.email ?? 'Nicht angegeben',
                  ),
                  const SizedBox(height: 10),
                  _buildAccountRow(
                    Icons.storage_rounded,
                    'Speicherort',
                    'Lokal auf diesem Gerät (Offline)',
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: const BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () =>
                              _showEditAccountDialog(context, profileProvider),
                          icon: const Icon(
                            Icons.edit_outlined,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          label: const Text(
                            'Bearbeiten',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: const BorderSide(color: Colors.redAccent),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () =>
                              _showLogoutConfirmation(context, profileProvider),
                          icon: const Icon(
                            Icons.logout_rounded,
                            size: 18,
                            color: Colors.redAccent,
                          ),
                          label: const Text(
                            'Abmelden',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.redAccent,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          const SizedBox(height: 20),

          // Goals Summary Card
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Deine Gesundheitsziele',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (_) => const TargetEditDialog(),
                  );
                },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  AppStrings.editGoals,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          CustomCard(
            child: Column(
              children: [
                _buildGoalRow(
                  'Tageskalorien',
                  '${goals.calorieGoal} kcal',
                  Icons.local_fire_department_rounded,
                ),
                const Divider(color: AppColors.cardBorder, height: 24),
                _buildGoalRow(
                  'Wasserziel',
                  Formatters.formatLiters(goals.waterGoalLiters),
                  Icons.water_drop_rounded,
                ),
                const Divider(color: AppColors.cardBorder, height: 24),
                _buildGoalRow(
                  'Zielgewicht',
                  Formatters.formatWeight(goals.targetWeightKg),
                  Icons.monitor_weight_rounded,
                ),
                const Divider(color: AppColors.cardBorder, height: 24),
                _buildGoalRow(
                  'Makros (E/K/F)',
                  '${goals.proteinGoal.round()}g / ${goals.carbsGoal.round()}g / ${goals.fatGoal.round()}g',
                  Icons.pie_chart_rounded,
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          CustomCard(
            padding: const EdgeInsets.all(16),
            onTap: () {
              showDialog(
                context: context,
                builder: (_) => const SwissAutoCalculatorDialog(),
              );
            },
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text('🇨🇭', style: TextStyle(fontSize: 22)),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Schweizer Nährwertziele berechnen 🪄',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Wissenschaftliche SGE/BLV Richtwerte für dein Alter & Gewicht berechnen',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          CustomCard(
            padding: const EdgeInsets.all(16),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const NutritionTargetsScreen(),
                ),
              );
            },
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.tune_rounded,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Alle Nährwert-Höchstwerte',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Höchstwerte für Vitamine, Mineralstoffe, Zink, Zucker u.v.m. festlegen',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Settings & Preferences
          const Text(
            AppStrings.settings,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),

          CustomCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.tune_rounded,
                    color: AppColors.textPrimary,
                  ),
                  title: const Text(AppStrings.units),
                  subtitle: Text(
                    profileProvider.profile.unitSystem == 'metric'
                        ? 'Metrisch (kg, ml)'
                        : 'Imperial (lb, oz)',
                  ),
                  trailing: Switch(
                    value: profileProvider.profile.unitSystem == 'metric',
                    activeTrackColor: AppColors.primary,
                    onChanged: (_) => profileProvider.toggleUnitSystem(),
                  ),
                ),
                const Divider(color: AppColors.cardBorder, height: 1),
                Consumer<ThemeSettingsProvider>(
                  builder: (context, themeProvider, _) {
                    return Column(
                      children: [
                        ListTile(
                          leading: Icon(
                            themeProvider.themeMode == ThemeMode.dark
                                ? Icons.dark_mode_outlined
                                : Icons.light_mode_outlined,
                          ),
                          title: const Text('Erscheinungsbild'),
                          subtitle: Text(themeProvider.themeModeLabel),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () =>
                              _showThemeModeDialog(context, themeProvider),
                        ),
                        const Divider(color: AppColors.cardBorder, height: 1),
                        ListTile(
                          leading: const Icon(Icons.language_rounded),
                          title: const Text('Sprache'),
                          subtitle: Text(themeProvider.localeLabel),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () =>
                              _showLocaleDialog(context, themeProvider),
                        ),
                      ],
                    );
                  },
                ),
                const Divider(color: AppColors.cardBorder, height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.palette_outlined,
                    color: AppColors.textPrimary,
                  ),
                  title: const Text('Mahlzeiten-Farben'),
                  subtitle: const Text(
                    'Hintergrundfarben für Tagebuch anpassen',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const MealColorsScreen(),
                      ),
                    );
                  },
                ),
                const Divider(color: AppColors.cardBorder, height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.notifications_none_rounded,
                    color: AppColors.textPrimary,
                  ),
                  title: const Text(AppStrings.notifications),
                  subtitle: const Text(
                    'Erinnerung zum Wasser trinken, Wiegen & Fasten',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const RemindersScreen(),
                      ),
                    );
                  },
                ),
                const Divider(color: AppColors.cardBorder, height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.shield_outlined,
                    color: AppColors.textPrimary,
                  ),
                  title: const Text(AppStrings.privacyAndExport),
                  subtitle: const Text('JSON-Backup exportieren & wiederherstellen'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const BackupRestoreScreen(),
                      ),
                    );
                  },
                ),
                const Divider(color: AppColors.cardBorder, height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.new_releases_outlined,
                    color: AppColors.primary,
                  ),
                  title: const Text('Releases & Neuerungen'),
                  subtitle: const Text('Versionshistorie und aktuelle Änderungen'),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.primary,
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ReleaseScreen(),
                      ),
                    );
                  },
                ),
                const Divider(color: AppColors.cardBorder, height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.file_upload_outlined,
                    color: AppColors.primary,
                  ),
                  title: const Text('Cookmate Backup importieren'),
                  subtitle: const Text(
                    'Importiert Rezepte, die noch nicht vorhanden sind',
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.primary,
                  ),
                  onTap: () => _importCookmateBackup(context),
                ),
                const Divider(color: AppColors.cardBorder, height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.help_outline_rounded,
                    color: AppColors.primary,
                  ),
                  title: const Text('Benutzeranleitung & Hilfebereich'),
                  subtitle: const Text(
                    'Vollständige Anleitung aller Funktionen & Links',
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.primary,
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const DocumentationScreen(),
                      ),
                    );
                  },
                ),
                const Divider(color: AppColors.cardBorder, height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.primary,
                  ),
                  title: const Text('Über mich & Team'),
                  subtitle: const Text('Robert Hofer & Antigravity AI'),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.primary,
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AboutScreen()),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _showThemeModeDialog(
    BuildContext context,
    ThemeSettingsProvider themeProvider,
  ) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Erscheinungsbild'),
        content: RadioGroup<ThemeMode>(
          groupValue: themeProvider.themeMode,
          onChanged: (mode) {
            if (mode != null) {
              themeProvider.setThemeMode(mode);
              Navigator.pop(ctx);
            }
          },
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<ThemeMode>(
                value: ThemeMode.system,
                title: Text('Systemstandard'),
                subtitle: Text('Folgt den Geräteeinstellungen'),
              ),
              RadioListTile<ThemeMode>(
                value: ThemeMode.light,
                title: Text('Hell'),
              ),
              RadioListTile<ThemeMode>(
                value: ThemeMode.dark,
                title: Text('Dunkel'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Schließen'),
          ),
        ],
      ),
    );
  }

  void _showLocaleDialog(
    BuildContext context,
    ThemeSettingsProvider themeProvider,
  ) {
    final currentCode = themeProvider.locale?.languageCode ?? 'system';
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sprache wählen'),
        content: RadioGroup<String>(
          groupValue: currentCode,
          onChanged: (code) {
            if (code == null) return;
            themeProvider.setLocale(code == 'system' ? null : Locale(code));
            Navigator.pop(ctx);
          },
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<String>(
                value: 'system',
                title: Text('Systemstandard'),
              ),
              RadioListTile<String>(
                value: 'de',
                title: Text('Deutsch'),
              ),
              RadioListTile<String>(
                value: 'fr',
                title: Text('Français'),
              ),
              RadioListTile<String>(
                value: 'it',
                title: Text('Italiano'),
              ),
              RadioListTile<String>(
                value: 'en',
                title: Text('English'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Schließen'),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.textSecondary),
        const SizedBox(width: 10),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildGoalRow(String title, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}
