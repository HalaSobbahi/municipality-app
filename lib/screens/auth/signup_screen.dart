
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/app_preferences.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  static const Color primaryColor = Color(0xFF014A46);
  static const Color backgroundColor = Color(0xFFE6F4EE);

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  String _language = 'en';

  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _acceptedTerms = false;

  XFile? _identityImage;

  bool get isArabic => _language == 'ar';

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

  // Select personal ID image from gallery
  Future<void> pickIdentityImage() async {
    try {
      final picker = ImagePicker();

      final image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image != null && mounted) {
        setState(() {
          _identityImage = image;
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic
                ? 'تعذر اختيار الصورة'
                : 'Unable to select image',
          ),
        ),
      );
    }
  }

  Widget buildField({
    required String englishLabel,
    required String arabicLabel,
    required TextEditingController controller,
    IconData? icon,
    bool isEmail = false,
    bool isPhone = false,
    bool isPassword = false,
    bool isConfirmPassword = false,
  }) {
    final label = isArabic ? arabicLabel : englishLabel;

    bool obscureText = false;

    if (isPassword) {
      obscureText = _obscurePassword;
    }

    if (isConfirmPassword) {
      obscureText = _obscureConfirmPassword;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: isEmail
            ? TextInputType.emailAddress
            : isPhone
                ? TextInputType.phone
                : TextInputType.text,
        textDirection: isEmail || isPhone
            ? TextDirection.ltr
            : null,
        autocorrect: !isEmail && !isPassword && !isPhone,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon != null ? Icon(icon) : null,
          suffixIcon: isPassword || isConfirmPassword
              ? IconButton(
                  icon: Icon(
                    obscureText
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                  onPressed: () {
                    setState(() {
                      if (isPassword) {
                        _obscurePassword = !_obscurePassword;
                      } else {
                        _obscureConfirmPassword =
                            !_obscureConfirmPassword;
                      }
                    });
                  },
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: primaryColor.withValues(alpha: 0.20),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: primaryColor,
              width: 1.5,
            ),
          ),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return isArabic
                ? 'هذا الحقل مطلوب'
                : 'This field is required';
          }

          if (isEmail &&
              !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                  .hasMatch(value.trim())) {
            return isArabic
                ? 'يرجى إدخال بريد إلكتروني صحيح'
                : 'Enter a valid email address';
          }

          if (isPhone) {
            final digits = value.replaceAll(
              RegExp(r'[^0-9]'),
              '',
            );

            if (digits.length < 8 || digits.length > 15) {
              return isArabic
                  ? 'يرجى إدخال رقم هاتف صحيح'
                  : 'Enter a valid phone number';
            }
          }

          if (isPassword && value.length < 8) {
            return isArabic
                ? 'يجب أن تتكون كلمة المرور من 8 أحرف على الأقل'
                : 'Password must be at least 8 characters';
          }

          if (isConfirmPassword &&
              value != passwordController.text) {
            return isArabic
                ? 'كلمتا المرور غير متطابقتين'
                : 'Passwords do not match';
          }

          return null;
        },
      ),
    );
  }

  Widget buildIdentityUpload() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isArabic ? 'صورة الهوية الشخصية' : 'Personal ID Image',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: primaryColor,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          isArabic
              ? 'يرجى تحميل صورة واضحة عن هويتك للتحقق من أنك من سكان كفردينس.'
              : 'Upload a clear photo of your personal ID to verify that you are a Kafardines resident.',
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade700,
            height: 1.5,
          ),
        ),

        const SizedBox(height: 12),

        InkWell(
          onTap: pickIdentityImage,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: primaryColor.withValues(alpha: 0.35),
                width: 1.2,
              ),
            ),
            child: _identityImage == null
                ? Column(
                    children: [
                      const Icon(
                        Icons.cloud_upload_outlined,
                        color: primaryColor,
                        size: 42,
                      ),

                      const SizedBox(height: 8),

                      Text(
                        isArabic
                            ? 'اضغط لتحميل صورة الهوية'
                            : 'Tap to upload your ID',
                        style: const TextStyle(
                          color: primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        isArabic
                            ? 'JPG أو PNG'
                            : 'JPG or PNG',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          File(_identityImage!.path),
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.contain,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.check_circle,
                            color: Colors.green,
                          ),

                          const SizedBox(width: 6),

                          Text(
                            isArabic
                                ? 'تم اختيار صورة الهوية'
                                : 'ID image selected',
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),

                      TextButton.icon(
                        onPressed: pickIdentityImage,
                        icon: const Icon(Icons.edit_outlined),
                        label: Text(
                          isArabic
                              ? 'تغيير الصورة'
                              : 'Change image',
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget buildVerificationNotice() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: primaryColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: primaryColor.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.verified_user_outlined,
            color: primaryColor,
            size: 28,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic
                      ? 'التحقق من هوية المواطنين'
                      : 'Citizen Verification Required',
                  style: const TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  isArabic
                      ? 'سيتم مراجعة طلبك من قبل البلدية قبل تفعيل حسابك.'
                      : 'Your registration will be reviewed by the municipality before your account is approved.',
                  style: TextStyle(
                    color: Colors.grey.shade800,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildTermsCheckbox() {
    return CheckboxListTile(
      value: _acceptedTerms,
      onChanged: (value) {
        setState(() {
          _acceptedTerms = value ?? false;
        });
      },
      activeColor: primaryColor,
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(
        isArabic
            ? 'أوافق على الشروط والأحكام وسياسة الخصوصية'
            : 'I agree to the Terms & Conditions and Privacy Policy',
        style: const TextStyle(
          fontSize: 12,
        ),
      ),
    );
  }

  Future<void> signup() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_identityImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic
                ? 'يرجى تحميل صورة الهوية الشخصية'
                : 'Please upload your personal ID image',
          ),
        ),
      );
      return;
    }

    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic
                ? 'يرجى الموافقة على الشروط والأحكام'
                : 'Please accept the Terms & Conditions',
          ),
        ),
      );
      return;
    }

    // Supabase authentication and ID upload
    // will be implemented in the next step.

    setState(() {
      _isSubmitting = true;
    });

    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isArabic
              ? 'واجهة التسجيل جاهزة. سيتم ربطها بقاعدة البيانات لاحقاً.'
              : 'Sign Up UI is ready. Backend will be connected next.',
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: backgroundColor,
        foregroundColor: primaryColor,
        elevation: 0,
        title: Text(
          isArabic ? 'إنشاء حساب' : 'Create Account',
        ),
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
                padding: const EdgeInsets.all(24),

                child: Form(
                  key: _formKey,

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 10),

                      Text(
                        isArabic
                            ? 'أنشئ حسابك'
                            : 'Create Your Account',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        isArabic
                            ? 'سجّل كمواطن من كفردينس'
                            : 'Register as a Kafardines resident',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 15,
                        ),
                      ),

                      const SizedBox(height: 24),

                      buildVerificationNotice(),

                      const SizedBox(height: 25),

                      buildField(
                        englishLabel: 'Full Name',
                        arabicLabel: 'الاسم الكامل',
                        controller: nameController,
                        icon: Icons.person_outline,
                      ),

                      buildField(
                        englishLabel: 'Phone Number',
                        arabicLabel: 'رقم الهاتف',
                        controller: phoneController,
                        icon: Icons.phone_outlined,
                        isPhone: true,
                      ),

                      buildField(
                        englishLabel: 'Email Address',
                        arabicLabel: 'البريد الإلكتروني',
                        controller: emailController,
                        icon: Icons.email_outlined,
                        isEmail: true,
                      ),

                      buildField(
                        englishLabel: 'Password',
                        arabicLabel: 'كلمة المرور',
                        controller: passwordController,
                        icon: Icons.lock_outline,
                        isPassword: true,
                      ),

                      buildField(
                        englishLabel: 'Confirm Password',
                        arabicLabel: 'تأكيد كلمة المرور',
                        controller: confirmPasswordController,
                        icon: Icons.lock_outline,
                        isConfirmPassword: true,
                      ),

                      const SizedBox(height: 8),

                      buildIdentityUpload(),

                      const SizedBox(height: 12),

                      buildTermsCheckbox(),

                      const SizedBox(height: 20),

                      SizedBox(
                        height: 55,

                        child: ElevatedButton(
                          onPressed:
                              _isSubmitting ? null : signup,

                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(14),
                            ),
                          ),

                          child: _isSubmitting
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : Text(
                                  isArabic
                                      ? 'إنشاء الحساب'
                                      : 'Sign Up',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
