import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/strings/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/app_toast.dart';
import '../core/widgets/app_top_bar.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {

  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  final _auth = AuthService();
  final _users = UserService();

  bool _isLogin = false;
  bool _loading = false;
  bool _hidePassword = true;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _message(String message) {
    AppToast.error(context, message);
  }

  String _errorMessage(String code) {
    switch (code) {
      case 'email-already-in-use':
        return AppStrings.t('البريد الإلكتروني مستخدم بالفعل');
      case 'invalid-email':
        return AppStrings.t('البريد الإلكتروني غير صحيح');
      case 'weak-password':
        return AppStrings.t('كلمة المرور ضعيفة');
      case 'user-not-found':
        return AppStrings.t('الحساب غير موجود');
      case 'wrong-password':
      case 'invalid-credential':
        return AppStrings.t('بيانات الدخول غير صحيحة');
      case 'network-request-failed':
        return AppStrings.t('تحققي من اتصال الإنترنت');
      case 'too-many-requests':
        return AppStrings.t('محاولات كثيرة، حاولي لاحقاً');
      default:
        return AppStrings.t('حدث خطأ، حاولي مرة أخرى');
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      if (_isLogin) {
        await _auth.login(email: _email.text, password: _password.text);
      } else {
        final credential = await _auth.signUp(
          email: _email.text,
          password: _password.text,
        );

        final user = credential.user;

        if (user == null) {
          throw Exception(AppStrings.t('تعذر إنشاء الحساب'));
        }

        await user.updateDisplayName(_name.text.trim());

        final newUser = UserModel(
          uid: user.uid,
          name: _name.text.trim(),
          phone: _phone.text.trim(),
          email: _email.text.trim(),
        );

        await _users.saveUser(newUser);
        AppToast.success(context, AppStrings.t('تم إنشاء الحساب وحفظ بياناتك'));
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => LoginScreen()),
      );
    } on FirebaseAuthException catch (e) {
      if (mounted) _message(_errorMessage(e.code));
    } on FirebaseException catch (e) {
      if (mounted) {
        _message('${AppStrings.t('مشكلة في قاعدة البيانات:')} ${e.message}');
      }
    } catch (e) {
      if (mounted) _message('${AppStrings.t('حدث خطأ:')} $e');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _resetPassword() async {
    final email = _email.text.trim();

    if (email.isEmpty || !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email)) {
      _message(AppStrings.t('اكتبي بريدك الإلكتروني أولاً'));
      return;
    }

    try {
      await _auth.resetPassword(email);
      if (mounted) {
        AppToast.success(context, AppStrings.t('تم إرسال رابط استعادة كلمة المرور'));
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) _message(_errorMessage(e.code));
    }
  }

  Widget _field({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboard = TextInputType.text,
    String? Function(String?)? validator,
    bool password = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Tr(
          label,
          style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboard,
          obscureText: password && _hidePassword,
          validator: validator,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: AppColors.teal),
            hintText: label,
            filled: true,
            fillColor: AppColors.card,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: AppColors.line),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: AppColors.teal, width: 1.5),
            ),
            suffixIcon: password
                ? IconButton(
                    onPressed: () {
                      setState(() {
                        _hidePassword = !_hidePassword;
                      });
                    },
                    icon: Icon(
                      _hidePassword ? Icons.visibility_off : Icons.visibility,
                    ),
                  )
                : null,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppColors.page,
        appBar: const AppTopBar(),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 15),

                      CircleAvatar(
                        radius: 42,
                        backgroundColor: AppColors.tealSoft,
                        child: Icon(
                          Icons.volunteer_activism,
                          color: AppColors.teal,
                          size: 43,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Tr(
                        'حــيــاة',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.teal,
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Tr(
                        _isLogin
                            ? 'أهلاً بعودتك إلى حياة'
                            : 'مرحباً بك في عائلة حياة',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.ink,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Tr(
                        'كل قطرة تمنح أملاً جديداً',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.inkSoft),
                      ),

                      const SizedBox(height: 28),

                      if (!_isLogin) ...[
                        _field(
                          label: AppStrings.t('الاسم بالكامل'),
                          icon: Icons.person_outline,
                          controller: _name,
                          validator: (v) => v == null || v.trim().isEmpty
                              ? AppStrings.t('اكتبي اسمك')
                              : null,
                        ),
                        const SizedBox(height: 16),

                        _field(
                          label: AppStrings.t('رقم الهاتف'),
                          icon: Icons.phone_outlined,
                          controller: _phone,
                          keyboard: TextInputType.phone,
                          validator: (v) => v == null || v.trim().length < 10
                              ? AppStrings.t('رقم الهاتف غير صحيح')
                              : null,
                        ),
                        const SizedBox(height: 16),
                      ],

                      _field(
                        label: AppStrings.t('البريد الإلكتروني'),
                        icon: Icons.email_outlined,
                        controller: _email,
                        keyboard: TextInputType.emailAddress,
                        validator: (v) =>
                            v == null ||
                                !RegExp(
                                  r'^[^@]+@[^@]+\.[^@]+',
                                ).hasMatch(v.trim())
                            ? AppStrings.t('البريد الإلكتروني غير صحيح')
                            : null,
                      ),

                      const SizedBox(height: 16),

                      _field(
                        label: AppStrings.t('كلمة المرور'),
                        icon: Icons.lock_outline,
                        controller: _password,
                        password: true,
                        validator: (v) => v == null || v.length < 6
                            ? AppStrings.t('كلمة المرور يجب ألا تقل عن 6 أحرف')
                            : null,
                      ),

                      if (_isLogin)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton(
                            onPressed: _resetPassword,
                            child: Tr(
                              'نسيت كلمة المرور؟',
                              style: TextStyle(color: AppColors.coral),
                            ),
                          ),
                        ),

                      if (!_isLogin) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.warnSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Tr(
                            'لا تحتاج لاختيار نوع الحساب الآن. يمكنك تحديده لاحقاً.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.ink, fontSize: 12),
                          ),
                        ),
                      ],

                      const SizedBox(height: 22),

                      SizedBox(
                        height: 52,
                        child: FilledButton(
                          onPressed: _loading ? null : _submit,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.teal,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: _loading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : Tr(
                                  _isLogin
                                      ? 'تسجيل الدخول'
                                      : 'إنشاء الحساب والمتابعة',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Tr(
                            _isLogin ? 'ليس لديك حساب؟' : 'لديك حساب بالفعل؟',
                          ),
                          TextButton(
                            onPressed: _loading
                                ? null
                                : () {
                                    setState(() {
                                      _isLogin = !_isLogin;
                                    });
                                    _formKey.currentState?.reset();
                                  },
                            child: Tr(
                              _isLogin ? 'إنشاء حساب' : 'تسجيل الدخول',
                              style: TextStyle(
                                color: AppColors.coral,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      Tr(
                        'كل قطرة تمنح أملاً جديداً ❤️',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.coral,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
    );
  }
}
