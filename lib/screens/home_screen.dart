import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/app_settings.dart';
import '../core/strings/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/app_toast.dart';
import '../core/widgets/app_top_bar.dart';
import '../core/widgets/app_bottom_navigation_bar.dart';
import '../models/emergency_request_model.dart';
import '../models/user_model.dart';
import '../services/emergency_feed_service.dart';
import '../services/user_service.dart';
import '../services/user_count_service.dart';
import '../services/emergency_notification_read_service.dart';
import 'eligibility_screen.dart';
import 'emergency_feed_screen.dart';
import 'notifications_screen.dart';
import 'patient_request_screen.dart';

/// Screen 4: Home. Main donor / patient options, urgent alert and network stats.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const routeName = '/home';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  // ألوان الديزاين

  final _userService = UserService();
  final _emergencyFeedService = EmergencyFeedService();
  late final Stream<List<EmergencyRequestModel>> _activeEmergencies =
      _emergencyFeedService.watchActiveRequests();
  late final Stream<int> _donorsCount = UserCountService().watchCount();
  final _notificationReadService = EmergencyNotificationReadService();
  Set<String> _readNotificationIds = {};

  // أنيميشن الديزاين: النقطة النابضة على زرار الإشعارات، وحركة سرينة الاستغاثة.
  late final AnimationController _motion;
  late final Animation<double> _ping;
  late final Animation<double> _sirenBounce;

  // الكارت اللي الماوس فوقه (hover) في نسخة الويب.
  int? _hoveredCard;
  bool _bellHovered = false;

  @override
  void initState() {
    super.initState();
    _loadReadNotifications();
    _motion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
    _ping = CurvedAnimation(parent: _motion, curve: Curves.easeOut);
    _sirenBounce = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.0,
          end: -3.0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: -3.0,
          end: 0.0,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 45,
      ),
      TweenSequenceItem(tween: ConstantTween<double>(0), weight: 10),
    ]).animate(_motion);
  }

  Future<void> _loadReadNotifications() async {
    final ids = await _notificationReadService.loadReadIds();
    if (mounted) setState(() => _readNotificationIds = ids);
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  void _setHover(int index, bool value) {
    if (value) {
      setState(() => _hoveredCard = index);
    } else if (_hoveredCard == index) {
      setState(() => _hoveredCard = null);
    }
  }

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  @override
  Widget build(BuildContext context) {
    final uid = _uid;
    return Scaffold(
      backgroundColor: AppColors.app,
      appBar: const AppTopBar(),
      bottomNavigationBar: const AppBottomNavigationBar(
        selectedTab: AppBottomTab.home,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            StreamBuilder<UserModel?>(
              stream: uid == null
                  ? const Stream.empty()
                  : _userService.watchUser(uid),
              builder: (context, snap) => _header(snap.data),
            ),
            const SizedBox(height: 14),
            _alertTicker(),
            const SizedBox(height: 18),
            Tr(
              'ماذا تريد أن تفعل اليوم؟',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 10),
            _optionCard(
              badge: 'أنا متبرع',
              title: 'أرغب في التبرع بالدم',
              subtitle:
                  'افحص أهليتك المبدئية واعرض أقرب المستشفيات ومواعيد بنك الدم.',
              icon: Icons.volunteer_activism,
              accent: AppColors.teal,
              accentLight: AppColors.tealSoft,
              hovered: _hoveredCard == 0,
              onHover: (value) => _setHover(0, value),
              onTap: () =>
                  Navigator.of(context).pushNamed(EligibilityScreen.routeName),
            ),
            const SizedBox(height: 12),
            _optionCard(
              badge: 'أنا مريض / مرافق',
              title: 'أحتاج إلى دم (طلب طوارئ)',
              subtitle:
                  'أرسل نداء طوارئ فوري ليصل لجميع المستشفيات وبنوك الدم القريبة.',
              icon: Icons.monitor_heart,
              accent: AppColors.coral,
              accentLight: AppColors.coralSoft,
              hovered: _hoveredCard == 1,
              onHover: (value) => _setHover(1, value),
              onTap: () => _soon(PatientRequestScreen.routeName),
            ),
            const SizedBox(height: 18),
            _statsCard(),
          ],
        ),
      ),
    );
  }

  // لو الشاشة المستهدفة لسه مش متعملة، بنعرض رسالة بدل ما التطبيق يقع.
  void _soon(String route) {
    try {
      Navigator.pushNamed(context, route);
    } catch (_) {
      if (!mounted) return;
      AppToast.info(context, AppStrings.t('الشاشة دي لسه تحت التطوير'));
    }
  }

  String _initial(String text) => text.isEmpty ? '' : text.substring(0, 1);

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '؟';
    if (parts.length == 1) return _initial(parts.first);
    return '${_initial(parts[0])} ${_initial(parts[1])}';
  }

  Widget _header(UserModel? profile) {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    final profileName = profile?.name.trim();
    final authName = firebaseUser?.displayName?.trim();
    final emailName = firebaseUser?.email?.split('@').first.trim();
    final name = profileName != null && profileName.isNotEmpty
        ? profileName
        : authName != null && authName.isNotEmpty
        ? authName
        : emailName != null && emailName.isNotEmpty
        ? emailName
        : 'مرحباً بك';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.tealSoft,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.teal.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Tr(
                    _initials(name),
                    style: TextStyle(
                      color: AppColors.tealDeep,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Tr(
                        'أهلاً بك 👋',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.inkMute,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Tr(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _bellButton(),
        ],
      ),
    );
  }

  Widget _bellButton() => StreamBuilder<List<EmergencyRequestModel>>(
    stream: _activeEmergencies,
    builder: (context, snapshot) {
      final hasNewEmergencies =
          snapshot.data?.any(
            (request) => !_readNotificationIds.contains(request.id),
          ) ??
          false;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () async {
              await Navigator.of(
                context,
              ).pushNamed(NotificationsScreen.routeName);
              await _loadReadNotifications();
            },
            onHover: (value) => setState(() => _bellHovered = value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: _bellHovered
                    ? const Color(0xFFE2E8F0)
                    : AppColors.subtle2,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.notifications_none,
                size: 20,
                color: AppColors.ink,
              ),
            ),
          ),
          if (hasNewEmergencies)
            Positioned(
              top: -1,
              right: -1,
              child: SizedBox(
                width: 10,
                height: 10,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // الحلقة النابضة زي animate-ping في الديزاين.
                    AnimatedBuilder(
                      animation: _ping,
                      builder: (_, _) => Opacity(
                        opacity: (1 - _ping.value).clamp(0.0, 1.0) * 0.7,
                        child: Transform.scale(
                          scale: 1 + _ping.value * 1.4,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: AppColors.coral,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppColors.coral,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );

  Widget _alertTicker() => InkWell(
    borderRadius: BorderRadius.circular(16),
    onTap: () => Navigator.of(context).pushNamed(EmergencyFeedScreen.routeName),
    child: Ink(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(colors: [AppColors.peach, AppColors.coral]),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33E76F51),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: AnimatedBuilder(
              animation: _sirenBounce,
              builder: (_, child) => Transform.translate(
                offset: Offset(0, _sirenBounce.value),
                child: child,
              ),
              child: const Icon(
                Icons.crisis_alert,
                size: 18,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: StreamBuilder<List<EmergencyRequestModel>>(
              stream: _emergencyFeedService.watchActiveRequests(),
              builder: (context, snapshot) {
                final requests = snapshot.data;
                final request = requests != null && requests.isNotEmpty
                    ? requests.first
                    : null;
                final alertTitle = request == null
                    ? AppStrings.t('استغاثة عاجلة من مستشفى!')
                    : '${AppStrings.t('استغاثة عاجلة من')} ${request.hospitalName}';
                final alertDetails = request == null
                    ? AppStrings.t('اضغط لعرض طلبات الطوارئ')
                    : AppSettings.instance.isArabic
                    ? 'مطلوب ${request.units} وحدة دم ${request.bloodType}${request.location.isEmpty ? '' : ' في ${request.location}'}'
                    : '${request.units} ${AppStrings.t(request.units == 1 ? 'وحدة' : 'وحدات')} of ${request.bloodType} blood ${AppStrings.t('مطلوب')}${request.location.isEmpty ? '' : ' ${AppStrings.t('في')} ${request.location}'}';
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      alertTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFFEF9C3),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      alertDetails,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: Colors.white),
                    ),
                  ],
                );
              },
            ),
          ),
          const Icon(Icons.chevron_left, size: 18, color: Colors.white),
        ],
      ),
    ),
  );

  Widget _optionCard({
    required String badge,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accent,
    required Color accentLight,
    required VoidCallback onTap,
    required bool hovered,
    required ValueChanged<bool> onHover,
  }) => InkWell(
    borderRadius: BorderRadius.circular(16),
    onTap: onTap,
    onHover: onHover,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hovered ? accent : accent.withValues(alpha: 0.4),
          width: 2,
        ),
        boxShadow: hovered
            ? const [
                BoxShadow(
                  color: Color(0x140F172A),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: accentLight,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Tr(
                    badge,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 150),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: hovered ? accent : AppColors.ink,
                  ),
                  child: Tr(title),
                ),
                const SizedBox(height: 4),
                Tr(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.inkMute,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accentLight,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, size: 24, color: accent),
          ),
        ],
      ),
    ),
  );

  Widget _statsCard() => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.navy,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Tr(
              'إحصائيات الشبكة اليوم',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            Tr('مباشر', style: TextStyle(fontSize: 10, color: AppColors.teal)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: StreamBuilder<int>(
                stream: _donorsCount,
                builder: (_, s) {
                  final value = s.hasError
                      ? Tooltip(
                          message: '${s.error}',
                          child: _stat('!', 'حساب مسجل', AppColors.coral),
                        )
                      : _stat(
                          s.hasData ? '${s.data}' : '…',
                          'حساب مسجل',
                          AppColors.teal,
                        );
                  return value;
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(child: _stat('30', 'مستشفى شريكة', AppColors.peach)),
            const SizedBox(width: 8),
            Expanded(child: _stat('890', 'حالة مُنقذة', AppColors.coral)),
          ],
        ),
      ],
    ),
  );

  Widget _stat(String value, String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      children: [
        Tr(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Tr(
          label,
          style: const TextStyle(fontSize: 10, color: Color(0xFFCBD5E1)),
        ),
      ],
    ),
  );
}
