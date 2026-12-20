import 'package:flutter/material.dart';

import '../core/strings/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/app_bottom_navigation_bar.dart';
import '../core/widgets/app_settings_builder.dart';
import '../core/widgets/app_top_bar.dart';
import '../models/emergency_request_model.dart';
import '../services/emergency_feed_service.dart';
import '../services/emergency_notification_read_service.dart';
import 'emergency_request_details_sheet.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  static const routeName = '/notifications';

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _readService = EmergencyNotificationReadService();
  final Set<String> _readIds = {};
  List<EmergencyRequestModel> _requests = const [];
  bool _ready = false;
  late final Stream<List<EmergencyRequestModel>> _requestsStream =
      EmergencyFeedService().watchActiveRequests();

  @override
  void initState() {
    super.initState();
    _loadReadIds();
  }

  Future<void> _loadReadIds() async {
    final ids = await _readService.loadReadIds();
    if (mounted) setState(() { _readIds.addAll(ids); _ready = true; });
  }

  @override
  void dispose() {
    _readService.markRead(_requests.map((request) => request.id));
    super.dispose();
  }

  Future<void> _markAllRead() async {
    final ids = _requests.map((request) => request.id).toList();
    await _readService.markRead(ids);
    if (mounted) setState(() => _readIds.addAll(ids));
  }

  Future<void> _openRequest(EmergencyRequestModel request) async {
    if (_readIds.add(request.id)) {
      setState(() {});
      await _readService.markRead([request.id]);
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.page,
      appBar: const AppTopBar(title: 'الإشعارات', showBack: true),
      bottomNavigationBar: const AppBottomNavigationBar(selectedTab: null),
      body: !_ready
          ? const Center(child: CircularProgressIndicator())
          : StreamBuilder<List<EmergencyRequestModel>>(
              stream: _requestsStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) return _message(Icons.error_outline, AppStrings.t('تعذر تحميل الإشعارات. تحقق من اتصال الإنترنت.'));
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                _requests = snapshot.data!;
                if (_requests.isEmpty) return _message(Icons.notifications_none_rounded, AppStrings.t('لا توجد استغاثات جديدة حاليًا.'));
                return Column(
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                        child: TextButton.icon(
                          onPressed: _requests.every((request) => _readIds.contains(request.id)) ? null : _markAllRead,
                          icon: const Icon(Icons.done_all_rounded),
                          label: Text(AppStrings.t('قراءة الكل')),
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16).copyWith(top: 4),
                        itemCount: _requests.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) => _notificationCard(_requests[index], !_readIds.contains(_requests[index].id)),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }

  Widget _message(IconData icon, String text) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 42, color: AppColors.inkMute),
        const SizedBox(height: 10),
        Text(text, textAlign: TextAlign.center, style: TextStyle(color: AppColors.inkMute, fontSize: 13)),
      ]),
    ),
  );

  Widget _notificationCard(EmergencyRequestModel request, bool unread) => Material(
    color: Colors.transparent,
    child: InkWell(
      borderRadius: BorderRadius.circular(17),
      onTap: () => _openRequest(request),
      child: Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: unread ? AppColors.coral.withValues(alpha: 0.45) : AppColors.line),
    ),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: 42, height: 42, decoration: BoxDecoration(color: AppColors.coralSoft, borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.crisis_alert_rounded, color: AppColors.coral)),
      const SizedBox(width: 11),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${AppStrings.t('استغاثة طارئة — فصيلة')}${request.bloodType}', style: TextStyle(color: AppColors.ink, fontSize: 13, fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        Text('${request.units} ${AppStrings.t('وحدة مطلوبة في')} ${request.hospitalName}', style: TextStyle(color: AppColors.inkSoft, fontSize: 12)),
        if (request.location.isNotEmpty) ...[
          const SizedBox(height: 3),
          Text(request.location, style: TextStyle(color: AppColors.inkMute, fontSize: 11.5)),
        ],
        if (request.notes?.trim().isNotEmpty == true) ...[
          const SizedBox(height: 6),
          Text(
            '${AppStrings.t('ملاحظات')}: ${request.notes}',
            style: TextStyle(color: AppColors.inkSoft, fontSize: 12),
          ),
        ],
        if (request.contactName?.isNotEmpty == true || request.contactPhone?.isNotEmpty == true) ...[
          const SizedBox(height: 8),
          if (request.contactName?.isNotEmpty == true) Text('${AppStrings.t('اسم مقدم النداء')}: ${request.contactName}', style: TextStyle(color: AppColors.ink, fontSize: 12, fontWeight: FontWeight.w600)),
          if (request.contactPhone?.isNotEmpty == true) Text('${AppStrings.t('رقم التواصل')}: ${request.contactPhone}', style: TextStyle(color: AppColors.inkSoft, fontSize: 12)),
        ],
      ])),
      const SizedBox(width: 5),
      if (unread) const Icon(Icons.fiber_new_rounded, color: AppColors.coral, size: 20),
    ]),
      ),
    ),
  );
}
