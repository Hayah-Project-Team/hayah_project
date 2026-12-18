import 'dart:async'; // Needed for Timer to create the 2-second splash delay.
import 'package:flutter/material.dart'; // Core Flutter Material UI widgets.
import '../core/widgets/auth_gate.dart';

/// First screen shown when the app opens.
/// Displays the "حياة" brand emblem, title, tagline, and a loading spinner
/// for ~2 seconds before checking whether to open Home or Welcome.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // Holds the 2-second timer so we can cancel it safely if needed.
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    // Start a 2-second countdown; when finished, check the current session.
    _navTimer = Timer(const Duration(seconds: 2), _goToNextScreen);
  }

  // Navigates from SplashScreen to AuthGate and replaces the route
  // so pressing the device Back button won't return to the splash screen.
  void _goToNextScreen() {
    // Guard against calling Navigator if the widget was already removed.
    if (!mounted) return;
    _navTimer?.cancel();
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const AuthGate()));
  }

  @override
  void dispose() {
    // Always cancel active timers when leaving/disposing a StatefulWidget
    // to prevent memory leaks or callbacks firing after unmount.
    _navTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // Fill the entire screen area.
        width: double.infinity,
        height: double.infinity,
        // Vertical teal gradient matching the "حياة" visual identity.
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1E8477), // Lighter medical teal at top
              Color(0xFF156359), // Deeper teal at bottom
            ],
          ),
        ),
        child: SafeArea(
          // Keeps content clear of status bars and notches.
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 3),
              // Custom location pin + medical cross emblem card.
              const _HayahPinCrossLogo(),
              const SizedBox(height: 26),
              // Main Arabic app name.
              const Text(
                'حياة',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 40,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              // Subtitle describing the smart emergency & blood donation network.
              const Text(
                'شبكة الطوارئ والتبرع بالدم الذكية',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const Spacer(flex: 2),
              // Loading spinner shown during the ~2-second splash delay.
              const SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white70,
                ),
              ),
              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}

/// Rounded square container holding the custom pin-and-cross vector mark.
class _HayahPinCrossLogo extends StatelessWidget {
  const _HayahPinCrossLogo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      height: 112,
      decoration: BoxDecoration(
        // Translucent white fill over the teal background.
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.22),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Center(
        // CustomPaint lets us draw crisp vector shapes directly on a Canvas.
        child: CustomPaint(
          size: const Size(58, 66),
          painter: _PinCrossPainter(),
        ),
      ),
    );
  }
}

/// Draws a white location pin outline with a medical '+' cross in the center.
class _PinCrossPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Stroke style for the outer location pin.
    final strokePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;
    final centerX = w / 2;
    final headCenterY = h * 0.36;
    final radius = w * 0.34;

    // Build the pin outline: circular top arc curving down into a pointed tip.
    final pinPath = Path()
      ..addArc(
        Rect.fromCircle(center: Offset(centerX, headCenterY), radius: radius),
        3.14159265 * 0.82,
        3.14159265 * 1.36,
      )
      ..quadraticBezierTo(centerX + radius * 0.96, h * 0.62, centerX, h * 0.94)
      ..quadraticBezierTo(
        centerX - radius * 0.96,
        h * 0.62,
        centerX - radius * 0.85,
        headCenterY + radius * 0.52,
      );

    canvas.drawPath(pinPath, strokePaint);

    // Draw the medical cross inside the pin's circular head using two bars.
    final crossArm = radius * 0.44;
    const crossThickness = 4.2;
    final crossPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Horizontal bar of '+'
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(centerX, headCenterY),
          width: crossArm * 2,
          height: crossThickness,
        ),
        const Radius.circular(2),
      ),
      crossPaint,
    );

    // Vertical bar of '+'
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(centerX, headCenterY),
          width: crossThickness,
          height: crossArm * 2,
        ),
        const Radius.circular(2),
      ),
      crossPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
