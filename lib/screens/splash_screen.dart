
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
    with SingleTickerProviderStateMixin {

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
    await _controller.forward();

    if (!mounted) return;

    final language = await AppPreferences.getLanguage();

    final onboardingCompleted =
        await AppPreferences.isOnboardingCompleted();

    if (!mounted) return;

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

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget buildAnimatedText() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(
            municipalityName.length,
            (index) {
              final start = 0.35 + (index * 0.065);
              final end = start + 0.15;

              final animation = CurvedAnimation(
                parent: _controller,
                curve: Interval(
                  start,
                  end > 1.0 ? 1.0 : end,
                  curve: Curves.easeIn,
                ),
              );

              return Opacity(
                opacity: animation.value,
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
          mainAxisSize: MainAxisSize.min,
          children: [
            FadeTransition(
              opacity: CurvedAnimation(
                parent: _controller,
                curve: const Interval(0.0, 0.35),
              ),
              child: Image.asset(
                'assets/images/logo.png',
                width: 250,
                height: 250,
                fit: BoxFit.contain,
              ),
            ),

            const SizedBox(height: 5),

            buildAnimatedText(),
          ],
        ),
      ),
    );
  }
}
