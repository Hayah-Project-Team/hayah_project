import 'package:flutter/material.dart';

import 'app_toast.dart';

enum AppBottomTab { home, emergencies, account }

class AppBottomNavigationBar extends StatelessWidget {
  const AppBottomNavigationBar({super.key, required this.selectedTab});

  final AppBottomTab? selectedTab;

  static const _teal = Color(0xFF2A9D8F);
  static const _muted = Color(0xFF889695);
  static const _border = Color(0xFFE7ECEB);

  void _openTab(BuildContext context, AppBottomTab tab) {
    final route = switch (tab) {
      AppBottomTab.home => '/home',
      AppBottomTab.emergencies => '/emergency-feed',
      AppBottomTab.account => null,
    };

    if (route == null) {
      AppToast.info(context, 'صفحة الحساب لسه تحت التطوير');
      return;
    }

    Navigator.of(context).pushNamedAndRemoveUntil(route, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: _border)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Directionality(
          textDirection: TextDirection.rtl,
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
    final color = isSelected ? _teal : _muted;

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
              label,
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
