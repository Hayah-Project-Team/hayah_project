import 'package:flutter/material.dart';
import '../core/strings/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/app_toast.dart';
import '../core/widgets/app_top_bar.dart';
import '../services/auth_service.dart';
import '../services/session_preferences.dart';
import 'home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  final String? initialEmail;
  final String? initialPassword;
  final bool showLogoutSuccess;

  const LoginScreen({
    super.key,
    this.initialEmail,
    this.initialPassword,
    this.showLogoutSuccess = false,
  });

  static const routeName = '/login';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();

  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _rememberMe = false;


  @override
  void initState() {
    super.initState();
    _emailController.text = widget.initialEmail ?? '';
    _passwordController.text = widget.initialPassword ?? '';
    _loadRememberMe();
    if (widget.showLogoutSuccess) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          AppToast.success(
            context,
            AppStrings.t('تم تسجيل الخروج بنجاح'),
          );
        }
      });
    }
  }

  Future<void> _loadRememberMe() async {
    var value = false;
    try {
      value = await SessionPreferences.getRememberMe();
    } catch (_) {
      // Keep the preference disabled if local storage is unavailable.
    }
    if (mounted) setState(() => _rememberMe = value);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await _authService.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      await SessionPreferences.setRememberMe(_rememberMe);

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      String message = AppStrings.t('حدث خطأ، حاولي مرة أخرى');

      final error = e.toString();

      if (error.contains('user-not-found') ||
          error.contains('invalid-credential') ||
          error.contains('wrong-password')) {
        message = AppStrings.t('الإيميل أو كلمة المرور غير صحيحة');
      } else if (error.contains('invalid-email')) {
        message = AppStrings.t('البريد الإلكتروني غير صحيح');
      } else if (error.contains('network-request-failed')) {
        message = AppStrings.t('تأكدي من اتصال الإنترنت');
      }

      AppToast.error(context, message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _forgotPassword() async {
    final email = _emailController.text.trim();

    if (email.isEmpty || !email.contains('@')) {
      AppToast.warning(context, AppStrings.t('اكتبي بريدك الإلكتروني أولاً'));
      return;
    }

    try {
      await _authService.resetPassword(email);
      if (!mounted) return;

      AppToast.success(
        context,
        AppStrings.t('تم إرسال رابط إعادة تعيين كلمة المرور إلى بريدك'),
      );
    } catch (e) {
      if (!mounted) return;
      AppToast.error(context, AppStrings.t('تعذر إرسال رابط الاستعادة، تأكدي من البريد'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppColors.page,
        appBar: const AppTopBar(),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 82,
                        height: 82,
                        decoration: BoxDecoration(
                          color: AppColors.teal.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(26),
                        ),
                        child: Icon(
                          Icons.volunteer_activism_rounded,
                          color: AppColors.teal,
                          size: 43,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Tr(
                      'أهلاً بعودتك 👋',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Tr(
                      'سجّل دخولك إلى حياة، وكن سبباً في إنقاذ حياة',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.inkSoft,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 32),

                    _buildLabel(AppStrings.t('البريد الإلكتروني')),
                    const SizedBox(height: 9),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _inputDecoration(
                        hint: AppStrings.t('أدخل بريدك الإلكتروني'),
                        icon: Icons.email_outlined,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return AppStrings.t('من فضلك أدخل البريد الإلكتروني');
                        }
                        if (!value.contains('@')) {
                          return AppStrings.t('البريد الإلكتروني غير صحيح');
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    _buildLabel(AppStrings.t('كلمة المرور')),
                    const SizedBox(height: 9),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration:
                          _inputDecoration(
                            hint: AppStrings.t('أدخل كلمة المرور'),
                            icon: Icons.lock_outline_rounded,
                          ).copyWith(
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: AppColors.inkMute,
                              ),
                            ),
                          ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return AppStrings.t('من فضلك أدخل كلمة المرور');
                        }
                        return null;
                      },
                    ),

                    CheckboxListTile(
                      value: _rememberMe,
                      onChanged: _isLoading
                          ? null
                          : (value) {
                              setState(() => _rememberMe = value ?? false);
                            },
                      activeColor: AppColors.teal,
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                      title: Tr(
                        'تذكرني على هذا الجهاز',
                        style: TextStyle(fontSize: 13),
                      ),
                      subtitle: Tr(
                        'لن تحتاج لتسجيل الدخول مرة أخرى',
                        style: TextStyle(fontSize: 11),
                      ),
                    ),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: _forgotPassword,
                        child: Tr(
                          'نسيت كلمة المرور؟',
                          style: TextStyle(
                            color: AppColors.coral,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.teal,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 23,
                                height: 23,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : Tr(
                                'تسجيل الدخول',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Tr(
                          'ليس لديك حساب؟ ',
                          style: TextStyle(color: AppColors.inkSoft),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const RegisterScreen(),
                              ),
                            );
                          },
                          child: Tr(
                            'إنشاء حساب',
                            style: TextStyle(
                              color: AppColors.teal,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Tr(
                      'حياة — كل قطرة تمنح أملاً جديداً',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.inkMute, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
    );
  }

  Widget _buildLabel(String text) {
    return Tr(
      text,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.inkSoft,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: AppColors.inkMute, fontSize: 13),
      prefixIcon: Icon(icon, color: AppColors.teal),
      filled: true,
      fillColor: AppColors.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.teal, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.coral),
      ),
    );
  }
}
