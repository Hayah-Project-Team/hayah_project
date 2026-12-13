import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/strings/app_strings.dart';
import '../core/theme/app_colors.dart';
import 'eligibility_screen.dart';
import 'login_screen.dart';

/// الشاشة 2: شاشة الترحيب «خطوة 1 من 2»، بنفس تصميم الـ HTML.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const routeName = '/welcome';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.app,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Tr(
                  'خطوة 1 من 2',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.teal,
                  ),
                ),
              ),
              const Spacer(),
              Center(child: _mark()),
              const SizedBox(height: 26),
              Tr(
                'علشان مفيش أغلى من حياة إنسان..',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  height: 1.45,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.line),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text:
                            '"${AppStrings.t('عملنا حلقة وصل تنقذ حياة، وتقول لكل محتاج:')} ',
                      ),
                      TextSpan(
                        text: AppStrings.t('إحنا معاك'),
                        style: TextStyle(
                          color: AppColors.teal,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const TextSpan(text: '."'),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.6,
                    color: AppColors.inkSoft,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const Spacer(),
              SizedBox(
                height: 54,
                child: FilledButton(
                  onPressed: () => Navigator.pushReplacementNamed(
                    context,
                    EligibilityScreen.routeName,
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.teal,
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shadowColor: AppColors.teal.withValues(alpha: 0.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.chevron_left, size: 20),
                      const SizedBox(width: 6),
                      Tr(
                        'ابدأ رحلة العطاء',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Tr(
                    'لديك حساب بالفعل؟',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.inkSoft,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () =>
                        Navigator.pushNamed(context, LoginScreen.routeName),
                    child: Tr(
                      'تسجيل الدخول',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.teal,
                        fontWeight: FontWeight.w800,
                        decoration: TextDecoration.underline,
                        decorationColor: AppColors.teal,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mark() {
    return SizedBox(
      width: 176,
      height: 176,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppColors.tealSoft,
              shape: BoxShape.circle,
            ),
          ),
          CustomPaint(
            size: const Size(120, 120),
            painter: _FacePainter(),
          ),
          Positioned(
            top: 16,
            child: Icon(
              Icons.favorite,
              size: 42,
              color: AppColors.coral.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}

/// رسم الدايرة بالعينين والابتسامة، زي اللوجو في التصميم.
class _FacePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = AppColors.teal
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.032
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.42;

    canvas.drawCircle(center, radius, stroke);

    final eye = Paint()
      ..color = AppColors.teal
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(center.dx - radius * 0.34, center.dy - radius * 0.18),
      size.width * 0.016,
      eye,
    );
    canvas.drawCircle(
      Offset(center.dx + radius * 0.34, center.dy - radius * 0.18),
      size.width * 0.016,
      eye,
    );

    final smileRect = Rect.fromCircle(
      center: Offset(center.dx, center.dy + radius * 0.08),
      radius: radius * 0.5,
    );
    canvas.drawArc(smileRect, 0.15 * math.pi, 0.7 * math.pi, false, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
