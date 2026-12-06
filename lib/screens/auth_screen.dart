
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import 'login_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  static const teal = Color(0xFF2A9D8F);
  static const coral = Color(0xFFE76F51);
  static const ink = Color(0xFF153943);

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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _errorMessage(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'البريد الإلكتروني مستخدم بالفعل';
      case 'invalid-email':
        return 'البريد الإلكتروني غير صحيح';
      case 'weak-password':
        return 'كلمة المرور ضعيفة';
      case 'user-not-found':
        return 'الحساب غير موجود';
      case 'wrong-password':
      case 'invalid-credential':
        return 'بيانات الدخول غير صحيحة';
      case 'network-request-failed':
        return 'تحققي من اتصال الإنترنت';
      case 'too-many-requests':
        return 'محاولات كثيرة، حاولي لاحقاً';
      default:
        return 'حدث خطأ، حاولي مرة أخرى';
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      if (_isLogin) {
        await _auth.login(
          email: _email.text,
          password: _password.text,
        );
      } else {
        final credential = await _auth.signUp(
          email: _email.text,
          password: _password.text,
        );

        final user = credential.user;

        if (user == null) {
          throw Exception('تعذر إنشاء الحساب');
        }

        await user.updateDisplayName(_name.text.trim());

        final newUser = UserModel(
          uid: user.uid,
          name: _name.text.trim(),
          phone: _phone.text.trim(),
          email: _email.text.trim(),
        );

        await _users.saveUser(newUser);
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => LoginScreen(),
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (mounted) _message(_errorMessage(e.code));
    } on FirebaseException catch (e) {
      if (mounted) {
        _message('مشكلة في قاعدة البيانات: ${e.message}');
      }
    } catch (e) {
      if (mounted) _message('حدث خطأ: $e');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _resetPassword() async {
    final email = _email.text.trim();

    if (email.isEmpty ||
        !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email)) {
      _message('اكتبي بريدك الإلكتروني أولاً');
      return;
    }

    try {
      await _auth.resetPassword(email);
      if (mounted) {
        _message('تم إرسال رابط استعادة كلمة المرور');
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
        Text(
          label,
          style: const TextStyle(
            color: ink,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboard,
          obscureText: password && _hidePassword,
          validator: validator,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: teal),
            hintText: label,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: Color(0xFFE0ECE9),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: teal,
                width: 1.5,
              ),
            ),
            suffixIcon: password
                ? IconButton(
              onPressed: () {
                setState(() {
                  _hidePassword = !_hidePassword;
                });
              },
              icon: Icon(
                _hidePassword
                    ? Icons.visibility_off
                    : Icons.visibility,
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
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF7FAF9),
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

                      const CircleAvatar(
                        radius: 42,
                        backgroundColor: Color(0xFFE5F5F2),
                        child: Icon(
                          Icons.volunteer_activism,
                          color: teal,
                          size: 43,
                        ),
                      ),

                      const SizedBox(height: 12),

                      const Text(
                        'حــيــاة',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: teal,
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        _isLogin
                            ? 'أهلاً بعودتك إلى حياة'
                            : 'مرحباً بك في عائلة حياة',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: ink,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'كل قطرة تمنح أملاً جديداً',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54),
                      ),

                      const SizedBox(height: 28),

                      if (!_isLogin) ...[
                        _field(
                          label: 'الاسم بالكامل',
                          icon: Icons.person_outline,
                          controller: _name,
                          validator: (v) =>
                          v == null || v.trim().isEmpty
                              ? 'اكتبي اسمك'
                              : null,
                        ),
                        const SizedBox(height: 16),

                        _field(
                          label: 'رقم الهاتف',
                          icon: Icons.phone_outlined,
                          controller: _phone,
                          keyboard: TextInputType.phone,
                          validator: (v) =>
                          v == null || v.trim().length < 10
                              ? 'رقم الهاتف غير صحيح'
                              : null,
                        ),
                        const SizedBox(height: 16),
                      ],

                      _field(
                        label: 'البريد الإلكتروني',
                        icon: Icons.email_outlined,
                        controller: _email,
                        keyboard: TextInputType.emailAddress,
                        validator: (v) =>
                        v == null ||
                            !RegExp(r'^[^@]+@[^@]+\.[^@]+')
                                .hasMatch(v.trim())
                            ? 'البريد الإلكتروني غير صحيح'
                            : null,
                      ),

                      const SizedBox(height: 16),

                      _field(
                        label: 'كلمة المرور',
                        icon: Icons.lock_outline,
                        controller: _password,
                        password: true,
                        validator: (v) =>
                        v == null || v.length < 6
                            ? 'كلمة المرور يجب ألا تقل عن 6 أحرف'
                            : null,
                      ),

                      if (_isLogin)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton(
                            onPressed: _resetPassword,
                            child: const Text(
                              'نسيت كلمة المرور؟',
                              style: TextStyle(color: coral),
                            ),
                          ),
                        ),

                      if (!_isLogin) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF4EA),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'لا تحتاج لاختيار نوع الحساب الآن. يمكنك تحديده لاحقاً.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: ink,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 22),

                      SizedBox(
                        height: 52,
                        child: FilledButton(
                          onPressed: _loading ? null : _submit,
                          style: FilledButton.styleFrom(
                            backgroundColor: teal,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: _loading
                              ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                              : Text(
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
                          Text(
                            _isLogin
                                ? 'ليس لديك حساب؟'
                                : 'لديك حساب بالفعل؟',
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
                            child: Text(
                              _isLogin
                                  ? 'إنشاء حساب'
                                  : 'تسجيل الدخول',
                              style: const TextStyle(
                                color: coral,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      const Text(
                        'كل قطرة تمنح أملاً جديداً ❤️',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: coral,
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
      ),
    );
  }
}
