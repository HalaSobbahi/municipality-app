
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/app_preferences.dart';
import 'language_screen.dart';
import 'onboarding_screen.dart';
import 'auth/auth_screen.dart';

class SplashScreen extends StatefulWidget {
  final Function(Locale) onLanguageChanged;

  const SplashScreen({
    super.key,
    required this.onLanguageChanged,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;

  final String municipalityName = 'Kafardines';

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    startSplash();
  }
Future<void> startSplash() async {
  // Start loading preferences immediately.
  final preferencesFuture = Future.wait([
    AppPreferences.getLanguage(),
    AppPreferences.isOnboardingCompleted(),
  ]);

  // Play the animation while preferences are loading.
  await _controller.forward();

  if (!mounted) return;

  // Wait only if preferences haven't finished loading.
  final preferences = await preferencesFuture;

  if (!mounted) return;

  final language = preferences[0] as String?;
  final onboardingCompleted = preferences[1] as bool;

  if (language == null) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => LanguageScreen(
          onContinue: widget.onLanguageChanged,
        ),
      ),
    );
  } else if (!onboardingCompleted) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const OnboardingScreen(),
      ),
    );
  } else {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const AuthScreen(),
      ),
    );
  }
}

  // Logo fades in slowly
  Widget buildLogo() {
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: _controller,
        curve: const Interval(
          0.05,
          0.45,
          curve: Curves.easeInOut,
        ),
      ),
      child: Image.asset(
        'assets/images/logo.png',
        width: 190,
        height: 190,
        fit: BoxFit.contain,
      ),
    );
  }

  // Rounded border draws progressively
  Widget buildAnimatedBox() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final progress = CurvedAnimation(
          parent: _controller,
          curve: const Interval(
            0.15,
            0.85,
            curve: Curves.easeInOut,
          ),
        ).value;

        return CustomPaint(
          painter: RoundedBoxPainter(
            progress: progress,
            color: const Color(0xFF014A46),
            strokeWidth: 3,
            radius: 35,
          ),
          child: SizedBox(
            width: 160,
            height: 160,
            child: Center(
              child: buildLogo(),
            ),
          ),
        );
      },
    );
  }

  // Text appears letter by letter
  Widget buildAnimatedText() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final progress = CurvedAnimation(
          parent: _controller,
          curve: const Interval(
            0.35,
            0.95,
            curve: Curves.easeInOut,
          ),
        ).value;

        final visibleLetters =
            (progress * municipalityName.length)
                .ceil()
                .clamp(0, municipalityName.length);

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(
            municipalityName.length,
            (index) {
              return AnimatedOpacity(
                opacity: index < visibleLetters ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                child: Text(
                  municipalityName[index],
                  style: GoogleFonts.righteous(
                    fontSize: 40,
                    color: const Color(0xFF014A46),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6F4EE),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            buildAnimatedBox(),

            const SizedBox(height: 15),

            buildAnimatedText(),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

// Animated rounded rectangle painter
class RoundedBoxPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double strokeWidth;
  final double radius;

  RoundedBoxPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );

    final path = Path()
      // Start at bottom-right
      ..moveTo(rect.right - radius, rect.bottom)

      // Draw bottom from right to left
      ..lineTo(rect.left + radius, rect.bottom)
      ..quadraticBezierTo(
        rect.left,
        rect.bottom,
        rect.left,
        rect.bottom - radius,
      )

      // Draw left side upward
      ..lineTo(rect.left, rect.top + radius)
      ..quadraticBezierTo(
        rect.left,
        rect.top,
        rect.left + radius,
        rect.top,
      )

      // Draw top from left to right
      ..lineTo(rect.right - radius, rect.top)
      ..quadraticBezierTo(
        rect.right,
        rect.top,
        rect.right,
        rect.top + radius,
      )

      // Draw right side downward
      ..lineTo(rect.right, rect.bottom - radius)
      ..quadraticBezierTo(
        rect.right,
        rect.bottom,
        rect.right - radius,
        rect.bottom,
      );

    final pathMetrics = path.computeMetrics();

    for (final metric in pathMetrics) {
      final animatedPath = metric.extractPath(
        0,
        metric.length * progress,
      );

      canvas.drawPath(animatedPath, paint);
    }
  }

  @override
  bool shouldRepaint(covariant RoundedBoxPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
