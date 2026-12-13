import 'package:flutter/material.dart';
import '../core/strings/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/app_bottom_navigation_bar.dart';
import '../core/widgets/app_toast.dart';
import '../core/widgets/app_top_bar.dart';
import '../models/hospital_model.dart';
import '../services/hospitals_data.dart';

class HospitalsScreen extends StatefulWidget {
  const HospitalsScreen({super.key});

  static const routeName = '/hospitals';

  @override
  State<HospitalsScreen> createState() => _HospitalsScreenState();
}

class _HospitalsScreenState extends State<HospitalsScreen> {

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  final Set<String> _confirmedHospitalIds = {};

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
    setState(() => _confirmedHospitalIds.add(hospital.id));
    AppToast.success(
      context,
      '${AppStrings.t('تم تأكيد التوجه للتبرع إلى')} ${hospital.name}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final hospitals = _filteredHospitals;

    return Scaffold(
        backgroundColor: AppColors.page,
        appBar: const AppTopBar(title: 'المستشفيات ومواعيد بنوك الدم'),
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
              child: hospitals.isEmpty
                  ? Center(
                      child: Tr(
                        'لا توجد مستشفيات مطابقة للبحث',
                        style: TextStyle(color: AppColors.inkMute, fontSize: 15),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 18),
                      itemCount: hospitals.length,
                      itemBuilder: (context, index) {
                        return _HospitalCard(
                          hospital: hospitals[index],
                          isConfirmed: _confirmedHospitalIds.contains(
                            hospitals[index].id,
                          ),
                          onConfirm: () => _confirmDonation(hospitals[index]),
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
  final VoidCallback onConfirm;

  const _HospitalCard({
    required this.hospital,
    required this.isConfirmed,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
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
                      hospital.name,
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
                            '${hospital.address}، ${hospital.city} (${hospital.distanceText})',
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
                  hospital.statusLabel,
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
                Icon(
                  Icons.access_time,
                  size: 17,
                  color: AppColors.teal,
                ),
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
                  hospital.workingHours,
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
              onPressed: isConfirmed ? null : onConfirm,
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
              child: Tr(
                isConfirmed ? 'تم تأكيد التوجه للتبرع' : 'تأكيد التوجه للتبرع',
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
