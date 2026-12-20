import 'package:flutter/material.dart';

import '../app_settings.dart';
import '../strings/app_strings.dart';
import '../theme/app_colors.dart';

enum AppBottomTab { home, emergencies, account }

class AppBottomNavigationBar extends StatelessWidget {
  const AppBottomNavigationBar({super.key, required this.selectedTab});

  final AppBottomTab? selectedTab;

  void _openTab(BuildContext context, AppBottomTab tab) {
    final route = switch (tab) {
      AppBottomTab.home => '/home',
      AppBottomTab.emergencies => '/emergency-feed',
      AppBottomTab.account => '/profile',
    };

    Navigator.of(context).pushNamedAndRemoveUntil(route, (_) => false);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: AppSettings.instance,
    builder: (context, _) {
      AppColors.applyMode(AppSettings.instance.isDark);
      return _buildNavigationBar(context);
    },
  );

  Widget _buildNavigationBar(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.panel,
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Row(
          children: [
            Expanded(
              child: _item(
                context,
                tab: AppBottomTab.home,
                label: 'الرئيسية',
                icon: Icons.home_outlined,
                activeIcon: Icons.home,
              ),
            ),
            Expanded(
              child: _item(
                context,
                tab: AppBottomTab.emergencies,
                label: 'الطوارئ',
                icon: Icons.notifications_none_outlined,
                activeIcon: Icons.notifications,
              ),
            ),
            Expanded(
              child: _item(
                context,
                tab: AppBottomTab.account,
                label: 'حساب',
                icon: Icons.person_outline,
                activeIcon: Icons.person,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(
    BuildContext context, {
    required AppBottomTab tab,
    required String label,
    required IconData icon,
    required IconData activeIcon,
  }) {
    final isSelected = selectedTab == tab;
    final color = isSelected ? AppColors.teal : AppColors.inkMute;

    return InkWell(
      onTap: () => _openTab(context, tab),
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 52,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(isSelected ? activeIcon : icon, color: color, size: 20),
            const SizedBox(height: 3),
            Text(
              AppStrings.t(label),
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
