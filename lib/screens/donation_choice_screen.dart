import 'package:flutter/material.dart';

import '../core/strings/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/app_bottom_navigation_bar.dart';
import '../core/widgets/app_top_bar.dart';
import 'emergency_feed_screen.dart';
import 'hospitals_screen.dart';

class DonationChoiceScreen extends StatelessWidget {
  const DonationChoiceScreen({super.key});

  static const routeName = '/donation-choice';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.page,
      appBar: const AppTopBar(title: 'اختيار طريقة التبرع', showBack: true),
      bottomNavigationBar: const AppBottomNavigationBar(selectedTab: null),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text(
            AppStrings.t('تحب تتبرع إزاي؟'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.ink,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.t('اختار الحالات الطارئة أو التوجه إلى مستشفى وبنك دم.'),
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.inkMute, fontSize: 13),
          ),
          const SizedBox(height: 22),
          _ChoiceCard(
            icon: Icons.crisis_alert_rounded,
            color: AppColors.coral,
            title: AppStrings.t('الحالات الطارئة'),
            subtitle: AppStrings.t(
              'اعرض نداءات الدم الحالية واختر حالة للمساعدة.',
            ),
            onTap: () =>
                Navigator.of(context).pushNamed(EmergencyFeedScreen.routeName),
          ),
          const SizedBox(height: 14),
          _ChoiceCard(
            icon: Icons.local_hospital_outlined,
            color: AppColors.teal,
            title: AppStrings.t('إلى مستشفى أو بنك الدم'),
            subtitle: AppStrings.t(
              'اعرض المستشفيات ومواعيد بنوك الدم وأكد توجهك.',
            ),
            onTap: () =>
                Navigator.of(context).pushNamed(HospitalsScreen.routeName),
          ),
        ],
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(19),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: color, size: 27),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: AppColors.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: AppColors.inkMute,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_left_rounded, color: color),
            ],
          ),
        ),
      ),
    );
  }
}
