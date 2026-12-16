
import 'package:flutter/material.dart';
import '../services/app_preferences.dart';
import 'onboarding_screen.dart';

class LanguageScreen extends StatefulWidget {
  final Function(Locale) onContinue;

  const LanguageScreen({
    super.key,
    required this.onContinue,
  });

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  Locale selectedLocale = const Locale('en');

  bool isSaving = false;

  Future<void> continueToOnboarding() async {
    setState(() {
      isSaving = true;
    });

    try {
      // 1. Save the selected language
      await AppPreferences.saveLanguage(
        selectedLocale.languageCode,
      );

      if (!mounted) return;

      // 2. Update the application language
      widget.onContinue(selectedLocale);

      // 3. Navigate to onboarding
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const OnboardingScreen(),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6F4EE),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.language,
                size: 65,
                color: Color(0xFF014A46),
              ),

              const SizedBox(height: 25),

              const Text(
                'Choose Your Language',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF014A46),
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'اختر لغة التطبيق',
                style: TextStyle(
                  fontSize: 20,
                  color: Color(0xFF014A46),
                ),
              ),

              const SizedBox(height: 40),

              languageOption(
                title: 'English',
                subtitle: 'English language',
                locale: const Locale('en'),
              ),

              const SizedBox(height: 15),

              languageOption(
                title: 'العربية',
                subtitle: 'اللغة العربية',
                locale: const Locale('ar'),
              ),

              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: isSaving ? null : continueToOnboarding,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF014A46),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: isSaving
                      ? const CircularProgressIndicator(
                          color: Colors.white,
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
    );
  }

  Widget languageOption({
    required String title,
    required String subtitle,
    required Locale locale,
  }) {
    final isSelected = selectedLocale == locale;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedLocale = locale;
        });
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF014A46)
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
                      color: Color(0xFF014A46),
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
              color: const Color(0xFF014A46),
            ),
          ],
        ),
      ),
    );
  }
}
