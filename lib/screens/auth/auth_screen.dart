
import 'package:flutter/material.dart';

import '../main_navigation_screen.dart';
import 'login_screen.dart';
import 'signup_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  static const Color _primaryColor = Color(0xFF014A46);
  static const Color _backgroundColor = Color(0xFFE6F4EE);

  bool _isNavigating = false;

  bool get _isArabic =>
      Localizations.localeOf(context).languageCode == 'ar';

  void _navigateTo(
    Widget screen, {
    bool replace = false,
  }) {
    if (_isNavigating) return;

    _isNavigating = true;

    final navigator = Navigator.of(context);

    final route = PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 180),
      reverseTransitionDuration: const Duration(milliseconds: 150),

      pageBuilder: (context, animation, secondaryAnimation) {
        return screen;
      },

      transitionsBuilder: (
        context,
        animation,
        secondaryAnimation,
        child,
      ) {
        final curvedAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );

        return FadeTransition(
          opacity: curvedAnimation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.025, 0),
              end: Offset.zero,
            ).animate(curvedAnimation),
            child: child,
          ),
        );
      },
    );

    final Future<void> navigation = replace
        ? navigator.pushReplacement(route)
        : navigator.push(route);

    navigation.whenComplete(() {
      _isNavigating = false;
    });
  }

  void _goToSignup() {
    _navigateTo(const SignupScreen());
  }

  void _goToLogin() {
    _navigateTo(const LoginScreen());
  }

  void _goToHome() {
    _navigateTo(
      const MainNavigationScreen(),
      replace: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = _isArabic;

    return Directionality(
      textDirection:
          isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: _backgroundColor,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 48,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.account_balance,
                        size: 85,
                        color: _primaryColor,
                      ),

                      const SizedBox(height: 28),

                      Text(
                        isArabic ? 'مرحباً بكم' : 'Welcome',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: _primaryColor,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        isArabic
                            ? 'انضموا إلى مجتمعنا وابقوا على تواصل مع بلديتكم.'
                            : 'Join our community and stay connected with your municipality.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.6,
                          color: Colors.black54,
                        ),
                      ),

                      const SizedBox(height: 45),

                      // Create Account
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed:
                              _isNavigating ? null : _goToSignup,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryColor,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            isArabic
                                ? 'إنشاء حساب'
                                : 'Create Account',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      // Log In
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: OutlinedButton(
                          onPressed:
                              _isNavigating ? null : _goToLogin,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _primaryColor,
                            side: const BorderSide(
                              color: _primaryColor,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            isArabic
                                ? 'تسجيل الدخول'
                                : 'Log In',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Continue as Guest
                      TextButton(
                        onPressed:
                            _isNavigating ? null : _goToHome,
                        style: TextButton.styleFrom(
                          foregroundColor: _primaryColor,
                        ),
                        child: Text(
                          isArabic
                              ? 'المتابعة كزائر'
                              : 'Continue as Guest',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
