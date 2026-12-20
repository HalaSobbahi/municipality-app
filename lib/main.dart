
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/supabase_config.dart';
import 'services/app_preferences.dart';
import 'screens/language_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/auth/auth_screen.dart';

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();

  // Keep the native splash visible during initialization.
  FlutterNativeSplash.preserve(
    widgetsBinding: binding,
  );

  // Initialize Supabase before starting the application.
  await Supabase.initialize(
    url: SupabaseConfig.supabaseUrl,
    publishableKey: SupabaseConfig.supabasePublishableKey,
  );

  String? savedLanguage;
  bool onboardingCompleted = false;

  try {
    savedLanguage = await AppPreferences.getLanguage();
    onboardingCompleted =
        await AppPreferences.isOnboardingCompleted();
  } catch (e) {
    debugPrint('Startup preferences error: $e');
  }

  final initialLocale = savedLanguage == 'ar'
      ? const Locale('ar')
      : const Locale('en');

  runApp(
    MyApp(
      initialLocale: initialLocale,
      savedLanguage: savedLanguage,
      onboardingCompleted: onboardingCompleted,
    ),
  );

  // Remove native splash after Flutter's first frame.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    FlutterNativeSplash.remove();
  });
}

class MyApp extends StatefulWidget {
  final Locale initialLocale;
  final String? savedLanguage;
  final bool onboardingCompleted;

  const MyApp({
    super.key,
    required this.initialLocale,
    required this.savedLanguage,
    required this.onboardingCompleted,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late Locale _locale;

  @override
  void initState() {
    super.initState();
    _locale = widget.initialLocale;
  }

  void changeLanguage(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  Widget getInitialScreen() {
    if (widget.savedLanguage == null) {
      return LanguageScreen(
        onContinue: changeLanguage,
      );
    }

    if (!widget.onboardingCompleted) {
      return const OnboardingScreen();
    }

    return const AuthScreen();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: _locale,

      supportedLocales: const [
        Locale('en'),
        Locale('ar'),
      ],

      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      home: getInitialScreen(),
    );
  }
}
