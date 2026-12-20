import 'package:flutter/material.dart';

import '../app_settings.dart';
import '../strings/app_strings.dart';
import '../theme/app_colors.dart';

/// البار الثابت اللي فوق: اللوجو + تبديل اللغة + الوضع الليلي.
///
/// في أي شاشة: `appBar: const AppTopBar(title: 'عنوان الشاشة')`.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({super.key, this.title, this.showBack = false, this.onBack});

  final String? title;
  final bool showBack;
  final VoidCallback? onBack;

  @override
  Size get preferredSize => const Size.fromHeight(57); // 56 للبار + 1 خط تحت

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: AppSettings.instance,
    builder: (context, _) {
      final settings = AppSettings.instance;
      AppColors.applyMode(settings.isDark);
      return _buildAppBar(context, settings);
    },
  );

  Widget _buildAppBar(BuildContext context, AppSettings settings) {
    return AppBar(
      backgroundColor: AppColors.panel,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      leading: showBack
          ? IconButton(
              tooltip: AppStrings.t('رجوع'),
              onPressed: onBack ?? () => Navigator.maybePop(context),
              icon: const Icon(Icons.chevron_right_rounded, size: 26),
            )
          : null,
      titleSpacing: showBack ? 0 : 14,
      title: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.teal,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.water_drop_outlined,
              size: 16,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  AppStrings.t('حياة'),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: AppColors.ink,
                  ),
                ),
                if (title != null)
                  Text(
                    AppStrings.t(title!),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10, color: AppColors.inkMute),
                  ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        _langPill(settings),
        IconButton(
          tooltip: settings.isDark ? 'Light mode' : 'Dark mode',
          onPressed: settings.toggleTheme,
          icon: Icon(
            settings.isDark
                ? Icons.wb_sunny_rounded
                : Icons.nightlight_round,
            size: 20,
          ),
        ),
        const SizedBox(width: 4),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.line),
      ),
    );
  }

  Widget _langPill(AppSettings settings) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: AppColors.subtle2,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _langButton(settings, 'en', 'EN'),
          _langButton(settings, 'ar', 'ع'),
        ],
      ),
    );
  }

  Widget _langButton(AppSettings settings, String code, String label) {
    final active = settings.locale.languageCode == code;
    return Semantics(
      button: true,
      selected: active,
      label: code == 'ar' ? 'العربية' : 'English',
      child: GestureDetector(
        onTap: () => settings.setLanguage(code),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: active ? AppColors.teal : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (active) ...[
                const Icon(Icons.check_rounded, size: 11, color: Colors.white),
                const SizedBox(width: 2),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: active ? Colors.white : AppColors.inkMute,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
