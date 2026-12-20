import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hayah_project/core/theme/app_colors.dart';
import 'package:hayah_project/core/strings/app_strings.dart';
import 'package:hayah_project/core/widgets/app_bottom_navigation_bar.dart';
import 'package:hayah_project/core/widgets/app_settings_builder.dart';
import 'package:hayah_project/core/widgets/app_top_bar.dart';
import 'package:hayah_project/core/widgets/app_toast.dart';
import 'package:hayah_project/models/blood_request_model.dart';
import 'package:hayah_project/models/hospital_model.dart';
import 'package:hayah_project/services/blood_request_service.dart';
import 'package:hayah_project/services/hospitals_data.dart';

class PatientRequestScreen extends StatefulWidget {
  static const routeName = '/patient_request';

  final BloodRequestService? requestService;
  final String? requesterId;

  const PatientRequestScreen({
    super.key,
    this.requestService,
    this.requesterId,
  });

  @override
  State<PatientRequestScreen> createState() => _PatientRequestScreenState();
}

class _PatientRequestScreenState extends State<PatientRequestScreen> {
  static const _otherHospital = HospitalModel(
    id: 'other',
    name: 'أخرى',
    city: '',
    address: '',
    phone: '',
    distanceText: '',
    workingHours: '',
    statusLabel: '',
  );

  final _formKey = GlobalKey<FormState>();

  final _patientNameController = TextEditingController();
  final _cityController = TextEditingController();
  final _contactPhoneController = TextEditingController();
  final _unitsController = TextEditingController(text: '1');
  final _notesController = TextEditingController();

  late final BloodRequestService _requestService;

  static const List<String> _bloodTypes = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  static const List<String> _urgencyLevels = ['critical', 'urgent', 'normal'];

  String _selectedBloodType = 'O+';
  String _selectedUrgency = 'urgent';
  HospitalModel? _selectedHospital;
  bool _isSubmitting = false;
  bool _shareContact = false;

  @override
  void initState() {
    super.initState();
    _requestService = widget.requestService ?? BloodRequestService();
  }

