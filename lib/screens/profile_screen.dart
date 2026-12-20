import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/app_bottom_navigation_bar.dart';
import '../core/widgets/app_toast.dart';
import '../core/widgets/app_top_bar.dart';
import '../models/blood_request_model.dart';
import '../models/hospital_booking_model.dart';
import '../models/profile_model.dart';
import '../services/blood_request_service.dart';
import '../services/hospital_booking_service.dart';
import '../services/profile_service.dart';

/// الشاشة 9: الملف الشخصي وبيانات الحساب.
class ProfileScreen extends StatefulWidget {
  static const routeName = '/profile';

  const ProfileScreen({super.key, this.onLogout});

  /// بيتنفذ من Member 3 (AuthService.signOut) عند الضغط على تسجيل الخروج.
  final Future<void> Function()? onLogout;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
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

  final _service = ProfileService();
  final _bookingService = HospitalBookingService();
  final _bloodRequestService = BloodRequestService();
  late final Stream<List<HospitalBookingModel>> _bookingsStream;
  late final Stream<List<BloodRequestModel>> _bloodRequestsStream;
  Timer? _bookingExpiryTimer;
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _city = TextEditingController();
  String? _blood;

  ProfileModel? _profile;
  bool _loading = true, _editing = false, _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _bookingsStream = _bookingService.watchMyBookings();
    final uid = FirebaseAuth.instance.currentUser?.uid;
    _bloodRequestsStream = uid == null
        ? const Stream<List<BloodRequestModel>>.empty()
        : _bloodRequestService.watchRequestsByRequester(uid);
    _bookingExpiryTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
    _load();
  }

  @override
  void dispose() {
    _bookingExpiryTimer?.cancel();
    _name.dispose();
    _phone.dispose();
    _city.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final p = await _service.getProfile();
      if (!mounted) return;
      if (p == null) throw Exception('لم يتم العثور على بيانات الحساب');
      _fill(p);
    } catch (e) {
      if (!mounted) return;
      _error = e.toString().replaceFirst('Exception: ', '');
    }
    if (mounted) setState(() => _loading = false);
  }

  void _fill(ProfileModel p) {
    _profile = p;
    _name.text = p.fullName;
    _phone.text = p.phone;
    _city.text = p.city;
    _blood = _bloodTypes.contains(p.bloodType) ? p.bloodType : null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final updated = _profile!.copyWith(
        fullName: _name.text.trim(),
        phone: _phone.text.trim(),
        city: _city.text.trim(),
        bloodType: _blood,
      );
      await _service.updateProfile(updated);
      _fill(updated);
      _editing = false;
      _snack('تم حفظ التعديلات بنجاح', AppColors.teal);
    } catch (e) {
      _snack(e.toString().replaceFirst('Exception: ', ''), AppColors.coral);
    }
    if (mounted) setState(() => _saving = false);
  }

  void _snack(String m, Color c) {
    if (!mounted) return;
    if (c == AppColors.teal) {
      AppToast.success(context, m);
    } else {
      AppToast.error(context, m);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.page,
        appBar: const AppTopBar(title: 'حساب', showBack: false),
        body: SafeArea(
          child: _loading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.teal),
                )
              : _error != null
              ? _errorView()
              : _content(),
        ),
        bottomNavigationBar: const AppBottomNavigationBar(
          selectedTab: AppBottomTab.account,
        ),
      ),
    );
  }

  Widget _errorView() => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 48, color: AppColors.coral),
          const SizedBox(height: 12),
          Text(_error!, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.coral),
            onPressed: _load,
            child: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    ),
  );

  Widget _content() {
    final p = _profile!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        _headerCard(p),
        const SizedBox(height: 16),
        if (p.role == 'donor') ...[
          _eligibilityBanner(p),
          const SizedBox(height: 16),
        ],
        _hospitalBookingsSection(),
        const SizedBox(height: 16),
        _bloodRequestsSection(),
        const SizedBox(height: 16),
        _sectionTitle('بيانات الحساب'),
        const SizedBox(height: 8),
        _infoCard(p),
        const SizedBox(height: 16),
        _logoutButton(),
      ],
    );
  }

  Widget _hospitalBookingsSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _sectionTitle('المستشفيات التي أكدت التوجه إليها'),
      const SizedBox(height: 8),
      StreamBuilder<List<HospitalBookingModel>>(
        stream: _bookingsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _bookingMessage('تعذر تحميل الحجوزات الآن');
          }
          if (!snapshot.hasData) {
            return Container(
              padding: const EdgeInsets.all(18),
              decoration: _cardDeco(),
              child: const Center(
                child: CircularProgressIndicator(color: AppColors.teal),
              ),
            );
          }

          final bookings = snapshot.data!;
          if (bookings.isEmpty) {
            return _bookingMessage('لم تؤكد التوجه إلى أي مستشفى حتى الآن');
          }

          return Column(children: bookings.map(_bookingCard).toList());
        },
      ),
    ],
  );

  Widget _bloodRequestsSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _sectionTitle('نداءات الاستغاثة التي أنشأتها'),
      const SizedBox(height: 8),
      StreamBuilder<List<BloodRequestModel>>(
        stream: _bloodRequestsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _bookingMessage('تعذر تحميل نداءاتك الآن');
          }
          if (!snapshot.hasData) {
            return Container(
              padding: const EdgeInsets.all(18),
              decoration: _cardDeco(),
              child: const Center(
                child: CircularProgressIndicator(color: AppColors.teal),
              ),
            );
          }
          final requests = snapshot.data!;
          if (requests.isEmpty) {
            return _bookingMessage('لم تنشئ أي نداء استغاثة حتى الآن');
          }
          return Column(children: requests.map(_bloodRequestCard).toList());
        },
      ),
    ],
  );

  Widget _bloodRequestCard(BloodRequestModel request) {
    final isOpen = request.status == 'pending';
    final statusLabel = isOpen ? 'مفتوح' : 'مغلق';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: _cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isOpen ? AppColors.coralSoft : AppColors.subtle2,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Text(
                  request.bloodType,
                  style: TextStyle(
                    color: isOpen ? AppColors.coral : AppColors.inkMute,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.patientName,
                      style: TextStyle(
                        color: AppColors.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${request.unitsNeeded} وحدة مطلوبة في ${request.hospitalName}',
                      style: TextStyle(color: AppColors.inkSoft, fontSize: 12),
                    ),
                    if (request.city.isNotEmpty)
                      Text(
                        request.city,
                        style: TextStyle(
                          color: AppColors.inkMute,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
              _badge(
                statusLabel,
                isOpen ? AppColors.coral : AppColors.inkMute,
                isOpen ? AppColors.coralSoft : AppColors.subtle2,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 6,
            runSpacing: 4,
            children: [
              TextButton.icon(
                onPressed: () => _editBloodRequest(request),
                icon: const Icon(Icons.edit_outlined, size: 17),
                label: const Text('تعديل'),
              ),
              if (isOpen)
                TextButton.icon(
                  onPressed: () => _closeBloodRequest(request),
                  icon: const Icon(Icons.check_circle_outline, size: 17),
                  label: const Text('إغلاق'),
                ),
              TextButton.icon(
                onPressed: () => _deleteBloodRequest(request),
                style: TextButton.styleFrom(foregroundColor: AppColors.coral),
                icon: const Icon(Icons.delete_outline, size: 17),
                label: const Text('حذف'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _editBloodRequest(BloodRequestModel request) async {
    final name = TextEditingController(text: request.patientName);
    final phone = TextEditingController(text: request.contactPhone);
    final units = TextEditingController(text: request.unitsNeeded.toString());
    final hospital = TextEditingController(text: request.hospitalName);
    final city = TextEditingController(text: request.city);
    final notes = TextEditingController(text: request.notes ?? '');
    final formKey = GlobalKey<FormState>();
    var bloodType = request.bloodType;
    var urgency = request.urgencyLevel;
    var shareContact = request.shareContact;

    try {
      final updated = await showDialog<BloodRequestModel>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const Text('تعديل نداء الاستغاثة'),
            content: SizedBox(
              width: 420,
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _requestEditField(name, 'اسم المريض'),
                      _requestEditField(
                        phone,
                        'رقم التواصل',
                        keyboardType: TextInputType.phone,
                      ),
                      _requestEditField(
                        units,
                        'عدد الوحدات',
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          final number = int.tryParse(value?.trim() ?? '');
                          return number == null || number < 1
                              ? 'أدخل عدد وحدات صحيحًا'
                              : null;
                        },
                      ),
                      _requestEditField(hospital, 'المستشفى أو بنك الدم'),
                      _requestEditField(city, 'المدينة'),
                      _requestEditField(
                        notes,
                        'ملاحظات (اختياري)',
                        validator: (_) => null,
                        maxLines: 3,
                      ),
                      DropdownButtonFormField<String>(
                        initialValue: _bloodTypes.contains(bloodType)
                            ? bloodType
                            : _bloodTypes.first,
                        decoration: const InputDecoration(
                          labelText: 'فصيلة الدم',
                        ),
                        items: _bloodTypes
                            .map(
                              (type) => DropdownMenuItem(
                                value: type,
                                child: Text(type),
                              ),
                            )
                            .toList(),
                        onChanged: (value) => setDialogState(
                          () => bloodType = value ?? bloodType,
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue:
                            ['critical', 'urgent', 'normal'].contains(urgency)
                            ? urgency
                            : 'urgent',
                        decoration: const InputDecoration(
                          labelText: 'درجة الاستعجال',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'critical',
                            child: Text('حرج جدًا'),
                          ),
                          DropdownMenuItem(
                            value: 'urgent',
                            child: Text('عاجل'),
                          ),
                          DropdownMenuItem(
                            value: 'normal',
                            child: Text('عادي'),
                          ),
                        ],
                        onChanged: (value) =>
                            setDialogState(() => urgency = value ?? urgency),
                      ),
                      const SizedBox(height: 6),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: shareContact,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: const Text(
                          'السماح بعرض الاسم ورقم الهاتف للمتبرعين',
                          style: TextStyle(fontSize: 13),
                        ),
                        onChanged: (value) =>
                            setDialogState(() => shareContact = value ?? false),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: () {
                  if (!formKey.currentState!.validate()) return;
                  Navigator.of(dialogContext).pop(
                    request.copyWith(
                      patientName: name.text.trim(),
                      contactPhone: phone.text.trim(),
                      unitsNeeded: int.parse(units.text.trim()),
                      hospitalName: hospital.text.trim(),
                      city: city.text.trim(),
                      notes: notes.text.trim(),
                      bloodType: bloodType,
                      urgencyLevel: urgency,
                      shareContact: shareContact,
                    ),
                  );
                },
                style: FilledButton.styleFrom(backgroundColor: AppColors.teal),
                child: const Text('حفظ'),
              ),
            ],
          ),
        ),
      );
      if (updated == null) return;
      await _bloodRequestService.updateBloodRequest(updated);
      _snack('تم تحديث نداء الاستغاثة', AppColors.teal);
    } catch (error) {
      _snack('تعذر تحديث النداء: $error', AppColors.coral);
    } finally {
      name.dispose();
      phone.dispose();
      units.dispose();
      hospital.dispose();
      city.dispose();
      notes.dispose();
    }
  }

  Widget _requestEditField(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator:
          validator ??
          (value) =>
              value == null || value.trim().isEmpty ? 'أدخل $label' : null,
      maxLines: maxLines,
      decoration: InputDecoration(labelText: label),
    ),
  );

  Future<bool> _confirmBloodRequestAction(String title, String message) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                style: FilledButton.styleFrom(backgroundColor: AppColors.coral),
                child: const Text('تأكيد'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _closeBloodRequest(BloodRequestModel request) async {
    final confirmed = await _confirmBloodRequestAction(
      'إغلاق النداء',
      'بعد الإغلاق لن يظهر النداء للمتبرعين كحالة نشطة. هل تريد المتابعة؟',
    );
    if (!confirmed) return;
    try {
      await _bloodRequestService.closeBloodRequest(request.id);
      _snack('تم إغلاق النداء', AppColors.teal);
    } catch (error) {
      _snack('تعذر إغلاق النداء: $error', AppColors.coral);
    }
  }

  Future<void> _deleteBloodRequest(BloodRequestModel request) async {
    final confirmed = await _confirmBloodRequestAction(
      'حذف النداء',
      'سيتم حذف النداء نهائيًا من طلباتك. هل تريد المتابعة؟',
    );
    if (!confirmed) return;
    try {
      await _bloodRequestService.deleteBloodRequest(request.id);
      _snack('تم حذف النداء', AppColors.teal);
    } catch (error) {
      _snack('تعذر حذف النداء: $error', AppColors.coral);
    }
  }

  Widget _bookingMessage(String message) => Container(
    padding: const EdgeInsets.all(15),
    decoration: _cardDeco(),
    child: Text(
      message,
      textAlign: TextAlign.center,
      style: TextStyle(color: AppColors.inkMute, fontSize: 13),
    ),
  );

  Widget _bookingCard(HospitalBookingModel booking) {
    final active = booking.isActive;
    final remaining = booking.expiresAt.difference(DateTime.now());
    final remainingText = remaining.inHours >= 24
        ? 'متبقي ${remaining.inHours ~/ 24} يوم و${remaining.inHours % 24} ساعة'
        : remaining.inHours > 0
        ? 'متبقي ${remaining.inHours} ساعة'
        : 'متبقي أقل من ساعة';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: _cardDeco(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: active ? AppColors.tealSoft : AppColors.subtle2,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              Icons.local_hospital_outlined,
              color: active ? AppColors.teal : AppColors.inkMute,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.hospitalName,
                  style: TextStyle(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
                if (booking.city.isNotEmpty || booking.address.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    [
                      booking.address,
                      booking.city,
                    ].where((part) => part.isNotEmpty).join('، '),
                    style: TextStyle(color: AppColors.inkMute, fontSize: 12),
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  active
                      ? '$remainingText — ينتهي ${_bookingDate(booking.expiresAt)}'
                      : 'انتهى التأكيد، يمكنك الحجز مرة أخرى',
                  style: TextStyle(
                    color: active ? AppColors.tealDeep : AppColors.inkMute,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (active)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: () => _cancelHospitalBooking(booking),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.coral,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                      ),
                      icon: const Icon(Icons.event_busy_outlined, size: 17),
                      label: const Text('إلغاء الحجز'),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          _badge(
            active ? 'ساري' : 'انتهى',
            active ? AppColors.tealDeep : AppColors.inkMute,
            active ? AppColors.tealSoft : AppColors.subtle2,
          ),
        ],
      ),
    );
  }

  String _bookingDate(DateTime date) {
    final local = date.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '${local.day}/${local.month} $hour:$minute';
  }

  Future<void> _cancelHospitalBooking(HospitalBookingModel booking) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إلغاء الحجز'),
        content: Text('هل تريد إلغاء حجزك في ${booking.hospitalName}؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('رجوع'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.coral),
            child: const Text('إلغاء الحجز'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await _bookingService.cancelBooking(booking.hospitalId);
      _snack('تم إلغاء الحجز بنجاح', AppColors.teal);
    } catch (error) {
      _snack('تعذر إلغاء الحجز: $error', AppColors.coral);
    }
  }

  // ───── الهيدر: أفاتار بالحروف + الاسم + شارة الدور + فصيلة الدم ─────
  Widget _headerCard(ProfileModel p) => Container(
    padding: const EdgeInsets.all(16),
    decoration: _cardDeco(),
    child: Row(
      children: [
        Container(
          width: 60,
          height: 60,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.tealSoft,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.line, width: 1.5),
          ),
          child: Text(
            p.initials,
            style: const TextStyle(
              color: AppColors.teal,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p.fullName,
                style: TextStyle(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 6),
              _badge(
                p.roleLabel,
                p.role == 'patient' ? AppColors.coral : AppColors.teal,
                p.role == 'patient' ? AppColors.coralSoft : AppColors.tealSoft,
              ),
            ],
          ),
        ),
        if (p.bloodType.isNotEmpty)
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.coral,
              shape: BoxShape.circle,
            ),
            child: Text(
              p.bloodType,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
          ),
      ],
    ),
  );

  // ───── بانر الأهلية للتبرع (نفس تدرج بانر الاستغاثة) ─────
  Widget _eligibilityBanner(ProfileModel p) {
    final ok = p.isEligible;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          colors: ok
              ? [const Color(0xFF3DB5A5), AppColors.teal]
              : [AppColors.peach, AppColors.coral],
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .22),
              shape: BoxShape.circle,
            ),
            child: Icon(
              ok ? Icons.favorite : Icons.hourglass_bottom,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ok ? 'أنت مؤهل للتبرع الآن!' : 'غير مؤهل للتبرع حاليًا',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  ok
                      ? 'يمكنك التبرع وإنقاذ حياة'
                      : 'متبقي ${p.daysUntilEligible} يوم على موعد التبرع القادم',
                  style: const TextStyle(color: Colors.white, fontSize: 12.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ───── كارت البيانات (عرض / تعديل) ─────
  Widget _infoCard(ProfileModel p) => Container(
    padding: const EdgeInsets.all(16),
    decoration: _cardDeco(),
    child: Form(
      key: _formKey,
      child: Column(
        children: [
          _field(
            'الاسم الكامل',
            _name,
            Icons.person_outline,
            validator: _validateName,
          ),
          _field(
            'رقم الهاتف',
            _phone,
            Icons.phone_outlined,
            validator: _validatePhone,
            keyboard: TextInputType.phone,
          ),
          _readOnly('البريد الإلكتروني', p.email, Icons.mail_outline),
          _field(
            'المدينة',
            _city,
            Icons.location_on_outlined,
            validator: (v) => _validateRequired(v, 'المدينة'),
          ),
          _bloodDropdown(),
          const SizedBox(height: 8),
          _editing
              ? Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.teal,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: _saving ? null : _save,
                        child: _saving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('حفظ التعديلات'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.inkSoft,
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 20,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _saving
                          ? null
                          : () => setState(() {
                              _fill(_profile!);
                              _editing = false;
                            }),
                      child: const Text('إلغاء'),
                    ),
                  ],
                )
              : SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.teal,
                      side: BorderSide(color: AppColors.line),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => setState(() => _editing = true),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('تعديل البيانات'),
                  ),
                ),
        ],
      ),
    ),
  );

  String? _validateRequired(String? value, String label) =>
      value == null || value.trim().isEmpty ? 'أدخل $label' : null;

  String? _validateName(String? value) {
    final name = value?.trim() ?? '';
    return name.length < 3 ? 'اكتب الاسم الكامل بشكل صحيح' : null;
  }

  String? _validatePhone(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    return digits.length < 10 || digits.length > 15
        ? 'رقم الهاتف غير صحيح'
        : null;
  }

  Widget _field(
    String label,
    TextEditingController c,
    IconData icon, {
    String? Function(String?)? validator,
    TextInputType? keyboard,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: c,
      enabled: _editing,
      validator: validator,
      keyboardType: keyboard,
      decoration: _inputDeco(label, icon),
    ),
  );

  Widget _readOnly(String label, String value, IconData icon) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      key: ValueKey(value),
      initialValue: value,
      enabled: false,
      decoration: _inputDeco(label, icon),
    ),
  );

  Widget _bloodDropdown() => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: DropdownButtonFormField<String>(
      initialValue: _blood,
      decoration: _inputDeco('فصيلة الدم', Icons.bloodtype_outlined),
      items: _bloodTypes
          .map((b) => DropdownMenuItem(value: b, child: Text(b)))
          .toList(),
      onChanged: _editing ? (v) => setState(() => _blood = v) : null,
    ),
  );

  InputDecoration _inputDeco(String label, IconData icon) => InputDecoration(
    labelText: label,
    labelStyle: TextStyle(color: AppColors.inkSoft),
    prefixIcon: Icon(icon, color: AppColors.teal, size: 20),
    filled: true,
    fillColor: _editing ? Colors.white : AppColors.page,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: _border(const Color(0xFFE3EAEE)),
    enabledBorder: _border(AppColors.line),
    disabledBorder: _border(const Color(0xFFE3EAEE)),
    focusedBorder: _border(AppColors.teal, 1.8),
    errorBorder: _border(AppColors.coral),
    focusedErrorBorder: _border(AppColors.coral, 1.8),
  );

  OutlineInputBorder _border(Color c, [double w = 1.2]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: c, width: w),
  );

  Widget _logoutButton() => OutlinedButton.icon(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.coral,
      side: const BorderSide(color: AppColors.coral, width: 1.5),
      backgroundColor: AppColors.coralSoft,
      padding: const EdgeInsets.symmetric(vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    onPressed: widget.onLogout,
    icon: const Icon(Icons.logout, size: 18),
    label: const Text(
      'تسجيل الخروج',
      style: TextStyle(fontWeight: FontWeight.w700),
    ),
  );

  Widget _sectionTitle(String t) => Text(
    t,
    style: TextStyle(
      color: AppColors.ink,
      fontWeight: FontWeight.w800,
      fontSize: 15,
    ),
  );

  Widget _badge(String t, Color fg, Color bg) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      t,
      style: TextStyle(color: fg, fontSize: 11.5, fontWeight: FontWeight.w700),
    ),
  );

  BoxDecoration _cardDeco() => BoxDecoration(
    color: AppColors.card,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: const Color(0xFFE8EEF1)),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: .04),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ],
  );
}
