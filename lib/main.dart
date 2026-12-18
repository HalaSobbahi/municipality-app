
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

import 'screens/splash_screen.dart';
import 'services/app_preferences.dart';

Future<void> main() async {
  WidgetsBinding widgetsBinding =
      WidgetsFlutterBinding.ensureInitialized();

  // Keep the native splash visible while initializing.
  FlutterNativeSplash.preserve(
    widgetsBinding: widgetsBinding,
  );

  // Load saved language before displaying Flutter UI.
  String? savedLanguage;

  try {
    savedLanguage = await AppPreferences.getLanguage();
  } catch (e) {
    debugPrint('Error loading saved language: $e');
  }

  final initialLocale =
      (savedLanguage == 'en' || savedLanguage == 'ar')
          ? Locale(savedLanguage!)
          : const Locale('en');

  runApp(MyApp(initialLocale: initialLocale));

  // Remove native splash after Flutter starts.
  FlutterNativeSplash.remove();
}

class MyApp extends StatefulWidget {
  final Locale initialLocale;

  const MyApp({
    super.key,
    required this.initialLocale,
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

      home: SplashScreen(
        onLanguageChanged: changeLanguage,
      ),
    );
  }
}
