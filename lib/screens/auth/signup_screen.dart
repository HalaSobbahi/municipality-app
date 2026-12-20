
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/app_preferences.dart';
import 'login_screen.dart';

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

  final SupabaseClient supabase = Supabase.instance.client;

  String _language = 'en';

  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _acceptedTerms = false;

  XFile? _identityImage;
  Uint8List? _identityImageBytes;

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

  void showMessage(String english, String arabic) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isArabic ? arabic : english),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void showPhoneAlreadyRegistered() {
    showMessage(
      'This phone number is already registered. Please use another phone number.',
      'رقم الهاتف هذا مسجّل مسبقاً. يرجى استخدام رقم هاتف آخر.',
    );
  }

  // Show a message FIRST, then navigate to LoginScreen
  // only after the user presses OK.
  Future<void> showEmailAlreadyRegistered() async {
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
          icon: const Icon(
            Icons.email_outlined,
            color: primaryColor,
            size: 48,
          ),
          title: Text(
            isArabic
                ? 'البريد الإلكتروني مسجّل مسبقاً'
                : 'Email Already Registered',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            isArabic
                ? 'هذا البريد الإلكتروني مستخدم مسبقاً. يرجى تسجيل الدخول باستخدام حسابك الحالي.'
                : 'This email address is already registered. Please log in using your existing account.',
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
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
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

    // Navigate only after the dialog has been closed by pressing OK.
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => LoginScreen(
          initialEmail: emailController.text.trim(),
        ),
      ),
    );
  }

  // Convert Arabic and Persian numerals into English digits.
  String convertToEnglishDigits(String value) {
    const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
    const persianDigits = '۰۱۲۳۴۵۶۷۸۹';

    for (int i = 0; i < 10; i++) {
      value = value.replaceAll(arabicDigits[i], '$i');
      value = value.replaceAll(persianDigits[i], '$i');
    }

    return value;
  }

  // Normalize international phone numbers.
  String? normalizePhoneNumber(String value) {
    String phone = convertToEnglishDigits(value.trim());

    phone = phone.replaceAll(RegExp(r'[\s\-().]'), '');

    if (phone.startsWith('00')) {
      phone = '+${phone.substring(2)}';
    } else if (!phone.startsWith('+')) {
      phone = '+$phone';
    }

    if (!RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(phone)) {
      return null;
    }

    return phone;
  }

  // Show registration result.
  Future<void> showRegistrationDialog({
    required String titleEnglish,
    required String titleArabic,
    required String messageEnglish,
    required String messageArabic,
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
          icon: const Icon(
            Icons.verified_user_outlined,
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
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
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

    if (!mounted) return;

    Navigator.pop(context);
  }

  Future<void> pickIdentityImage() async {
    try {
      final picker = ImagePicker();

      final image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      if (bytes.length > 5 * 1024 * 1024) {
        showMessage(
          'Image must be smaller than 5 MB.',
          'يجب ألا يتجاوز حجم الصورة 5 ميغابايت.',
        );
        return;
      }

      final extension = image.name.split('.').last.toLowerCase();

      if (!['jpg', 'jpeg', 'png'].contains(extension)) {
        showMessage(
          'Please select a JPG or PNG image.',
          'يرجى اختيار صورة بصيغة JPG أو PNG.',
        );
        return;
      }

      setState(() {
        _identityImage = image;
        _identityImageBytes = bytes;
      });
    } catch (e) {
      showMessage(
        'Unable to select image.',
        'تعذر اختيار الصورة.',
      );

      debugPrint('Image picker error: $e');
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

    final bool forceLtr = isPhone || isEmail;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Directionality(
        textDirection: forceLtr
            ? TextDirection.ltr
            : (isArabic ? TextDirection.rtl : TextDirection.ltr),
        child: TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: isEmail
              ? TextInputType.emailAddress
              : isPhone
                  ? TextInputType.phone
                  : TextInputType.text,
          textDirection: forceLtr
              ? TextDirection.ltr
              : (isArabic ? TextDirection.rtl : TextDirection.ltr),
          textAlign: forceLtr ? TextAlign.left : TextAlign.start,
          autocorrect: !isEmail && !isPassword && !isPhone,
          decoration: InputDecoration(
            labelText: label,
            hintText: isPhone ? '+961 543 321 313' : null,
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

            if (isPhone && normalizePhoneNumber(value) == null) {
              return isArabic
                  ? 'يرجى إدخال رقم دولي صحيح مع رمز البلد'
                  : 'Enter a valid international number with country code';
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
          onTap: _isSubmitting ? null : pickIdentityImage,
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
            child: _identityImageBytes == null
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
                        isArabic ? 'JPG أو PNG' : 'JPG or PNG',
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
                        child: Image.memory(
                          _identityImageBytes!,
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
                        onPressed: _isSubmitting
                            ? null
                            : pickIdentityImage,
                        icon: const Icon(Icons.edit_outlined),
                        label: Text(
                          isArabic ? 'تغيير الصورة' : 'Change image',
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
                      ? 'ستقوم بلدية كفردينس بمراجعة معلوماتك وصورة هويتك قبل الموافقة على حسابك. يمكنك استخدام التطبيق كضيف إلى حين الموافقة.'
                      : 'Kafardines Municipality will review your information and ID before approving your account. You can use the application as a guest while waiting for approval.',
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
      onChanged: _isSubmitting
          ? null
          : (value) {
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
        style: const TextStyle(fontSize: 12),
      ),
    );
  }

  // Upload the ID to the private Supabase Storage bucket.
  Future<void> uploadIdentityImage(String userId) async {
    if (_identityImage == null || _identityImageBytes == null) {
      throw Exception('Identity image is missing.');
    }

    final extension =
        _identityImage!.name.split('.').last.toLowerCase();

    final contentType =
        extension == 'png' ? 'image/png' : 'image/jpeg';

    final storagePath = '$userId/identity.$extension';

    await supabase.storage
        .from('identity-documents')
        .uploadBinary(
          storagePath,
          _identityImageBytes!,
          fileOptions: FileOptions(
            contentType: contentType,
          ),
        );
  }

  // Handle authentication errors.
  Future<void> handleSignupError(String message) async {
    final error = message.toLowerCase();

    debugPrint('Signup AuthException: $message');

    // Existing email: show dialog before opening LoginScreen.
    if (error.contains('already registered') ||
        error.contains('user already exists') ||
        error.contains('already been registered')) {
      await showEmailAlreadyRegistered();
      return;
    }

    // Duplicate phone number.
    if (error.contains('profiles_phone_unique') ||
        error.contains('duplicate key') ||
        error.contains('unique constraint') ||
        error.contains('phone_already_registered') ||
        error.contains('database error saving new user')) {
      showPhoneAlreadyRegistered();
      return;
    }

    showMessage(
      'Unable to create your account. Please check your information and try again.',
      'تعذر إنشاء حسابك. يرجى التحقق من المعلومات والمحاولة مجدداً.',
    );
  }

  Future<void> signup() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_identityImage == null) {
      showMessage(
        'Please upload your personal ID image.',
        'يرجى تحميل صورة الهوية الشخصية.',
      );
      return;
    }

    if (!_acceptedTerms) {
      showMessage(
        'Please accept the Terms & Conditions.',
        'يرجى الموافقة على الشروط والأحكام.',
      );
      return;
    }

    final normalizedPhone =
        normalizePhoneNumber(phoneController.text);

    if (normalizedPhone == null) {
      showMessage(
        'Please enter a valid international phone number.',
        'يرجى إدخال رقم هاتف دولي صحيح.',
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final response = await supabase.auth.signUp(
        email: emailController.text.trim(),
        password: passwordController.text,
        data: {
          'full_name': nameController.text.trim(),
          'phone': normalizedPhone,
        },
      );

      final user = response.user;

      if (user == null) {
        throw Exception('Supabase did not return a user.');
      }

      if (response.session != null) {
        // Upload ID before submitting the request for review.
        await uploadIdentityImage(user.id);

        // Sign out immediately. Citizen must wait for approval.
        await supabase.auth.signOut();

        if (!mounted) return;

        await showRegistrationDialog(
          titleEnglish: 'Registration Submitted',
          titleArabic: 'تم إرسال طلب التسجيل',
          messageEnglish:
              'Your registration request has been submitted successfully.\n\nKafardines Municipality will review your information and identity document. Your account is currently pending approval.\n\nYou cannot access citizen services until your account is approved. You can continue using the application as a guest while waiting.',
          messageArabic:
              'تم إرسال طلب التسجيل بنجاح.\n\nستقوم بلدية كفردينس بمراجعة معلوماتك وصورة هويتك. حسابك حالياً بانتظار الموافقة.\n\nلن تتمكن من استخدام خدمات المواطنين قبل الموافقة على حسابك. يمكنك متابعة استخدام التطبيق كضيف إلى حين ذلك.',
        );
      } else {
        await showRegistrationDialog(
          titleEnglish: 'Registration Incomplete',
          titleArabic: 'التسجيل غير مكتمل',
          messageEnglish:
              'Your account was created, but your ID document could not be uploaded. Your registration request has not been fully submitted. Please contact the municipality before trying again.',
          messageArabic:
              'تم إنشاء حسابك، لكن تعذر تحميل صورة هويتك. لم يكتمل إرسال طلب التسجيل. يرجى التواصل مع البلدية قبل إعادة المحاولة.',
        );
      }
    } on AuthException catch (e) {
      await handleSignupError(e.message);
    } on StorageException catch (e) {
      debugPrint('Supabase storage error: ${e.message}');

      showMessage(
        'Your account was created, but ID upload failed. Please contact the municipality.',
        'تم إنشاء حسابك، لكن فشل تحميل صورة الهوية. يرجى التواصل مع البلدية.',
      );
    } catch (e) {
      debugPrint('Signup error: $e');

      final error = e.toString().toLowerCase();

      if (error.contains('profiles_phone_unique') ||
          error.contains('duplicate key') ||
          error.contains('unique constraint') ||
          error.contains('phone_already_registered') ||
          error.contains('database error saving new user')) {
        showPhoneAlreadyRegistered();
      } else {
        showMessage(
          'Something went wrong. Please try again.',
          'حدث خطأ ما. يرجى المحاولة مجدداً.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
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
              textDirection: isArabic
                  ? TextDirection.rtl
                  : TextDirection.ltr,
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
                          onPressed: _isSubmitting ? null : signup,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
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
