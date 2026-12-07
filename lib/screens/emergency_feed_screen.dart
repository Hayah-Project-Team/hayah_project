import 'dart:async';

import 'package:flutter/material.dart';

import '../core/widgets/app_bottom_navigation_bar.dart';
import '../core/widgets/app_toast.dart';
import '../models/emergency_request_model.dart';
import '../services/emergency_feed_service.dart';
import '../services/notification_service.dart';
import 'home_screen.dart';

/// الشاشة 8: نداءات الطوارئ.
class EmergencyFeedScreen extends StatefulWidget {
  const EmergencyFeedScreen({super.key});

  static const routeName = '/emergency-feed';

  @override
  State<EmergencyFeedScreen> createState() => _EmergencyFeedScreenState();
}

class _EmergencyFeedScreenState extends State<EmergencyFeedScreen> {
  static const _teal = Color(0xFF119B8D);
  static const _darkTeal = Color(0xFF087F72);
  static const _coral = Color(0xFFE76F51);
  static const _ink = Color(0xFF153943);
  static const _muted = Color(0xFF71818A);
  static const _line = Color(0xFFDDE8EE);
  static const _bloodTypes = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

  final _service = EmergencyFeedService();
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
      final title = m.notification?.title ?? 'نداء طوارئ جديد';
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
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F9FB),
        bottomNavigationBar: const AppBottomNavigationBar(
          selectedTab: AppBottomTab.emergencies,
        ),
        appBar: AppBar(
          backgroundColor: const Color(0xFFF7F9FB),
          foregroundColor: _ink,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            tooltip: 'رجوع',
            onPressed: () {
              final navigator = Navigator.of(context);
              if (navigator.canPop()) {
                navigator.pop();
              } else {
                navigator.pushNamedAndRemoveUntil(
                  HomeScreen.routeName,
                  (_) => false,
                );
              }
            },
            icon: const Icon(Icons.chevron_right_rounded, size: 27),
          ),
          title: const Text(
            'نداءات الطوارئ',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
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
                      'تعذر تحميل النداءات. تأكدي من صلاحيات القراءة والاتصال.',
                    );
                  }
                  if (!snap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final items = snap.data!;
                  if (items.isEmpty) {
                    return _message(
                      Icons.favorite_border,
                      'لا توجد نداءات طوارئ حاليًا.',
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
          _chip('الكل', _filter == null, () => _setFilter(null)),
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
        label: Text(label),
        selected: selected,
        selectedColor: _teal,
        labelStyle: TextStyle(
          color: selected ? Colors.white : _ink,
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
            Icon(icon, size: 40, color: _muted),
            const SizedBox(height: 10),
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _muted, fontSize: 13, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(EmergencyStatus s) {
    switch (s) {
      case EmergencyStatus.open:
        return 'مفتوح';
      case EmergencyStatus.inProgress:
        return 'جاري التنفيذ';
      case EmergencyStatus.fulfilled:
        return 'تم';
      case EmergencyStatus.cancelled:
        return 'ملغي';
    }
  }

  Widget _card(EmergencyRequestModel r) {
    final urgent = r.priority == 'urgent';
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: urgent ? _coral : _line),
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
                  color: const Color(0xFFEAF7F5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  r.bloodType,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    color: _darkTeal,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${r.units} وحدة مطلوبة',
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                urgent
                    ? 'عاجل • ${_statusLabel(r.status)}'
                    : _statusLabel(r.status),
                style: TextStyle(
                  color: urgent ? _coral : _muted,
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
          if (r.contactPhone != null && r.contactPhone!.isNotEmpty)
            _info(Icons.phone_outlined, r.contactPhone!),
          if (r.notes != null && r.notes!.isNotEmpty)
            _info(Icons.notes_outlined, r.notes!),
        ],
      ),
    );
  }

  Widget _info(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: _muted),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: _ink, fontSize: 12.5, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
