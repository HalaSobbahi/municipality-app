
import 'package:flutter/material.dart';

import '../services/app_preferences.dart';
import 'onboarding_screen.dart';

class LanguageScreen extends StatefulWidget {
  final Function(Locale) onContinue;
  final WidgetBuilder authGateBuilder;

  const LanguageScreen({
    super.key,
    required this.onContinue,
    required this.authGateBuilder,
  });

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  static const Color backgroundColor = Color(0xFFE6F4EE);
  static const Color primaryColor = Color(0xFF014A46);

  Locale selectedLocale = const Locale('en');
  bool isSaving = false;

  Future<void> continueToOnboarding() async {
    if (isSaving) return;

    setState(() {
      isSaving = true;
    });

    try {
      await AppPreferences.saveLanguage(
        selectedLocale.languageCode,
      );

      if (!mounted) return;

      widget.onContinue(selectedLocale);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OnboardingScreen(
            authGateBuilder: widget.authGateBuilder,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Something went wrong. Please try again.',
          ),
        ),
      );
    }
  }

  void selectLanguage(Locale locale) {
    if (isSaving) return;

    setState(() {
      selectedLocale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.language_rounded,
                  size: 65,
                  color: primaryColor,
                ),
                const SizedBox(height: 25),
                const Text(
                  'Choose Your Language',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                const Text(
                  'اختر لغة التطبيق',
                  style: TextStyle(
                    fontSize: 20,
                    color: primaryColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                buildLanguageOption(
                  title: 'English',
                  subtitle: 'English language',
                  locale: const Locale('en'),
                ),
                const SizedBox(height: 15),
                buildLanguageOption(
                  title: 'العربية',
                  subtitle: 'اللغة العربية',
                  locale: const Locale('ar'),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: isSaving
                        ? null
                        : continueToOnboarding,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                          primaryColor.withValues(alpha: 0.7),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: isSaving
                        ? const SizedBox(
                            width: 23,
                            height: 23,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : Text(
                            selectedLocale.languageCode == 'ar'
                                ? 'متابعة'
                                : 'Continue',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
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

  Widget buildLanguageOption({
    required String title,
    required String subtitle,
    required Locale locale,
  }) {
    final bool isSelected =
        selectedLocale.languageCode == locale.languageCode;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: isSaving ? null : () => selectLanguage(locale),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? primaryColor
                  : Colors.grey.shade400,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isSelected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: primaryColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
