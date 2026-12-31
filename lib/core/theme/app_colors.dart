import 'package:flutter/material.dart';

/// Zentrale Design-System-Tokens für NutriPoints (Farben, Radien, Abstände, Schatten).
class AppColors {
  // Prevent instantiation
  AppColors._();

  // Primary Accent Colors (Fresh Emerald Wellness Green)
  static const Color primary = Color(0xFF059669);
  static const Color primaryDark = Color(0xFF047857);
  static const Color primaryLight = Color(0xFFECFDF5);
  static const Color primaryTint = Color(0xFFD1FAE5);
  static const Color primaryGradientStart = Color(0xFF10B981);
  static const Color primaryGradientEnd = Color(0xFF047857);

  // Background & Surface Colors (Light Mode)
  static const Color background = Color(0xFFF4F7F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFF8FAF9);
  static const Color cardBorder = Color(0xFFE3ECE7);

  // Text Colors (Light Mode – WCAG AA contrast)
  static const Color textPrimary = Color(0xFF111B16);
  static const Color textSecondary = Color(0xFF52635B);
  static const Color textMuted = Color(0xFF7B8C84);

  // Action & Button Colors
  static const Color darkButton = Color(0xFF13221B);
  static const Color darkButtonHover = Color(0xFF1F352B);

  // Macro Nutrient Accent Colors
  static const Color carbs = Color(0xFF0EA5E9); // Sky Blue accent
  static const Color protein = Color(0xFF10B981); // Emerald accent
  static const Color fat = Color(0xFFF59E0B); // Amber accent
  static const Color fiber = Color(0xFF8B5CF6); // Violet accent

  // Water Card Colors
  static const Color waterBlue = Color(0xFF0EA5E9);
  static const Color waterBg = Color(0xFFE0F2FE);

  // Special Banner / Daily Tip Colors
  static const Color bannerYellow = Color(0xFFFCD34D);
  static const Color tipGradientStart = Color(0xFFFFFBEB);
  static const Color tipGradientEnd = Color(0xFFECFDF5);
  static const Color darkTipGradientStart = Color(0xFF292519);
  static const Color darkTipGradientEnd = Color(0xFF0F2920);

  // Status & Utility Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  // Dark Mode Palette
  static const Color darkPrimary = Color(0xFF34D399);
  static const Color darkPrimaryContainer = Color(0xFF064E3B);
  static const Color darkBackground = Color(0xFF0B1210);
  static const Color darkSurface = Color(0xFF141F1B);
  static const Color darkSurfaceVariant = Color(0xFF1C2B25);
  static const Color darkCardBorder = Color(0xFF263830);
  static const Color darkTextPrimary = Color(0xFFF2F7F4);
  static const Color darkTextSecondary = Color(0xFF9FB2A9);
  static const Color darkTextMuted = Color(0xFF6E8279);
}

/// 4/8-px Abstandssystem.
class AppSpacing {
  AppSpacing._();

  static const double xxs = 4.0;
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 20.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
}

/// Einheitliche Radien-Skala (16–28 px für Karten & Floating-Elemente).
class AppRadius {
  AppRadius._();

  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 20.0;
  static const double xl = 24.0;
  static const double pill = 999.0;
}

/// Subtile, moderne Schatten für Light- & Dark-Mode.
class AppShadows {
  AppShadows._();

  static List<BoxShadow> softCard({required bool isDark}) {
    if (isDark) {
      return const [
        BoxShadow(
          color: Color(0x33000000),
          blurRadius: 16,
          offset: Offset(0, 6),
        ),
      ];
    }
    return const [
      BoxShadow(
        color: Color(0x0D0B2A1E),
        blurRadius: 20,
        offset: Offset(0, 6),
      ),
      BoxShadow(
        color: Color(0x05000000),
        blurRadius: 4,
        offset: Offset(0, 1),
      ),
    ];
  }

  static List<BoxShadow> floatingNav({required bool isDark}) {
    return [
      BoxShadow(
        color: isDark ? const Color(0x66000000) : const Color(0x1A0B2A1E),
        blurRadius: 28,
        offset: const Offset(0, 10),
      ),
    ];
  }
}
