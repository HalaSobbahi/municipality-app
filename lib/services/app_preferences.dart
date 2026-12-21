
import 'package:shared_preferences/shared_preferences.dart';

class StartupPreferences {
  final String? language;
  final bool onboardingCompleted;

  const StartupPreferences({
    required this.language,
    required this.onboardingCompleted,
  });
}

class AppPreferences {
  AppPreferences._();

  static const String languageKey = 'selected_language';
  static const String onboardingKey = 'onboarding_completed';

  static const Set<String> supportedLanguages = {
    'en',
    'ar',
  };

  static bool isSupportedLanguage(String? language) {
    return language != null &&
        supportedLanguages.contains(language);
  }

  /// Loads all startup preferences using one instance.
  static Future<StartupPreferences> loadStartupPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    final savedLanguage = prefs.getString(languageKey);

    return StartupPreferences(
      language: isSupportedLanguage(savedLanguage)
          ? savedLanguage
          : null,
      onboardingCompleted:
          prefs.getBool(onboardingKey) ?? false,
    );
  }

  /// Saves the selected application language.
  static Future<void> saveLanguage(String language) async {
    if (!isSupportedLanguage(language)) {
      throw ArgumentError.value(
        language,
        'language',
        'Unsupported language',
      );
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(languageKey, language);
  }

  /// Marks onboarding as completed.
  static Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(onboardingKey, true);
  }

  /// Resets onboarding for development and testing.
  static Future<void> resetOnboarding() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(onboardingKey, false);
  }

  /// Resets all startup preferences for testing.
  static Future<void> resetStartupPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(languageKey);
    await prefs.remove(onboardingKey);
  }
}
