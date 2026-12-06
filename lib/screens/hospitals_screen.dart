import 'package:flutter/material.dart';
import '../models/hospital_model.dart';
import '../services/hospitals_data.dart';

class HospitalsScreen extends StatefulWidget {
  const HospitalsScreen({super.key});

  @override
  State<HospitalsScreen> createState() => _HospitalsScreenState();
}

class _HospitalsScreenState extends State<HospitalsScreen> {
  static const Color _primaryTeal = Color(0xFF2B8A78);
  static const Color _pageBg = Color(0xFFF6F8F9);
  static const Color _cardBg = Color(0xFFFFFFFF);
  static const Color _cardBorder = Color(0xFFE7ECEB);
  static const Color _titleColor = Color(0xFF1A2B2A);
  static const Color _subtitleColor = Color(0xFF7A8B8A);
  static const Color _hoursBoxBg = Color(0xFFF7F9FA);
  static const Color _badgeBg = Color(0xFFC9EED9);
  static const Color _badgeText = Color(0xFF1A6B43);

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int _selectedNavIndex = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<HospitalModel> get _filteredHospitals {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return hospitalsList;

    return hospitalsList.where((hospital) {
      final nameMatch = hospital.name.toLowerCase().contains(query);
      final cityMatch = hospital.city.toLowerCase().contains(query);
      final addressMatch = hospital.address.toLowerCase().contains(query);
      return nameMatch || cityMatch || addressMatch;
    }).toList();
  }

  void _confirmDonation(HospitalModel hospital) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: _primaryTeal,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        content: Text(
          'تم تأكيد التوجه للتبرع إلى ${hospital.name}',
          textDirection: TextDirection.rtl,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hospitals = _filteredHospitals;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _pageBg,
        appBar: AppBar(
          backgroundColor: _pageBg,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          title: const Text(
            'المستشفيات ومواعيد بنوك الدم',
            style: TextStyle(
              color: _titleColor,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          actions: [
            IconButton(
              onPressed: () {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                }
              },
              icon: const Icon(
                Icons.chevron_right,
                color: Color(0xFF4A5A59),
                size: 26,
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
              child: Container(
                decoration: BoxDecoration(
                  color: _cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _cardBorder),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _searchQuery = value),
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontSize: 14, color: _titleColor),
                  decoration: InputDecoration(
                    hintText: 'ابحث باسم المستشفى أو المنطقة...',
                    hintStyle: const TextStyle(
                      color: Color(0xFF9AA7A6),
                      fontSize: 13.5,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color(0xFF8B9998),
                      size: 22,
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            icon: const Icon(
                              Icons.close,
                              color: Color(0xFF8B9998),
                              size: 18,
                            ),
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: hospitals.isEmpty
                  ? const Center(
                      child: Text(
                        'لا توجد مستشفيات مطابقة للبحث',
                        style: TextStyle(color: _subtitleColor, fontSize: 15),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 18),
                      itemCount: hospitals.length,
                      itemBuilder: (context, index) {
                        return _HospitalCard(
                          hospital: hospitals[index],
                          onConfirm: () => _confirmDonation(hospitals[index]),
                        );
                      },
                    ),
            ),
          ],
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: _cardBg,
            border: Border(top: BorderSide(color: _cardBorder)),
          ),
          child: BottomNavigationBar(
            currentIndex: _selectedNavIndex,
            onTap: (index) => setState(() => _selectedNavIndex = index),
            backgroundColor: _cardBg,
            elevation: 0,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: _primaryTeal,
            unselectedItemColor: const Color(0xFF889695),
            selectedFontSize: 12,
            unselectedFontSize: 12,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'حساب',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.notifications_none_outlined),
                activeIcon: Icon(Icons.notifications),
                label: 'الطوارئ',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: 'الرئيسية',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HospitalCard extends StatelessWidget {
  final HospitalModel hospital;
  final VoidCallback onConfirm;

  const _HospitalCard({
    required this.hospital,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _HospitalsScreenState._cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _HospitalsScreenState._cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hospital.name,
                      style: const TextStyle(
                        color: _HospitalsScreenState._titleColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: _HospitalsScreenState._primaryTeal,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${hospital.address}، ${hospital.city} (${hospital.distanceText})',
                            style: const TextStyle(
                              color: _HospitalsScreenState._subtitleColor,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _HospitalsScreenState._badgeBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  hospital.statusLabel,
                  style: const TextStyle(
                    color: _HospitalsScreenState._badgeText,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: _HospitalsScreenState._hoursBoxBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.access_time,
                  size: 17,
                  color: _HospitalsScreenState._primaryTeal,
                ),
                const SizedBox(width: 6),
                const Text(
                  'مواعيد بنك الدم:',
                  style: TextStyle(
                    color: Color(0xFF4F605F),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  hospital.workingHours,
                  style: const TextStyle(
                    color: _HospitalsScreenState._titleColor,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 44,
            child: ElevatedButton(
              onPressed: onConfirm,
              style: ElevatedButton.styleFrom(
                backgroundColor: _HospitalsScreenState._primaryTeal,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'تأكيد التوجه للتبرع',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}