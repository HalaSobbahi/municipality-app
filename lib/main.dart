
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/splash_screen.dart';
import 'services/app_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale _locale = const Locale('en');

  bool _isInitializing = true;

  @override
  void initState() {
    super.initState();
    loadSavedLanguage();
  }

Future<void> loadSavedLanguage() async {
  try {
    final savedLanguage = await AppPreferences.getLanguage();

    if (!mounted) return;

    setState(() {
      if (savedLanguage == 'en' || savedLanguage == 'ar') {
        _locale = Locale(savedLanguage!);
      }

      _isInitializing = false;
    });
  } catch (e) {
    if (!mounted) return;

    setState(() {
      _isInitializing = false;
    });
  }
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

      home: _isInitializing
          ? const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            )
          : SplashScreen(
              onLanguageChanged: changeLanguage,
            ),
    );
  }
}
