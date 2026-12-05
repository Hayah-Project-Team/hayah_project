import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/donor_model.dart';
import '../services/donor_service.dart';
import 'eligibility_screen.dart';

/// Screen 4: Home. Shows the main donor / patient options, alerts and stats.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const routeName = '/home';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _teal = Color(0xFF2A9D8F);
  static const _tealDark = Color(0xFF1E6B62);
  static const _tealLight = Color(0xFFE8F6F4);
  static const _coral = Color(0xFFE76F51);
  static const _ink = Color(0xFF153943);

  final _donorService = DonorService();
  late final Future<int> _donorsCount = _donorService.countAvailableDonors();

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  @override
  Widget build(BuildContext context) {
    final uid = _uid;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              StreamBuilder<DonorModel?>(
                stream: uid == null ? const Stream.empty() : _donorService.watchDonor(uid),
                builder: (context, snap) => _header(snap.data),
              ),
              const SizedBox(height: 16),
              _alertCard(),
              const SizedBox(height: 16),
              _actionCard(
                color: _teal,
                icon: Icons.volunteer_activism,
                title: 'أريد التبرع',
                subtitle: 'اعرف إذا كنت مؤهلاً للتبرع الآن',
                onTap: () =>
                    Navigator.pushNamed(context, EligibilityScreen.routeName),
              ),
              const SizedBox(height: 12),
              _actionCard(
                color: _coral,
                icon: Icons.bloodtype,
                title: 'أحتاج إلى دم (طلب طوارئ)',
                subtitle: 'أرسل نداء طوارئ فوري للمستشفيات وبنوك الدم',
                onTap: () => _soon('/patient_request'),
              ),
              const SizedBox(height: 16),
              _statsCard(),
              if (uid != null) ...[
                const SizedBox(height: 16),
                _availabilityTile(uid),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // Routes of other members' screens may not exist yet.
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

  Widget _header(DonorModel? donor) {
    final name = (donor?.name.isNotEmpty ?? false) ? donor!.name : 'صديق حياة';
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('أهلاً، $name',
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800, color: _ink)),
              const SizedBox(height: 4),
              const Text('كل قطرة تمنح أملًا جديداً',
                  style: TextStyle(color: Colors.black54)),
            ],
          ),
        ),
        if (donor != null && donor.bloodType.isNotEmpty)
          CircleAvatar(
            backgroundColor: _tealLight,
            child: Text(donor.bloodType,
                style: const TextStyle(
                    color: _tealDark, fontWeight: FontWeight.w800)),
          ),
      ],
    );
  }

  Widget _alertCard() => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1EB),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _coral.withValues(alpha: 0.4)),
        ),
        child: const Row(
          children: [
            Icon(Icons.notification_important, color: _coral),
            SizedBox(width: 10),
            Expanded(
              child: Text('استغاثة عاجلة: مطلوب فصيلة O- بمستشفى السلام',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      );

  Widget _actionCard({
    required Color color,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) =>
      InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(18)),
          child: Row(
            children: [
              Icon(icon, color: Colors.white, size: 32),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(subtitle,
                        style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

  Widget _statsCard() => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: _tealLight, borderRadius: BorderRadius.circular(16)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            FutureBuilder<int>(
              future: _donorsCount,
              builder: (_, s) => _stat(s.hasData ? '${s.data}' : '-', 'متبرع متاح'),
            ),
            _stat('48', 'مستشفى شريكة'),
            _stat('890', 'حالة مُنقذة'),
          ],
        ),
      );

  Widget _stat(String value, String label) => Column(
        children: [
          Text(value,
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w800, color: _tealDark)),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      );

  Widget _availabilityTile(String uid) => StreamBuilder<DonorModel?>(
        stream: _donorService.watchDonor(uid),
        builder: (context, snap) {
          final donor = snap.data;
          if (donor == null) return const SizedBox.shrink();
          return SwitchListTile(
            tileColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            activeThumbColor: _teal,
            title: const Text('متاح للتبرع'),
            value: donor.isAvailable,
            onChanged: (v) => _donorService.setAvailability(uid, v),
          );
        },
      );
}
