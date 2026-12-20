import 'dart:async';

import 'package:flutter/material.dart';

import '../core/widgets/app_bottom_navigation_bar.dart';
import '../core/widgets/app_settings_builder.dart';
import '../core/strings/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/app_toast.dart';
import '../core/widgets/app_top_bar.dart';
import '../models/emergency_request_model.dart';
import '../services/emergency_feed_service.dart';
import '../services/emergency_notification_read_service.dart';
import '../services/notification_service.dart';
import 'home_screen.dart';
import 'emergency_request_details_sheet.dart';

/// الشاشة 8: نداءات الطوارئ.
class EmergencyFeedScreen extends StatefulWidget {
  const EmergencyFeedScreen({super.key});

  static const routeName = '/emergency-feed';

  @override
  State<EmergencyFeedScreen> createState() => _EmergencyFeedScreenState();
}

class _EmergencyFeedScreenState extends State<EmergencyFeedScreen> {
  static const _bloodTypes = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

  final _service = EmergencyFeedService();
  final _readService = EmergencyNotificationReadService();
  StreamSubscription? _notifSub;
  String? _filter;
  late Stream<List<EmergencyRequestModel>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = _service.watchActiveRequests();
    _setupNotifications();
  }

  Future<void> _setupNotifications() async {
    final n = NotificationService.instance;
    await n.init();
    await n.subscribeToEmergencies();
    _notifSub = n.onForegroundMessage.listen((m) {
      if (!mounted) return;
      final title = m.notification?.title ?? AppStrings.t('نداء طوارئ جديد');
      final body = m.notification?.body ?? '';
      AppToast.info(context, title, description: body);
    });
  }

  void _setFilter(String? v) {
    setState(() {
      _filter = v;
      _stream = _service.watchActiveRequests(bloodType: v);
    });
  }

  @override
  void dispose() {
    _notifSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.page,
      bottomNavigationBar: const AppBottomNavigationBar(
        selectedTab: AppBottomTab.emergencies,
      ),
      appBar: AppTopBar(
        title: AppStrings.t('نداءات الطوارئ'),
        showBack: true,
        onBack: () => Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(HomeScreen.routeName, (_) => false),
      ),
      body: Column(
        children: [
          _buildFilters(),
          Expanded(
            child: StreamBuilder<List<EmergencyRequestModel>>(
              stream: _stream,
              builder: (context, snap) {
                if (snap.hasError) {
                  return _message(
                    Icons.lock_outline,
                    AppStrings.t(
                      'تعذر تحميل النداءات. تأكدي من صلاحيات القراءة والاتصال.',
                    ),
                  );
                }
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final items = snap.data!;
                if (items.isEmpty) {
                  return _message(
                    Icons.favorite_border,
                    AppStrings.t('لا توجد نداءات طوارئ حاليًا.'),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, i) => _card(items[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          _chip(AppStrings.t('الكل'), _filter == null, () => _setFilter(null)),
          for (final b in _bloodTypes)
            _chip(b, _filter == b, () => _setFilter(b)),
        ],
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(
        label: Tr(label),
        selected: selected,
        selectedColor: AppColors.teal,
        labelStyle: TextStyle(
          color: selected ? Colors.white : AppColors.ink,
          fontWeight: FontWeight.w700,
        ),
        onSelected: (_) => onTap(),
      ),
    );
  }

  Widget _message(IconData icon, String text) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: AppColors.inkMute),
            const SizedBox(height: 10),
            Tr(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.inkMute,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(EmergencyStatus s) {
    switch (s) {
      case EmergencyStatus.open:
        return AppStrings.t('مفتوح');
      case EmergencyStatus.inProgress:
        return AppStrings.t('جاري التنفيذ');
      case EmergencyStatus.fulfilled:
        return AppStrings.t('تم');
      case EmergencyStatus.cancelled:
        return AppStrings.t('ملغي');
    }
  }

  Future<void> _openRequestDetails(EmergencyRequestModel request) async {
    await _readService.markRead([request.id]);
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AppSettingsBuilder(
        builder: (_) => EmergencyRequestDetailsSheet(request: request),
      ),
    );
  }

  Widget _card(EmergencyRequestModel r) {
    final urgent = r.priority == 'urgent';
    return InkWell(
      borderRadius: BorderRadius.circular(19),
      onTap: () => _openRequestDetails(r),
      child: Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: urgent ? AppColors.coral : AppColors.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A153943),
            blurRadius: 9,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.tealSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Tr(
                  r.bloodType,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    color: AppColors.tealDeep,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Tr(
                  '${r.units} ${AppStrings.t('وحدة مطلوبة')}',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Tr(
                urgent
                    ? '${AppStrings.t('عاجل')} • ${_statusLabel(r.status)}'
                    : _statusLabel(r.status),
                style: TextStyle(
                  color: urgent ? AppColors.coral : AppColors.inkMute,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (r.hospitalName.isNotEmpty)
            _info(Icons.local_hospital_outlined, r.hospitalName),
          if (r.location.isNotEmpty) _info(Icons.place_outlined, r.location),
        ],
      ),
      ),
    );
  }

  Widget _info(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.inkMute),
          const SizedBox(width: 6),
          Expanded(
            child: Tr(
              text,
              style: TextStyle(
                color: AppColors.ink,
                fontSize: 12.5,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
