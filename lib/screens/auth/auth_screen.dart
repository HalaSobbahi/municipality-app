
import 'package:flutter/material.dart';

import '../../services/app_preferences.dart';
import '../main_navigation_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final Color primaryColor = const Color(0xFF014A46);
  final Color backgroundColor = const Color(0xFFE6F4EE);

  String _language = 'en';
  bool _isLoading = true;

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

  // Temporary navigation until authentication is implemented.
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
    final isArabic = _language == 'ar';

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : Directionality(
                textDirection: isArabic
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                child: Padding(
                  padding: const EdgeInsets.all(30),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.account_balance,
                        size: 90,
                        color: primaryColor,
                      ),

                      const SizedBox(height: 30),

                      Text(
                        isArabic ? 'مرحباً بكم' : 'Welcome',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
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
                          ),
                          onPressed: goToHome,
                          child: Text(
                            isArabic
                                ? 'إنشاء حساب'
                                : 'Create Account',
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
                            side: BorderSide(
                              color: primaryColor,
                            ),
                          ),
                          onPressed: goToHome,
                          child: Text(
                            isArabic
                                ? 'تسجيل الدخول'
                                : 'Log In',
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
