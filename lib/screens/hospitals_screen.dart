import 'dart:async';

import 'package:flutter/material.dart';
import '../core/strings/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/app_bottom_navigation_bar.dart';
import '../core/widgets/app_toast.dart';
import '../core/widgets/app_top_bar.dart';
import '../models/hospital_model.dart';
import '../models/hospital_booking_model.dart';
import '../services/hospital_booking_service.dart';
import '../services/hospitals_data.dart';

class HospitalsScreen extends StatefulWidget {
  const HospitalsScreen({super.key});

  static const routeName = '/hospitals';

  @override
  State<HospitalsScreen> createState() => _HospitalsScreenState();
}

class _HospitalsScreenState extends State<HospitalsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final _bookingService = HospitalBookingService();
  late final Stream<List<HospitalBookingModel>> _bookingsStream;
  Timer? _expiryTimer;
  String _searchQuery = '';
  final Set<String> _busyHospitalIds = {};

  @override
  void initState() {
    super.initState();
    _bookingsStream = _bookingService.watchMyBookings();
    _expiryTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _expiryTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  List<HospitalModel> get _filteredHospitals {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return hospitalsList;

    return hospitalsList.where((hospital) {
      final nameMatch = hospital.name.toLowerCase().contains(query) ||
          AppStrings.t(hospital.name).toLowerCase().contains(query);
      final cityMatch = hospital.city.toLowerCase().contains(query) ||
          AppStrings.t(hospital.city).toLowerCase().contains(query);
      final addressMatch = hospital.address.toLowerCase().contains(query) ||
          AppStrings.t(hospital.address).toLowerCase().contains(query);
      return nameMatch || cityMatch || addressMatch;
    }).toList();
  }

  Future<void> _confirmDonation(HospitalModel hospital) async {
    if (!_busyHospitalIds.add(hospital.id)) return;
    setState(() {});
    try {
      final expiry = await _bookingService.bookHospital(hospital);
      if (!mounted) return;
      if (expiry != null) {
        AppToast.info(
          context,
          AppStrings.t('الحجز ما زال ساريًا'),
          description:
              '${AppStrings.t('يمكنك إعادة التأكيد بعد')} ${_formatExpiry(expiry)}',
        );
      } else {
        AppToast.success(
          context,
          '${AppStrings.t('تم تأكيد التوجه للتبرع إلى')} ${AppStrings.t(hospital.name)}',
          description: AppStrings.t('يظل التأكيد ساريًا لمدة يومين'),
        );
      }
    } catch (error) {
      if (mounted) {
        AppToast.error(
          context,
          AppStrings.t('تعذر تأكيد التوجه'),
          description: '$error',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busyHospitalIds.remove(hospital.id));
      }
    }
  }

  String _formatExpiry(DateTime date) {
    final local = date.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '${local.day}/${local.month} $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final hospitals = _filteredHospitals;

    return Scaffold(
      backgroundColor: AppColors.page,
      appBar: const AppTopBar(
        title: 'المستشفيات ومواعيد بنوك الدم',
        showBack: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.line),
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
                textAlign: TextAlign.start,
                style: TextStyle(fontSize: 14, color: AppColors.ink),
                decoration: InputDecoration(
                  hintText: AppStrings.t('ابحث باسم المستشفى أو المنطقة...'),
                  hintStyle: TextStyle(
                    color: AppColors.inkMute,
                    fontSize: 13.5,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: AppColors.inkMute,
                    size: 22,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                          icon: Icon(
                            Icons.close,
                            color: AppColors.inkMute,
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
            child: StreamBuilder<List<HospitalBookingModel>>(
              stream: _bookingsStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Tr(
                      'تعذر تحميل حجوزاتك. تحقق من اتصال الإنترنت.',
                      style: TextStyle(color: AppColors.inkMute),
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final activeIds = snapshot.data!
                    .where((booking) => booking.isActive)
                    .map((booking) => booking.hospitalId)
                    .toSet();
                if (hospitals.isEmpty) {
                  return Center(
                    child: Tr(
                      'لا توجد مستشفيات مطابقة للبحث',
                      style: TextStyle(color: AppColors.inkMute, fontSize: 15),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 18),
                  itemCount: hospitals.length,
                  itemBuilder: (context, index) {
                    final hospital = hospitals[index];
                    return _HospitalCard(
                      hospital: hospital,
                      isConfirmed: activeIds.contains(hospital.id),
                      isBusy: _busyHospitalIds.contains(hospital.id),
                      onConfirm: () => _confirmDonation(hospital),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNavigationBar(selectedTab: null),
    );
  }
}

class _HospitalCard extends StatelessWidget {
  final HospitalModel hospital;
  final bool isConfirmed;
  final bool isBusy;
  final VoidCallback onConfirm;

  const _HospitalCard({
    required this.hospital,
    required this.isConfirmed,
    required this.isBusy,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final hospitalName = AppStrings.t(hospital.name);
    final hospitalAddress = AppStrings.t(hospital.address);
    final hospitalCity = AppStrings.t(hospital.city);
    final distance = AppStrings.t(hospital.distanceText);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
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
                      hospitalName,
                      style: TextStyle(
                        color: AppColors.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: AppColors.teal,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            AppStrings.isEnglish
                                ? '$hospitalAddress, $hospitalCity ($distance)'
                                : '$hospitalAddress، $hospitalCity ($distance)',
                            style: TextStyle(
                              color: AppColors.inkMute,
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.tealSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  AppStrings.t(hospital.statusLabel),
                  style: TextStyle(
                    color: AppColors.tealDeep,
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
              color: AppColors.subtle,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.access_time, size: 17, color: AppColors.teal),
                const SizedBox(width: 6),
                Tr(
                  'مواعيد بنك الدم:',
                  style: TextStyle(
                    color: AppColors.inkSoft,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  AppStrings.t(hospital.workingHours),
                  style: TextStyle(
                    color: AppColors.ink,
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
              onPressed: isConfirmed || isBusy ? null : onConfirm,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.teal,
                disabledBackgroundColor: AppColors.subtle2,
                foregroundColor: Colors.white,
                disabledForegroundColor: AppColors.inkMute,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: isBusy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.teal,
                      ),
                    )
                  : Tr(
                      isConfirmed
                          ? 'تم تأكيد التوجه للتبرع'
                          : 'تأكيد التوجه للتبرع',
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
