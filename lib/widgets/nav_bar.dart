import 'package:flutter/material.dart';
import 'package:portafolio_ninosistemas/core/data/portfolio_data.dart';
import 'package:portafolio_ninosistemas/core/theme/app_colors.dart';

class NavBar extends StatelessWidget {
  const NavBar({
    super.key,
    required this.navItems,
    required this.onNavTap,
    required this.isDark,
    required this.onThemeToggle,
  });

  final List<NavItem> navItems;
  final void Function(int index) onNavTap;
  final bool isDark;
  final VoidCallback onThemeToggle;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 900;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 48,
        vertical: 16,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => onNavTap(0),
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: isMobile ? 20 : 24,
                  fontWeight: FontWeight.w800,
                ),
                children: [
                  const TextSpan(
                    text: 'nino',
                    style: TextStyle(color: AppColors.primary),
                  ),
                  TextSpan(
                    text: 'sistemas',
                    style: TextStyle(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          if (!isMobile)
            ...List.generate(navItems.length, (index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: TextButton(
                  onPressed: () => onNavTap(index),
                  child: Text(
                    navItems[index].label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              );
            }),
          if (isMobile)
            IconButton(
              onPressed: () => _showMobileMenu(context),
              icon: Icon(
                Icons.menu_rounded,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.textPrimary,
              ),
            ),
          IconButton(
            onPressed: onThemeToggle,
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  void _showMobileMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(navItems.length, (index) {
                return ListTile(
                  leading: Icon(_navIcon(index), color: AppColors.primary),
                  title: Text(navItems[index].label),
                  onTap: () {
                    Navigator.pop(context);
                    onNavTap(index);
                  },
                );
              }),
            ),
          ),
        );
      },
    );
  }

  IconData _navIcon(int index) {
    return switch (index) {
      0 => Icons.home_rounded,
      1 => Icons.design_services_rounded,
      2 => Icons.folder_special_rounded,
      3 => Icons.person_rounded,
      _ => Icons.mail_rounded,
    };
  }
}
