import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/app_bottom_navigation_bar.dart';
import '../core/widgets/app_toast.dart';
import '../models/profile_model.dart';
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
    _load();
  }

  @override
  void dispose() {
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
        _sectionTitle('بيانات الحساب'),
        const SizedBox(height: 8),
        _infoCard(p),
        const SizedBox(height: 16),
        _logoutButton(),
      ],
    );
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
