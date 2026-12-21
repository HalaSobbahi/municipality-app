
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

import 'services/app_preferences.dart';
import 'services/supabase_initializer.dart';

import 'screens/language_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/auth/auth_startup_gate.dart';

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();

  FlutterNativeSplash.preserve(
    widgetsBinding: binding,
  );

  // Initialize Supabase in the background.
  final Future<bool> supabaseFuture = initializeSupabase();

  StartupPreferences startupPreferences;

  try {
    startupPreferences =
        await AppPreferences.loadStartupPreferences();
  } catch (error, stackTrace) {
    debugPrint('Preferences loading failed: $error');
    debugPrintStack(stackTrace: stackTrace);

    startupPreferences = const StartupPreferences(
      language: null,
      onboardingCompleted: false,
    );
  }

  runApp(
    MyApp(
      initialLocale: Locale(
        startupPreferences.language ?? 'en',
      ),
      savedLanguage: startupPreferences.language,
      onboardingCompleted:
          startupPreferences.onboardingCompleted,
      supabaseFuture: supabaseFuture,
    ),
  );

  // Remove native splash after the first Flutter frame.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    FlutterNativeSplash.remove();
  });
}

class MyApp extends StatefulWidget {
  final Locale initialLocale;
  final String? savedLanguage;
  final bool onboardingCompleted;
  final Future<bool> supabaseFuture;

  const MyApp({
    super.key,
    required this.initialLocale,
    required this.savedLanguage,
    required this.onboardingCompleted,
    required this.supabaseFuture,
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

  // Reuses the same Supabase initialization Future.
  WidgetBuilder get authGateBuilder {
    return (context) {
      return AuthStartupGate(
        supabaseFuture: widget.supabaseFuture,
      );
    };
  }

  Widget getInitialScreen() {
    // First launch: language selection.
    if (widget.savedLanguage == null) {
      return LanguageScreen(
        onContinue: changeLanguage,
        authGateBuilder: authGateBuilder,
      );
    }

    // Language already selected, but onboarding not completed.
    if (!widget.onboardingCompleted) {
      return OnboardingScreen(
        authGateBuilder: authGateBuilder,
      );
    }

    // Returning user: go directly to authentication.
    return AuthStartupGate(
      supabaseFuture: widget.supabaseFuture,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kafardines Municipality',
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

      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF014A46),
        ),
      ),

      home: getInitialScreen(),
    );
  }
}
