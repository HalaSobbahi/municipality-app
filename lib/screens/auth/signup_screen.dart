
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  static const Color primaryColor = Color(0xFF014A46);
  static const Color backgroundColor = Color(0xFFE6F4EE);

  static const int maxImageSize = 5 * 1024 * 1024;

  final SupabaseClient supabase = Supabase.instance.client;

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  String? _createdUserId;

  XFile? _identityImage;
  Uint8List? _identityImageBytes;

  bool _isSubmitting = false;
  bool _isPickingImage = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _acceptedTerms = false;

  // Account exists, but its identity document still needs uploading.
  bool _registrationUploadPending = false;

  // Signup returned a user without an authenticated session.
  bool _accountCreatedWithoutSession = false;

  bool get isArabic =>
      Localizations.localeOf(context).languageCode == 'ar';

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    super.dispose();
  }

  // --------------------------------------------------
  // MESSAGES
  // --------------------------------------------------

  void showMessage(String english, String arabic) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(isArabic ? arabic : english),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> showInformationDialog({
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

  Future<void> showRegistrationSuccess() async {
    if (!mounted) return;

    await showInformationDialog(
      titleEnglish: 'Registration Submitted',
      titleArabic: 'تم إرسال طلب التسجيل',
      messageEnglish:
          'Your registration request has been submitted successfully.\n\n'
          'Kafardines Municipality will review your information and identity document.\n\n'
          'Your account is currently pending approval. You cannot access citizen services until your account is approved.\n\n'
          'You can continue using the application as a guest while waiting.',
      messageArabic:
          'تم إرسال طلب التسجيل بنجاح.\n\n'
          'ستقوم بلدية كفردينس بمراجعة معلوماتك وصورة هويتك.\n\n'
          'حسابك حالياً بانتظار الموافقة. لن تتمكن من استخدام خدمات المواطنين قبل الموافقة على حسابك.\n\n'
          'يمكنك متابعة استخدام التطبيق كضيف إلى حين ذلك.',
      icon: Icons.verified_user_outlined,
    );

    if (!mounted) return;

    Navigator.pop(context);
  }

  // --------------------------------------------------
  // PHONE NUMBER
  // --------------------------------------------------

  String convertToEnglishDigits(String value) {
    const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
    const persianDigits = '۰۱۲۳۴۵۶۷۸۹';

    for (int i = 0; i < 10; i++) {
      value = value.replaceAll(arabicDigits[i], '$i');
      value = value.replaceAll(persianDigits[i], '$i');
    }

    return value;
  }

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

  // --------------------------------------------------
  // IMAGE VALIDATION
  // --------------------------------------------------

  String? getImageExtension(String filename) {
    final parts = filename.toLowerCase().split('.');

    if (parts.length < 2) return null;

    final extension = parts.last;

    if (extension != 'jpg' &&
        extension != 'jpeg' &&
        extension != 'png') {
      return null;
    }

    return extension;
  }

  bool isValidImage({
    required Uint8List bytes,
    required String extension,
  }) {
    if (extension == 'jpg' || extension == 'jpeg') {
      return bytes.length >= 3 &&
          bytes[0] == 0xFF &&
          bytes[1] == 0xD8 &&
          bytes[2] == 0xFF;
    }

    if (extension == 'png') {
      return bytes.length >= 8 &&
          bytes[0] == 0x89 &&
          bytes[1] == 0x50 &&
          bytes[2] == 0x4E &&
          bytes[3] == 0x47 &&
          bytes[4] == 0x0D &&
          bytes[5] == 0x0A &&
          bytes[6] == 0x1A &&
          bytes[7] == 0x0A;
    }

    return false;
  }

  Future<void> pickIdentityImage() async {
    if (_isPickingImage || _isSubmitting) return;

    setState(() {
      _isPickingImage = true;
    });

    try {
      final picker = ImagePicker();

      final image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 2000,
        maxHeight: 2000,
      );

      if (image == null || !mounted) return;

      final extension = getImageExtension(image.name);

      if (extension == null) {
        showMessage(
          'Please select a JPG or PNG image.',
          'يرجى اختيار صورة بصيغة JPG أو PNG.',
        );
        return;
      }

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      if (bytes.isEmpty || bytes.length > maxImageSize) {
        showMessage(
          'Image must be smaller than 5 MB.',
          'يجب ألا يتجاوز حجم الصورة 5 ميغابايت.',
        );
        return;
      }

      if (!isValidImage(
        bytes: bytes,
        extension: extension,
      )) {
        showMessage(
          'The selected file is not a valid JPG or PNG image.',
          'الملف المحدد ليس صورة JPG أو PNG صالحة.',
        );
        return;
      }

      setState(() {
        _identityImage = image;
        _identityImageBytes = bytes;
      });
    } catch (e) {
      debugPrint('Image picker failed.');

      showMessage(
        'Unable to select image. Please try again.',
        'تعذر اختيار الصورة. يرجى المحاولة مجدداً.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPickingImage = false;
        });
      }
    }
  }

  // --------------------------------------------------
  // ID DOCUMENT UPLOAD
  // --------------------------------------------------

  Future<void> uploadIdentityImage(String userId) async {
    final image = _identityImage;
    final imageBytes = _identityImageBytes;

    if (image == null || imageBytes == null) {
      throw Exception('Identity image is missing.');
    }

    // Confirm that the current authenticated user owns this upload.
    final currentUser = supabase.auth.currentUser;

    if (currentUser == null || currentUser.id != userId) {
      throw Exception('Authenticated user does not match upload owner.');
    }

    if (imageBytes.isEmpty || imageBytes.length > maxImageSize) {
      throw Exception('Invalid image size.');
    }

    final extension = getImageExtension(image.name);

    if (extension == null ||
        !isValidImage(
          bytes: imageBytes,
          extension: extension,
        )) {
      throw Exception('Invalid identity image.');
    }

    final contentType =
        extension == 'png' ? 'image/png' : 'image/jpeg';

    // Each user gets a separate folder.
    final storagePath = '$userId/identity.$extension';

    await supabase.storage
        .from('identity-documents')
        .uploadBinary(
          storagePath,
          imageBytes,
          fileOptions: FileOptions(
            contentType: contentType,
            upsert: true,
          ),
        );
  }

  // --------------------------------------------------
  // COMPLETE REGISTRATION
  // --------------------------------------------------

  // This method does NOT change _isSubmitting.
  // The signup() method controls the submission state.
  Future<void> completeIdentityUpload() async {
    final userId = _createdUserId;

    if (userId == null) {
      throw Exception('Created account ID is missing.');
    }

    final currentUser = supabase.auth.currentUser;

    if (currentUser == null || currentUser.id != userId) {
      throw Exception('Authenticated session is missing or invalid.');
    }

    await uploadIdentityImage(userId);

    if (!mounted) return;

    setState(() {
      _registrationUploadPending = false;
    });

    // The account must remain pending until municipality approval.
    // Sign out after successfully uploading the document.
    try {
      await supabase.auth.signOut();
    } catch (e) {
      // Database RLS must still prevent unauthorized access.
      debugPrint('Sign out after registration failed.');
    }

    if (!mounted) return;

    await showRegistrationSuccess();
  }

  // --------------------------------------------------
  // ERROR HANDLING
  // --------------------------------------------------

  void showGenericSignupError() {
    showMessage(
      'Unable to complete registration. Please check your information and try again.',
      'تعذر إكمال التسجيل. يرجى التحقق من المعلومات والمحاولة مجدداً.',
    );
  }

  void handleUploadFailure() {
    final currentUser = supabase.auth.currentUser;

    if (_createdUserId != null &&
        currentUser != null &&
        currentUser.id == _createdUserId) {
      setState(() {
        _registrationUploadPending = true;
      });

      showMessage(
        'Your account was created, but the ID upload failed. Please tap Retry ID Upload.',
        'تم إنشاء حسابك، لكن فشل تحميل صورة الهوية. يرجى الضغط على إعادة تحميل صورة الهوية.',
      );
    } else {
      showMessage(
        'The registration could not be completed. Please contact the municipality.',
        'تعذر إكمال التسجيل. يرجى التواصل مع البلدية.',
      );
    }
  }

  // --------------------------------------------------
  // SIGNUP
  // --------------------------------------------------

  Future<void> signup() async {
    if (_isSubmitting || _isPickingImage) return;

    // ----------------------------------------------
    // RETRY EXISTING ACCOUNT'S ID UPLOAD
    // ----------------------------------------------

    if (_registrationUploadPending) {
      setState(() {
        _isSubmitting = true;
      });

      try {
        await completeIdentityUpload();
      } on StorageException catch (e) {
        debugPrint('Identity document upload failed: ${e.message}');

        if (mounted) {
          handleUploadFailure();
        }
      } catch (e) {
        debugPrint('Identity upload could not be completed.');

        if (mounted) {
          handleUploadFailure();
        }
      } finally {
        if (mounted) {
          setState(() {
            _isSubmitting = false;
          });
        }
      }

      return;
    }

    // ----------------------------------------------
    // ACCOUNT CREATED WITHOUT SESSION
    // ----------------------------------------------

    if (_accountCreatedWithoutSession) {
      showMessage(
        'Your account was created, but registration could not be completed. Please contact the municipality.',
        'تم إنشاء حسابك، لكن تعذر إكمال التسجيل. يرجى التواصل مع البلدية.',
      );
      return;
    }

    // ----------------------------------------------
    // VALIDATE FORM
    // ----------------------------------------------

    if (!_formKey.currentState!.validate()) return;

    if (_identityImage == null || _identityImageBytes == null) {
      showMessage(
        'Please upload your personal ID image.',
        'يرجى تحميل صورة الهوية الشخصية.',
      );
      return;
    }

    if (!_acceptedTerms) {
      showMessage(
        'Please accept the Terms & Conditions and Privacy Policy.',
        'يرجى الموافقة على الشروط والأحكام وسياسة الخصوصية.',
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

    // ----------------------------------------------
    // CREATE ACCOUNT
    // ----------------------------------------------

    setState(() {
      _isSubmitting = true;
    });

    try {
      final response = await supabase.auth.signUp(
        email: emailController.text.trim().toLowerCase(),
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

      _createdUserId = user.id;

      // This flow expects email confirmation to be disabled.
      // Without a session, the app cannot upload the private ID document.
      if (response.session == null) {
        if (!mounted) return;

        setState(() {
          _accountCreatedWithoutSession = true;
        });

        showMessage(
          'Your account was created, but no authenticated session was returned. Please contact the municipality to complete registration.',
          'تم إنشاء حسابك، لكن لم يتم إنشاء جلسة مصادقة. يرجى التواصل مع البلدية لإكمال التسجيل.',
        );

        return;
      }

      // --------------------------------------------
      // UPLOAD ID DOCUMENT
      // --------------------------------------------

      await completeIdentityUpload();
    } on AuthException catch (e) {
      // Do not reveal whether an email address exists.
      debugPrint('Signup authentication failed: ${e.message}');

      if (!mounted) return;

      showGenericSignupError();
    } on StorageException catch (e) {
      debugPrint('Identity document upload failed: ${e.message}');

      if (!mounted) return;

      handleUploadFailure();
    } catch (e) {
      debugPrint('Signup could not be completed.');

      if (!mounted) return;

      // If the account exists and the session is still active,
      // allow the user to retry the document upload.
      final currentUser = supabase.auth.currentUser;

      if (_createdUserId != null &&
          currentUser != null &&
          currentUser.id == _createdUserId) {
        handleUploadFailure();
      } else {
        showGenericSignupError();
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  // --------------------------------------------------
  // FORM FIELDS
  // --------------------------------------------------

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

    final forceLtr = isPhone || isEmail;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Directionality(
        textDirection: forceLtr
            ? TextDirection.ltr
            : (isArabic ? TextDirection.rtl : TextDirection.ltr),
        child: TextFormField(
          controller: controller,
          enabled: !_isSubmitting && !_registrationUploadPending,
          obscureText: obscureText,
          keyboardType: isEmail
              ? TextInputType.emailAddress
              : isPhone
                  ? TextInputType.phone
                  : isPassword || isConfirmPassword
                      ? TextInputType.visiblePassword
                      : TextInputType.text,
          textCapitalization:
              isEmail || isPassword || isPhone
                  ? TextCapitalization.none
                  : TextCapitalization.words,
          textDirection: forceLtr
              ? TextDirection.ltr
              : (isArabic ? TextDirection.rtl : TextDirection.ltr),
          textAlign: forceLtr ? TextAlign.left : TextAlign.start,
          autocorrect: !isEmail && !isPassword && !isPhone,
          enableSuggestions: !isPassword && !isConfirmPassword,
          decoration: InputDecoration(
            labelText: label,
            hintText: isPhone ? '+961 03 123 456' : null,
            prefixIcon: icon != null ? Icon(icon) : null,
            suffixIcon: isPassword || isConfirmPassword
                ? IconButton(
                    icon: Icon(
                      obscureText
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    onPressed: _isSubmitting
                        ? null
                        : () {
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

            if (!isEmail &&
                !isPhone &&
                !isPassword &&
                !isConfirmPassword &&
                value.trim().length < 2) {
              return isArabic
                  ? 'يرجى إدخال الاسم الكامل'
                  : 'Please enter your full name';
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

  // --------------------------------------------------
  // ID UPLOAD WIDGET
  // --------------------------------------------------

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
          onTap: _isSubmitting ||
                  _isPickingImage ||
                  _registrationUploadPending
              ? null
              : pickIdentityImage,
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
            child: _isPickingImage
                ? const Center(
                    child: CircularProgressIndicator(
                      color: primaryColor,
                    ),
                  )
                : _identityImageBytes == null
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
                              cacheWidth: 1200,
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
                          if (!_registrationUploadPending)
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

  // --------------------------------------------------
  // VERIFICATION NOTICE
  // --------------------------------------------------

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

  // --------------------------------------------------
  // TERMS
  // --------------------------------------------------

  Widget buildTermsCheckbox() {
    return CheckboxListTile(
      value: _acceptedTerms,
      onChanged: _isSubmitting || _registrationUploadPending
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

  // --------------------------------------------------
  // BUILD
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final arabic = isArabic;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        foregroundColor: primaryColor,
        elevation: 0,
        title: Text(
          arabic ? 'إنشاء حساب' : 'Create Account',
        ),
      ),
      body: Directionality(
        textDirection:
            arabic ? TextDirection.rtl : TextDirection.ltr,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 10),
                Text(
                  arabic ? 'أنشئ حسابك' : 'Create Your Account',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  arabic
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
                    onPressed: _isSubmitting ||
                            _accountCreatedWithoutSession
                        ? null
                        : signup,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                          primaryColor.withValues(alpha: 0.6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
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
                            _registrationUploadPending
                                ? (arabic
                                    ? 'إعادة تحميل صورة الهوية'
                                    : 'Retry ID Upload')
                                : _accountCreatedWithoutSession
                                    ? (arabic
                                        ? 'التسجيل غير مكتمل'
                                        : 'Registration Incomplete')
                                    : (arabic
                                        ? 'إنشاء الحساب'
                                        : 'Sign Up'),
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
