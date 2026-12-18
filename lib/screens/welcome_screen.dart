import 'package:flutter/material.dart';

import 'login_screen.dart';
import 'register_screen.dart';

class WelcomeScreen extends StatelessWidget {
  static const routeName = '/welcome';

  const WelcomeScreen({super.key, this.onStartPressed, this.onLoginPressed});

  final VoidCallback? onStartPressed;
  final VoidCallback? onLoginPressed;

  static const Color _teal = Color(0xFF2A9D8F);
  static const Color _coral = Color(0xFFE88773);
  static const Color _background = Color(0xFFF7F8FA);
  static const Color _ink = Color(0xFF183D56);
  static const Color _muted = Color(0xFF718599);

  void _openRegister(BuildContext context) {
    if (onStartPressed != null) {
      onStartPressed!();
      return;
    }
    Navigator.of(context).pushNamed(RegisterScreen.routeName);
  }

  void _openLogin(BuildContext context) {
    if (onLoginPressed != null) {
      onLoginPressed!();
      return;
    }
    Navigator.of(context).pushNamed(LoginScreen.routeName);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const _WelcomeLogo(),
                          const SizedBox(height: 22),
                          const Text(
                            'علشان مفيش أغلى من حياة إنسان..',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _ink,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: const Color(0xFFDCE6ED),
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x0A183D56),
                                  blurRadius: 8,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Text.rich(
                              TextSpan(
                                style: TextStyle(
                                  color: _ink,
                                  fontSize: 15,
                                  height: 1.55,
                                ),
                                children: [
                                  TextSpan(
                                    text:
                                        '"عملنا حلقة وصل تنقذ حياة، وتقول لكل محتاج: ',
                                  ),
                                  TextSpan(
                                    text: 'إحنا معاك.',
                                    style: TextStyle(
                                      color: _teal,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  TextSpan(text: '"'),
                                ],
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 56,
                  child: FilledButton(
                    onPressed: () => _openRegister(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: _teal,
                      foregroundColor: Colors.white,
                      elevation: 3,
                      shadowColor: _teal.withValues(alpha: 0.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Text(
                          'ابدأ رحلة العطاء',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.chevron_left, size: 22),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: () => _openLogin(context),
                  style: TextButton.styleFrom(
                    foregroundColor: _muted,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text.rich(
                    TextSpan(
                      style: TextStyle(fontSize: 12.5, color: _muted),
                      children: [
                        TextSpan(text: 'لديك حساب بالفعل؟ '),
                        TextSpan(
                          text: 'تسجيل الدخول',
                          style: TextStyle(
                            color: _teal,
                            decoration: TextDecoration.underline,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeLogo extends StatelessWidget {
  const _WelcomeLogo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 176,
      height: 176,
      decoration: const BoxDecoration(
        color: Color(0xFFE7F5F3),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Container(
          width: 116,
          height: 116,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: WelcomeScreen._teal, width: 6),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Positioned(
                top: 5,
                child: Icon(
                  Icons.location_on_rounded,
                  size: 57,
                  color: WelcomeScreen._coral,
                ),
              ),
              Positioned(
                bottom: 17,
                child: CustomPaint(
                  size: const Size(54, 28),
                  painter: _WelcomePersonPainter(WelcomeScreen._teal),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomePersonPainter extends CustomPainter {
  const _WelcomePersonPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    final shoulders = Path()
      ..moveTo(7, size.height - 3)
      ..quadraticBezierTo(size.width / 2, 2, size.width - 7, size.height - 3);
    canvas.drawPath(shoulders, paint);
  }

  @override
  bool shouldRepaint(covariant _WelcomePersonPainter oldDelegate) =>
      oldDelegate.color != color;
}
