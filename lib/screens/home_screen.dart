
import 'package:flutter/material.dart';
import '../services/app_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _language = 'en';
  bool _isLoading = true;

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

  @override
  Widget build(BuildContext context) {
    final isArabic = _language == 'ar';

    return Scaffold(
      backgroundColor: const Color(0xFFE6F4EE),
      body: Center(
        child: _isLoading
            ? const CircularProgressIndicator()
            : Directionality(
                textDirection:
                    isArabic ? TextDirection.rtl : TextDirection.ltr,
                child: Text(
                  isArabic
                      ? 'مرحباً بكم في كفردينس'
                      : 'Welcome to Kafardines',
                  style: const TextStyle(
                    fontSize: 24,
                    color: Color(0xFF014A46),
                  ),
                ),
              ),
      ),
    );
  }
}
