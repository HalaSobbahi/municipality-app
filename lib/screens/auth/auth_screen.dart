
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

  Future<void> _navigateTo(Widget screen, {
    bool replace = false,
  }) async {
    if (_isNavigating) return;

    setState(() {
      _isNavigating = true;
    });

    try {
      final route = MaterialPageRoute(
        builder: (_) => screen,
      );

      if (replace) {
        await Navigator.of(context).pushReplacement(route);
      } else {
        await Navigator.of(context).push(route);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isNavigating = false;
        });
      }
    }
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
    return Directionality(
      textDirection: _isArabic
          ? TextDirection.rtl
          : TextDirection.ltr,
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
                        _isArabic ? 'مرحباً بكم' : 'Welcome',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: _primaryColor,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        _isArabic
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

                      // Create account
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
                            _isArabic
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

                      // Login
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
                            _isArabic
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

                      // Guest access
                      TextButton(
                        onPressed:
                            _isNavigating ? null : _goToHome,
                        style: TextButton.styleFrom(
                          foregroundColor: _primaryColor,
                        ),
                        child: Text(
                          _isArabic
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
