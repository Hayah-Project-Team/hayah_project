import 'package:flutter/material.dart';
import 'package:hayah_project/core/theme/app_colors.dart';
import 'package:hayah_project/models/blood_request_model.dart';
import 'package:hayah_project/services/blood_request_service.dart';

class _FacilityOption {
  final String name;
  final String city;

  const _FacilityOption({
    required this.name,
    required this.city,
  });
}

class PatientRequestScreen extends StatefulWidget {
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
  final _formKey = GlobalKey<FormState>();

  final _patientNameController = TextEditingController();
  final _hospitalNameController = TextEditingController();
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

  static const List<String> _urgencyLevels = [
    'critical',
    'urgent',
    'normal',
  ];

  static const List<_FacilityOption> _facilities = [
    _FacilityOption(name: 'مستشفى سموحة الجامعي', city: 'الإسكندرية'),
    _FacilityOption(name: 'مستشفى الشاطبي الجامعي', city: 'الإسكندرية'),
    _FacilityOption(name: 'بنك الدم الإقليمي بالإسكندرية', city: 'الإسكندرية'),
    _FacilityOption(name: 'مستشفى قصر العيني', city: 'القاهرة'),
    _FacilityOption(name: 'بنك الدم القومي', city: 'الجيزة'),
  ];

  String _selectedBloodType = 'O+';
  String _selectedUrgency = 'urgent';
  String? _selectedFacilityName;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _requestService = widget.requestService ?? BloodRequestService();
  }

  @override
  void dispose() {
    _patientNameController.dispose();
    _hospitalNameController.dispose();
    _cityController.dispose();
    _contactPhoneController.dispose();
    _unitsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _urgencyLabel(String level) {
    switch (level) {
      case 'critical':
        return 'حرج جداً';
      case 'urgent':
        return 'عاجل';
      default:
        return 'عادي';
    }
  }

  void _onFacilitySelected(_FacilityOption? option) {
    setState(() {
      _selectedFacilityName = option?.name;
      if (option != null) {
        _hospitalNameController.text = option.name;
        if (option.city.isNotEmpty) {
          _cityController.text = option.city;
        }
      }
    });
  }

  Future<void> _submitRequest() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final units = int.tryParse(_unitsController.text.trim()) ?? 1;

    setState(() => _isSubmitting = true);

    try {
      final request = BloodRequestModel(
        id: '',
        patientName: _patientNameController.text.trim(),
        bloodType: _selectedBloodType,
        unitsNeeded: units < 1 ? 1 : units,
        hospitalName: _hospitalNameController.text.trim(),
        city: _cityController.text.trim(),
        urgencyLevel: _selectedUrgency,
        status: 'pending',
        contactPhone: _contactPhoneController.text.trim(),
        requesterId: widget.requesterId,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        createdAt: DateTime.now(),
      );

      await _requestService.createBloodRequest(request);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم إرسال طلب الدم بنجاح'),
          backgroundColor: AppColors.primaryTeal,
        ),
      );
      Navigator.of(context).maybePop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تعذر إرسال الطلب: $e'),
          backgroundColor: AppColors.coralAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.softBackground,
        appBar: AppBar(
          backgroundColor: AppColors.softBackground,
          foregroundColor: AppColors.textDark,
          elevation: 0,
          title: const Text(
            'طلب تبرع بالدم',
            style: TextStyle(
              color: AppColors.textDark,
              fontWeight: FontWeight.bold,
            ),
          ),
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
                    child: const Row(
                      children: [
                        Icon(
                          Icons.bloodtype_rounded,
                          color: AppColors.coralAccent,
                          size: 28,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'أدخل بيانات الحالة بدقة ليتمكن المتبرعون القريبون من الوصول والاستجابة سريعاً.',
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
                    title: 'بيانات المريض وفصيلة الدم',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _patientNameController,
                          style: const TextStyle(color: AppColors.textDark),
                          decoration: const InputDecoration(
                            labelText: 'اسم المريض',
                            prefixIcon: Icon(
                              Icons.person_outline,
                              color: AppColors.primaryTeal,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'يرجى إدخال اسم المريض';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'فصيلة الدم المطلوبة',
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
                          style: const TextStyle(color: AppColors.textDark),
                          decoration: const InputDecoration(
                            labelText: 'عدد الوحدات المطلوبة',
                            prefixIcon: Icon(
                              Icons.water_drop_outlined,
                              color: AppColors.coralAccent,
                            ),
                          ),
                          validator: (value) {
                            final parsed = int.tryParse((value ?? '').trim());
                            if (parsed == null || parsed < 1) {
                              return 'أدخل عدداً صحيحاً أكبر من صفر';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'درجة الاستعجال',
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
                    title: 'الموقع والتواصل',
                    child: Column(
                      children: [
                        DropdownButtonFormField<_FacilityOption>(
                          initialValue: _facilities
                              .where((f) => f.name == _selectedFacilityName)
                              .firstOrNull,
                          isExpanded: true,
                          dropdownColor: AppColors.cardSurface,
                          style: const TextStyle(color: AppColors.textDark),
                          decoration: const InputDecoration(
                            labelText: 'اختيار مستشفى أو بنك دم (اختياري)',
                            prefixIcon: Icon(
                              Icons.apartment_outlined,
                              color: AppColors.primaryTeal,
                            ),
                          ),
                          items: _facilities
                              .map(
                                (facility) => DropdownMenuItem<_FacilityOption>(
                                  value: facility,
                                  child: Text(
                                    '${facility.name} (${facility.city})',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: _onFacilitySelected,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _hospitalNameController,
                          style: const TextStyle(color: AppColors.textDark),
                          onChanged: (value) {
                            if (_selectedFacilityName != null &&
                                value.trim() != _selectedFacilityName) {
                              setState(() => _selectedFacilityName = null);
                            }
                          },
                          decoration: const InputDecoration(
                            labelText: 'اسم المستشفى أو المركز الطبي',
                            prefixIcon: Icon(
                              Icons.local_hospital_outlined,
                              color: AppColors.primaryTeal,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'يرجى إدخال اسم المستشفى';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _cityController,
                          style: const TextStyle(color: AppColors.textDark),
                          decoration: const InputDecoration(
                            labelText: 'المدينة / المنطقة',
                            prefixIcon: Icon(
                              Icons.location_on_outlined,
                              color: AppColors.primaryTeal,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'يرجى إدخال المدينة أو المنطقة';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _contactPhoneController,
                          keyboardType: TextInputType.phone,
                          style: const TextStyle(color: AppColors.textDark),
                          decoration: const InputDecoration(
                            labelText: 'رقم هاتف للتواصل',
                            prefixIcon: Icon(
                              Icons.phone_outlined,
                              color: AppColors.primaryTeal,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().length < 8) {
                              return 'يرجى إدخال رقم هاتف صحيح';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _notesController,
                          maxLines: 3,
                          style: const TextStyle(color: AppColors.textDark),
                          decoration: const InputDecoration(
                            labelText: 'ملاحظات إضافية (اختياري)',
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
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: AppColors.cardSurface,
                              ),
                            )
                          : const Text(
                              'إرسال طلب الدم',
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
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.child,
  });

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
            title,
            style: const TextStyle(
              color: AppColors.textDark,
              fontSize: 15.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'تأكد من مراجعة الحقول قبل الإرسال',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}