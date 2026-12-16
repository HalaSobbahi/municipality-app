
import 'package:flutter/material.dart';
import '../../services/app_preferences.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final Color primaryColor = const Color(0xFF014A46);

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool obscurePassword = true;
  String _language = 'en';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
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

  Widget buildField({
    required String label,
    required String englishLabel,
    required String arabicLabel,
    required TextEditingController controller,
    bool isPassword = false,
    bool isEmail = false,
  }) {
    final isArabic = _language == 'ar';

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword && obscurePassword,
        keyboardType:
            isEmail ? TextInputType.emailAddress : TextInputType.text,
        textDirection: isEmail ? TextDirection.ltr : null,
        decoration: InputDecoration(
          labelText: isArabic ? arabicLabel : englishLabel,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          suffixIcon: isPassword
              ? IconButton(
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
                )
              : null,
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return isArabic
                ? 'هذا الحقل مطلوب'
                : 'This field is required';
          }

          if (isEmail && !value.contains('@')) {
            return isArabic
                ? 'يرجى إدخال بريد إلكتروني صحيح'
                : 'Enter a valid email';
          }

          if (isPassword && value.length < 6) {
            return isArabic
                ? 'يجب أن تتكون كلمة المرور من 6 أحرف على الأقل'
                : 'Password must be at least 6 characters';
          }

          return null;
        },
      ),
    );
  }

  void signup() {
    final isArabic = _language == 'ar';

    if (_formKey.currentState!.validate()) {
      if (passwordController.text != confirmPasswordController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isArabic
                  ? 'كلمتا المرور غير متطابقتين'
                  : 'Passwords do not match',
            ),
          ),
        );
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic
                ? 'واجهة إنشاء الحساب جاهزة! لم يتم ربط قاعدة البيانات بعد.'
                : 'Sign up UI completed! Backend not connected yet.',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = _language == 'ar';

    return Scaffold(
      backgroundColor: const Color(0xFFE6F4EE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE6F4EE),
        foregroundColor: primaryColor,
        elevation: 0,
        title: Text(
          isArabic ? 'إنشاء حساب' : 'Create Account',
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Directionality(
              textDirection:
                  isArabic ? TextDirection.rtl : TextDirection.ltr,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(25),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const SizedBox(height: 20),

                      Text(
                        isArabic
                            ? 'أنشئ حسابك'
                            : 'Create Your Account',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),

                      const SizedBox(height: 30),

                      buildField(
                        label: 'Full Name',
                        englishLabel: 'Full Name',
                        arabicLabel: 'الاسم الكامل',
                        controller: nameController,
                      ),

                      buildField(
                        label: 'Email',
                        englishLabel: 'Email',
                        arabicLabel: 'البريد الإلكتروني',
                        controller: emailController,
                        isEmail: true,
                      ),

                      buildField(
                        label: 'Password',
                        englishLabel: 'Password',
                        arabicLabel: 'كلمة المرور',
                        controller: passwordController,
                        isPassword: true,
                      ),

                      buildField(
                        label: 'Confirm Password',
                        englishLabel: 'Confirm Password',
                        arabicLabel: 'تأكيد كلمة المرور',
                        controller: confirmPasswordController,
                        isPassword: true,
                      ),

                      const SizedBox(height: 15),

                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: signup,
                          child: Text(
                            isArabic ? 'إنشاء الحساب' : 'Sign Up',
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
