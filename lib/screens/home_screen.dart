import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/donor_model.dart';
import '../services/donor_service.dart';
import 'eligibility_screen.dart';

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
  static const _teal = Color(0xFF2A9D8F);
  static const _tealDark = Color(0xFF1E6B62);
  static const _tealLight = Color(0xFFE8F6F4);
  static const _coral = Color(0xFFE76F51);
  static const _coralLight = Color(0xFFFDF0ED);
  static const _peach = Color(0xFFF4A261);
  static const _navy = Color(0xFF264653);
  static const _offWhite = Color(0xFFF8F9FA);
  static const _line = Color(0xFFE2E8F0);
  static const _muted = Color(0xFF64748B);

  final _donorService = DonorService();
  late final Future<int> _donorsCount = _donorService.countAvailableDonors();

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
    _motion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
    _ping = CurvedAnimation(parent: _motion, curve: Curves.easeOut);
    _sirenBounce = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: -3.0).chain(CurveTween(curve: Curves.easeOut)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween(begin: -3.0, end: 0.0).chain(CurveTween(curve: Curves.easeIn)),
        weight: 45,
      ),
      TweenSequenceItem(tween: ConstantTween<double>(0), weight: 10),
    ]).animate(_motion);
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
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _offWhite,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              StreamBuilder<DonorModel?>(
                stream: uid == null
                    ? const Stream.empty()
                    : _donorService.watchDonor(uid),
                builder: (context, snap) => _header(snap.data),
              ),
              const SizedBox(height: 14),
              _alertTicker(),
              const SizedBox(height: 18),
              const Text(
                'ماذا تريد أن تفعل اليوم؟',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 10),
              _optionCard(
                badge: 'أنا متبرع',
                title: 'أرغب في التبرع بالدم',
                subtitle:
                    'افحص أهليتك المبدئية واعرض أقرب المستشفيات ومواعيد بنك الدم.',
                icon: Icons.volunteer_activism,
                accent: _teal,
                accentLight: _tealLight,
                hovered: _hoveredCard == 0,
                onHover: (value) => _setHover(0, value),
                onTap: () =>
                    Navigator.pushNamed(context, EligibilityScreen.routeName),
              ),
              const SizedBox(height: 12),
              _optionCard(
                badge: 'أنا مريض / مرافق',
                title: 'أحتاج إلى دم (طلب طوارئ)',
                subtitle:
                    'أرسل نداء طوارئ فوري ليصل لجميع المستشفيات وبنوك الدم القريبة.',
                icon: Icons.monitor_heart,
                accent: _coral,
                accentLight: _coralLight,
                hovered: _hoveredCard == 1,
                onHover: (value) => _setHover(1, value),
                onTap: () => _soon('/patient_request'),
              ),
              const SizedBox(height: 18),
              _statsCard(),
            ],
          ),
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الشاشة دي لسه تحت التطوير')),
      );
    }
  }

  String _initial(String text) => text.isEmpty ? '' : text.substring(0, 1);

  String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '؟';
    if (parts.length == 1) return _initial(parts.first);
    return '${_initial(parts[0])} ${_initial(parts[1])}';
  }

  Widget _header(DonorModel? donor) {
    final name = (donor?.name.isNotEmpty ?? false) ? donor!.name : 'صديق حياة';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _line),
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
                    color: _tealLight,
                    shape: BoxShape.circle,
                    border: Border.all(color: _teal.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    _initials(name),
                    style: const TextStyle(
                      color: _tealDark,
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
                      const Text(
                        'أهلاً بك 👋',
                        style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: _navy,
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

  Widget _bellButton() => Stack(
        clipBehavior: Clip.none,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _soon('/notifications'),
            onHover: (value) => setState(() => _bellHovered = value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: _bellHovered
                    ? const Color(0xFFE2E8F0)
                    : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.notifications_none,
                size: 20,
                color: _navy,
              ),
            ),
          ),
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
                          decoration: const BoxDecoration(
                            color: _coral,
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
                      color: _coral,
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

  Widget _alertTicker() => InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _soon('/notifications'),
        child: Ink(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(colors: [_peach, _coral]),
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
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'استغاثة عاجلة من مستشفى!',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFFEF9C3),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'مطلوب فصيلة O- بحالة حادّة بمستشفى السلام',
                      style: TextStyle(fontSize: 11, color: Colors.white),
                    ),
                  ],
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
  }) =>
      InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        onHover: onHover,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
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
                      child: Text(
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
                        color: hovered ? accent : _navy,
                      ),
                      child: Text(title),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: _muted,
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
          color: _navy,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'إحصائيات الشبكة اليوم',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'مباشر',
                  style: TextStyle(fontSize: 10, color: _teal),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: FutureBuilder<int>(
                    future: _donorsCount,
                    builder: (_, s) => _stat(
                      s.hasData ? '${s.data}' : '-',
                      'متبرع نشط',
                      _teal,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: _stat('48', 'مستشفى شريكة', _peach)),
                const SizedBox(width: 8),
                Expanded(child: _stat('890', 'حالة مُنقذة', _coral)),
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
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: Color(0xFFCBD5E1)),
            ),
          ],
        ),
      );
}
