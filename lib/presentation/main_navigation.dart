import 'dart:ui';
import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/l10n/app_strings.dart';
import 'heute/heute_screen.dart';
import 'tagebuch/tagebuch_screen.dart';
import 'fortschritt/fortschritt_screen.dart';
import 'entdecken/entdecken_screen.dart';
import 'profil/profil_screen.dart';

class MainNavigation extends StatefulWidget {
  final int initialTab;
  const MainNavigation({super.key, this.initialTab = 0});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTab;
  }

  final List<Widget> _screens = const [
    HeuteScreen(),
    TagebuchScreen(),
    FortschrittScreen(),
    EntdeckenScreen(),
    ProfilScreen(),
  ];

  static const _navItems = [
    (
      label: AppStrings.navHeute,
      icon: Icons.today_outlined,
      activeIcon: Icons.today_rounded,
    ),
    (
      label: AppStrings.navTagebuch,
      icon: Icons.menu_book_outlined,
      activeIcon: Icons.menu_book_rounded,
    ),
    (
      label: AppStrings.navFortschritt,
      icon: Icons.insights_outlined,
      activeIcon: Icons.insights_rounded,
    ),
    (
      label: AppStrings.navEntdecken,
      icon: Icons.explore_outlined,
      activeIcon: Icons.explore_rounded,
    ),
    (
      label: AppStrings.navProfil,
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final navBg = isDark
        ? AppColors.darkSurface.withValues(alpha: 0.84)
        : Colors.white.withValues(alpha: 0.86);
    final navBorder = isDark
        ? AppColors.darkCardBorder.withValues(alpha: 0.9)
        : AppColors.cardBorder.withValues(alpha: 0.9);
    final selectedColor = isDark ? AppColors.darkPrimary : AppColors.primary;
    final selectedPillBg = isDark
        ? AppColors.darkPrimaryContainer
        : AppColors.primaryLight;
    final unselectedColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;

    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          (bottomInset > 0 ? bottomInset : 12),
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                boxShadow: AppShadows.floatingNav(isDark: isDark),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: navBg,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: navBorder, width: 1),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: List.generate(_navItems.length, (index) {
                        final item = _navItems[index];
                        final isSelected = _currentIndex == index;
                        return Expanded(
                          child: Semantics(
                            button: true,
                            selected: isSelected,
                            label: item.label,
                            child: InkWell(
                              onTap: () {
                                if (_currentIndex != index) {
                                  setState(() => _currentIndex = index);
                                }
                              },
                              borderRadius: BorderRadius.circular(22),
                              child: AnimatedContainer(
                                duration: disableAnimations
                                    ? Duration.zero
                                    : const Duration(milliseconds: 220),
                                curve: Curves.easeOutCubic,
                                constraints: const BoxConstraints(minHeight: 50),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                  horizontal: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? selectedPillBg
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(22),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      isSelected ? item.activeIcon : item.icon,
                                      size: 22,
                                      color: isSelected
                                          ? selectedColor
                                          : unselectedColor,
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      item.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: isSelected
                                            ? selectedColor
                                            : unselectedColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
