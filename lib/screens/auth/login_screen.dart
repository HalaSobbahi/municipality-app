
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/app_preferences.dart';
import '../main_navigation_screen.dart';

class LoginScreen extends StatefulWidget {
  final String? initialEmail;

  const LoginScreen({
    super.key,
    this.initialEmail,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  static const Color primaryColor = Color(0xFF014A46);
  static const Color backgroundColor = Color(0xFFE6F4EE);

  final SupabaseClient supabase = Supabase.instance.client;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool obscurePassword = true;
  bool _isLoading = true;
  bool _isSubmitting = false;

  String _language = 'en';

  bool get isArabic => _language == 'ar';

  @override
  void initState() {
    super.initState();

    // Automatically fill the email received from SignupScreen.
    emailController.text = widget.initialEmail ?? '';

    loadLanguage();
  }

  Future<void> loadLanguage() async {
    final savedLanguage = await AppPreferences.getLanguage();

    if (!mounted) return;

    setState(() {
      _language = savedLanguage ?? 'en';
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void showMessage(String english, String arabic) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isArabic ? arabic : english),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> showStatusDialog({
    required String titleEnglish,
    required String titleArabic,
    required String messageEnglish,
    required String messageArabic,
    IconData icon = Icons.info_outline,
  }) async {
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          icon: Icon(
            icon,
            color: primaryColor,
            size: 48,
          ),
          title: Text(
            isArabic ? titleArabic : titleEnglish,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            isArabic ? messageArabic : messageEnglish,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              height: 1.6,
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(dialogContext),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(isArabic ? 'حسناً' : 'OK'),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final response = await supabase.auth.signInWithPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      final user = response.user;

      if (user == null) {
        throw Exception('User not found.');
      }

      final profile = await supabase
          .from('profiles')
          .select('approval_status, rejection_reason')
          .eq('id', user.id)
          .maybeSingle();

      if (profile == null) {
        await supabase.auth.signOut();

        showMessage(
          'Your profile could not be found. Please contact the municipality.',
          'تعذر العثور على ملفك الشخصي. يرجى التواصل مع البلدية.',
        );
        return;
      }

      final status = profile['approval_status'] as String?;
      final rejectionReason = profile['rejection_reason'] as String?;

      // APPROVED: allow login.
      if (status == 'approved') {
        if (!mounted) return;

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => const MainNavigationScreen(),
          ),
          (route) => false,
        );

        return;
      }

      // PENDING: deny login.
      if (status == 'pending') {
        await supabase.auth.signOut();

        await showStatusDialog(
          titleEnglish: 'Approval Pending',
          titleArabic: 'الحساب بانتظار الموافقة',
          messageEnglish:
              'Your registration is still being reviewed by Kafardines Municipality.\n\nYou cannot log in or access citizen services until your account is approved.\n\nYou can continue using the application as a guest while waiting.',
          messageArabic:
              'لا يزال طلب تسجيلك قيد المراجعة من قبل بلدية كفردينس.\n\nلا يمكنك تسجيل الدخول أو استخدام خدمات المواطنين قبل الموافقة على حسابك.\n\nيمكنك متابعة استخدام التطبيق كضيف إلى حين ذلك.',
          icon: Icons.hourglass_top_rounded,
        );

        return;
      }

      // REJECTED: deny login.
      if (status == 'rejected') {
        await supabase.auth.signOut();

        final reason = rejectionReason?.trim();

        await showStatusDialog(
          titleEnglish: 'Registration Rejected',
          titleArabic: 'تم رفض طلب التسجيل',
          messageEnglish: reason == null || reason.isEmpty
              ? 'Unfortunately, your registration request was rejected by Kafardines Municipality.\n\nPlease contact the municipality for more information.'
              : 'Your registration request was rejected.\n\nReason: $reason\n\nPlease contact the municipality if you need further assistance.',
          messageArabic: reason == null || reason.isEmpty
              ? 'نأسف لإبلاغك بأنه تم رفض طلب تسجيلك من قبل بلدية كفردينس.\n\nيرجى التواصل مع البلدية للحصول على مزيد من المعلومات.'
              : 'تم رفض طلب تسجيلك.\n\nالسبب: $reason\n\nيرجى التواصل مع البلدية إذا كنت بحاجة إلى مزيد من المعلومات.',
          icon: Icons.cancel_outlined,
        );

        return;
      }

      // SUSPENDED: deny login.
      if (status == 'suspended') {
        await supabase.auth.signOut();

        await showStatusDialog(
          titleEnglish: 'Account Suspended',
          titleArabic: 'الحساب معلّق',
          messageEnglish:
              'Your account has been suspended by Kafardines Municipality.\n\nPlease contact the municipality for more information.',
          messageArabic:
              'تم تعليق حسابك من قبل بلدية كفردينس.\n\nيرجى التواصل مع البلدية للحصول على مزيد من المعلومات.',
          icon: Icons.block_outlined,
        );

        return;
      }

      // UNKNOWN STATUS: deny login.
      await supabase.auth.signOut();

      showMessage(
        'Your account status could not be verified. Please contact the municipality.',
        'تعذر التحقق من حالة حسابك. يرجى التواصل مع البلدية.',
      );
    } on AuthException catch (e) {
      debugPrint('Login authentication error: ${e.message}');

      showMessage(
        'Invalid email or password. Please try again.',
        'البريد الإلكتروني أو كلمة المرور غير صحيحة. يرجى المحاولة مجدداً.',
      );
    } catch (e) {
      debugPrint('Login error: $e');

      if (supabase.auth.currentUser != null) {
        try {
          await supabase.auth.signOut();
        } catch (signOutError) {
          debugPrint('Sign out error: $signOutError');
        }
      }

      showMessage(
        'Unable to verify your account. Please try again later.',
        'تعذر التحقق من حسابك. يرجى المحاولة لاحقاً.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> resetPassword() async {
    final email = emailController.text.trim();

    if (email.isEmpty ||
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      showMessage(
        'Enter your email address first.',
        'يرجى إدخال بريدك الإلكتروني أولاً.',
      );
      return;
    }

    try {
      await supabase.auth.resetPasswordForEmail(email);

      showMessage(
        'Password reset instructions have been sent to your email.',
        'تم إرسال تعليمات إعادة تعيين كلمة المرور إلى بريدك الإلكتروني.',
      );
    } on AuthException catch (e) {
      debugPrint('Password reset error: ${e.message}');

      showMessage(
        'Unable to send the password reset email. Please try again.',
        'تعذر إرسال رسالة إعادة تعيين كلمة المرور. يرجى المحاولة مجدداً.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = _language == 'ar';

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        foregroundColor: primaryColor,
        elevation: 0,
        title: Text(isArabic ? 'تسجيل الدخول' : 'Log In'),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: primaryColor,
              ),
            )
          : Directionality(
              textDirection:
                  isArabic ? TextDirection.rtl : TextDirection.ltr,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(25),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const SizedBox(height: 35),
                      const Icon(
                        Icons.account_circle,
                        size: 90,
                        color: primaryColor,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        isArabic ? 'مرحباً بعودتكم!' : 'Welcome Back!',
                        style: const TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                      const SizedBox(height: 35),

                      // EMAIL
                      TextFormField(
                        controller: emailController,
                        textDirection: TextDirection.ltr,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText:
                              isArabic ? 'البريد الإلكتروني' : 'Email',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return isArabic
                                ? 'يرجى إدخال البريد الإلكتروني'
                                : 'Please enter your email';
                          }

                          if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                              .hasMatch(value.trim())) {
                            return isArabic
                                ? 'يرجى إدخال بريد إلكتروني صحيح'
                                : 'Enter a valid email';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      // PASSWORD
                      TextFormField(
                        controller: passwordController,
                        obscureText: obscurePassword,
                        decoration: InputDecoration(
                          labelText:
                              isArabic ? 'كلمة المرور' : 'Password',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () {
                              setState(() {
                                obscurePassword = !obscurePassword;
                              });
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return isArabic
                                ? 'يرجى إدخال كلمة المرور'
                                : 'Please enter your password';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 12),

                      // FORGOT PASSWORD
                      Align(
                        alignment: isArabic
                            ? Alignment.centerLeft
                            : Alignment.centerRight,
                        child: TextButton(
                          onPressed: _isSubmitting ? null : resetPassword,
                          child: Text(
                            isArabic
                                ? 'نسيت كلمة المرور؟'
                                : 'Forgot Password?',
                            style: const TextStyle(color: primaryColor),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // LOGIN BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: _isSubmitting ? null : login,
                          child: _isSubmitting
                              ? const SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  isArabic ? 'تسجيل الدخول' : 'Log In',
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
