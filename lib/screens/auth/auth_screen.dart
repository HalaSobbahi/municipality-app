
import 'package:flutter/material.dart';

import '../../services/app_preferences.dart';
import '../main_navigation_screen.dart';
import 'signup_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  static const Color primaryColor = Color(0xFF014A46);
  static const Color backgroundColor = Color(0xFFE6F4EE);

  String _language = 'en';
  bool _isLoading = true;

  bool get isArabic => _language == 'ar';

  @override
  void initState() {
    super.initState();
    loadLanguage();
  }

  Future<void> loadLanguage() async {
    try {
      final savedLanguage = await AppPreferences.getLanguage();

      if (!mounted) return;

      setState(() {
        _language = savedLanguage ?? 'en';
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
    }
  }

  // Navigate to Sign Up screen
  void goToSignup() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SignupScreen(),
      ),
    );
  }

  // Temporary navigation for Log In
  void goToLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const MainNavigationScreen(),
      ),
    );
  }

  // Continue as Guest
  void goToHome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const MainNavigationScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: primaryColor,
                ),
              )
            : Directionality(
                textDirection:
                    isArabic ? TextDirection.rtl : TextDirection.ltr,

                child: Padding(
                  padding: const EdgeInsets.all(30),

                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Municipality Icon
                      const Icon(
                        Icons.account_balance,
                        size: 90,
                        color: primaryColor,
                      ),

                      const SizedBox(height: 30),

                      // Welcome Title
                      Text(
                        isArabic ? 'مرحباً بكم' : 'Welcome',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Welcome Description
                      Text(
                        isArabic
                            ? 'انضموا إلى مجتمعنا وابقوا على تواصل مع بلديتكم.'
                            : 'Join our community and stay connected with your municipality.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black54,
                        ),
                      ),

                      const SizedBox(height: 50),

                      // Create Account Button
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),

                          onPressed: goToSignup,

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

                      // Log In Button
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: primaryColor,
                            side: const BorderSide(
                              color: primaryColor,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),

                          onPressed: goToLogin,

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

                      // Continue as Guest Button
                      TextButton(
                        onPressed: goToHome,
                        style: TextButton.styleFrom(
                          foregroundColor: primaryColor,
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
              ),
      ),
    );
  }
}