  @override
  void dispose() {
    _patientNameController.dispose();
    _cityController.dispose();
    _contactPhoneController.dispose();
    _unitsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _urgencyLabel(String level) {
    switch (level) {
      case 'critical':
        return AppStrings.t('حرج جداً');
      case 'urgent':
        return AppStrings.t('عاجل');
      default:
        return AppStrings.t('عادي');
    }
  }

  void _onFacilitySelected(HospitalModel? hospital) {
    setState(() {
      _selectedHospital = hospital;
      if (hospital != null) {
        _cityController.text = hospital.city;
      }
    });
  }

  Future<void> _submitRequest() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final requesterId =
        widget.requesterId ?? FirebaseAuth.instance.currentUser?.uid;
    if (requesterId == null) {
      AppToast.warning(context, 'سجّل الدخول أولاً لإرسال طلب الدم');
      return;
    }

    final units = int.tryParse(_unitsController.text.trim()) ?? 1;

    setState(() => _isSubmitting = true);

    try {
      final request = BloodRequestModel(
        id: '',
        patientName: _patientNameController.text.trim(),
        bloodType: _selectedBloodType,
        unitsNeeded: units < 1 ? 1 : units,
        hospitalName: _selectedHospital!.name,
        city: _cityController.text.trim(),
        urgencyLevel: _selectedUrgency,
        status: 'pending',
        contactPhone: _contactPhoneController.text.trim(),
        shareContact: _shareContact,
        requesterId: requesterId,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        createdAt: DateTime.now(),
      );

      await _requestService.createBloodRequest(request);

      if (!mounted) return;
      AppToast.success(context, 'تم إرسال طلب الدم بنجاح');
      Navigator.of(context).maybePop();
    } catch (e) {
      if (!mounted) return;
      AppToast.error(context, 'تعذر إرسال الطلب', description: '$e');
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppSettingsBuilder(
      builder: (context) {
        if (_selectedHospital != null && _selectedHospital!.id != 'other') {
          _cityController.text = AppStrings.t(_selectedHospital!.city);
        }
        return Directionality(
          textDirection: AppStrings.isEnglish
              ? TextDirection.ltr
              : TextDirection.rtl,
          child: Scaffold(
            backgroundColor: AppColors.softBackground,
            appBar: const AppTopBar(title: 'طلب تبرع بالدم', showBack: true),
            bottomNavigationBar: const AppBottomNavigationBar(
              selectedTab: null,
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.lightTeal,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.bloodtype_rounded,
                              color: AppColors.coralAccent,
                              size: 28,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                AppStrings.t(
                                  'أدخل بيانات الحالة بدقة ليتمكن المتبرعون القريبون من الوصول والاستجابة سريعاً.',
                                ),
                                style: TextStyle(
                                  color: AppColors.textDark,
                                  fontSize: 13.5,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      _SectionCard(
                        title: AppStrings.t('بيانات المريض وفصيلة الدم'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              controller: _patientNameController,
                              style: TextStyle(color: AppColors.textDark),
                              decoration: InputDecoration(
                                labelText: AppStrings.t('اسم المريض'),
                                prefixIcon: Icon(
                                  Icons.person_outline,
                                  color: AppColors.primaryTeal,
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return AppStrings.t('يرجى إدخال اسم المريض');
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            Text(
                              AppStrings.t('فصيلة الدم المطلوبة'),
                              style: TextStyle(
                                color: AppColors.textDark,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _bloodTypes.map((type) {
                                final isSelected = _selectedBloodType == type;
                                return ChoiceChip(
                                  label: Text(
                                    type,
                                    style: TextStyle(
                                      color: isSelected
                                          ? AppColors.cardSurface
                                          : AppColors.textDark,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  selected: isSelected,
                                  selectedColor: AppColors.primaryTeal,
                                  backgroundColor: AppColors.cardSurface,
                                  side: BorderSide(
                                    color: isSelected
                                        ? AppColors.primaryTeal
                                        : AppColors.lightTeal,
                                  ),
                                  onSelected: (_) {
                                    setState(() => _selectedBloodType = type);
                                  },
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _unitsController,
                              keyboardType: TextInputType.number,
                              style: TextStyle(color: AppColors.textDark),
                              decoration: InputDecoration(
                                labelText: AppStrings.t('عدد الوحدات المطلوبة'),
                                prefixIcon: Icon(
                                  Icons.water_drop_outlined,
                                  color: AppColors.coralAccent,
                                ),
                              ),
                              validator: (value) {
                                final parsed = int.tryParse(
                                  (value ?? '').trim(),
                                );
                                if (parsed == null || parsed < 1) {
                                  return AppStrings.t(
                                    'أدخل عدداً صحيحاً أكبر من صفر',
                                  );
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            Text(
                              AppStrings.t('درجة الاستعجال'),
                              style: TextStyle(
                                color: AppColors.textDark,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _urgencyLevels.map((level) {
                                final isSelected = _selectedUrgency == level;
                                final activeColor = level == 'critical'
                                    ? AppColors.coralAccent
                                    : AppColors.primaryTeal;
                                return ChoiceChip(
                                  label: Text(
                                    _urgencyLabel(level),
                                    style: TextStyle(
                                      color: isSelected
                                          ? AppColors.cardSurface
                                          : AppColors.textDark,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  selected: isSelected,
                                  selectedColor: activeColor,
                                  backgroundColor: AppColors.cardSurface,
                                  side: BorderSide(
                                    color: isSelected
                                        ? activeColor
                                        : AppColors.lightTeal,
                                  ),
                                  onSelected: (_) {
                                    setState(() => _selectedUrgency = level);
                                  },
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _SectionCard(
                        title: AppStrings.t('الموقع والتواصل'),
                        child: Column(
                          children: [
                            DropdownButtonFormField<HospitalModel>(
                              initialValue: _selectedHospital,
                              isExpanded: true,
                              dropdownColor: AppColors.cardSurface,
                              style: TextStyle(color: AppColors.textDark),
                              decoration: InputDecoration(
                                labelText: AppStrings.t(
                                  'اختيار مستشفى أو بنك دم',
                                ),
                                prefixIcon: Icon(
                                  Icons.apartment_outlined,
                                  color: AppColors.primaryTeal,
                                ),
                              ),
                              items: [...hospitalsList, _otherHospital]
                                  .map(
                                    (
                                      hospital,
                                    ) => DropdownMenuItem<HospitalModel>(
                                      value: hospital,
                                      child: Text(
                                        '${AppStrings.t(hospital.name)} (${AppStrings.t(hospital.city)})',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: _onFacilitySelected,
                              validator: (value) => value == null
                                  ? AppStrings.t(
                                      'يرجى اختيار مستشفى أو بنك دم من القائمة',
                                    )
                                  : null,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _cityController,
                              readOnly: _selectedHospital?.id != 'other',
                              style: TextStyle(color: AppColors.textDark),
                              decoration: InputDecoration(
                                labelText: AppStrings.t('المدينة / المنطقة'),
                                prefixIcon: Icon(
                                  Icons.location_on_outlined,
                                  color: AppColors.primaryTeal,
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return AppStrings.t(
                                    'يرجى إدخال المدينة أو المنطقة',
                                  );
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _contactPhoneController,
                              keyboardType: TextInputType.phone,
                              style: TextStyle(color: AppColors.textDark),
                              decoration: InputDecoration(
                                labelText: AppStrings.t('رقم هاتف للتواصل'),
                                prefixIcon: Icon(
                                  Icons.phone_outlined,
                                  color: AppColors.primaryTeal,
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().length < 8) {
                                  return AppStrings.t(
                                    'يرجى إدخال رقم هاتف صحيح',
                                  );
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 4),
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              value: _shareContact,
                              activeColor: AppColors.primaryTeal,
                              onChanged: (value) => setState(
                                () => _shareContact = value ?? false,
                              ),
                              title: Text(
                                AppStrings.t(
                                  'أوافق على إظهار الاسم ورقم الهاتف للمتبرعين لمتابعة النداء',
                                ),
                              ),
                              controlAffinity: ListTileControlAffinity.leading,
                              dense: true,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _notesController,
                              maxLines: 3,
                              style: TextStyle(color: AppColors.textDark),
                              decoration: InputDecoration(
                                labelText: AppStrings.t(
                                  'ملاحظات إضافية (اختياري)',
                                ),
                                alignLabelWithHint: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _isSubmitting ? null : _submitRequest,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _selectedUrgency == 'critical'
                                ? AppColors.coralAccent
                                : AppColors.primaryTeal,
                            foregroundColor: AppColors.cardSurface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: _isSubmitting
                              ? SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.4,
                                    color: AppColors.cardSurface,
                                  ),
                                )
                              : Text(
                                  AppStrings.t('إرسال طلب الدم'),
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightTeal),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.t(title),
            style: TextStyle(
              color: AppColors.textDark,
              fontSize: 15.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AppStrings.t('تأكد من مراجعة الحقول قبل الإرسال'),
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}
