
import 'package:flutter/material.dart';

import '../services/app_preferences.dart';
import 'auth/auth_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();

  int currentPage = 0;
  bool isFinishing = false;

  final Color primaryColor = const Color(0xFF014A46);
  final Color backgroundColor = const Color(0xFFE6F4EE);

  bool get isArabic =>
      Localizations.localeOf(context).languageCode == 'ar';

  List<Map<String, dynamic>> get pages => [
        {
          'icon': Icons.location_city_rounded,
          'title': isArabic
              ? 'مرحباً بكم في كفردينس'
              : 'Welcome to Kafardines',
          'description': isArabic
              ? 'بلديتكم أقرب إليكم. اكتشفوا التطبيق وابقوا على تواصل مع بلدتكم.'
              : 'Your municipality, closer to you. Discover the app and stay connected with your village.',
        },
        {
          'icon': Icons.miscellaneous_services_rounded,
          'title': isArabic
              ? 'الخدمات البلدية'
              : 'Municipal Services',
          'description': isArabic
              ? 'اطّلعوا على المعلومات والخدمات البلدية بسهولة وفي أي وقت.'
              : 'Access municipal information and services easily, whenever you need them.',
        },
        {
          'icon': Icons.notifications_active_rounded,
          'title': isArabic
              ? 'ابقوا على تواصل'
              : 'Stay Connected',
          'description': isArabic
              ? 'تابعوا الإعلانات والأخبار والمستجدات المتعلقة ببلدتكم.'
              : 'Stay informed about announcements, news and updates from your municipality.',
        },
      ];


Future<void> finishOnboarding() async {
  if (isFinishing) return;

  setState(() {
    isFinishing = true;
  });

  try {
    await AppPreferences.completeOnboarding();

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const AuthScreen(),
      ),
    );
  } catch (e) {
    if (!mounted) return;

    setState(() {
      isFinishing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isArabic
              ? 'حدث خطأ، يرجى المحاولة مجدداً.'
              : 'Something went wrong. Please try again.',
        ),
      ),
    );
  }
}


  void nextPage() {
    if (currentPage < pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      finishOnboarding();
    }
  }

  void previousPage() {
    if (currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final page = pages[currentPage];

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [

              // Top section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Kafardines',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),

                  TextButton(
                    onPressed: isFinishing
                        ? null
                        : finishOnboarding,
                    child: Text(
                      isArabic ? 'تخطّي' : 'Skip',
                      style: TextStyle(
                        color: primaryColor,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Onboarding pages
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: pages.length,
                  onPageChanged: (index) {
                    setState(() {
                      currentPage = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    final item = pages[index];

                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [

                        // Illustration area
                        Container(
                          width: 250,
                          height: 250,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            item['icon'] as IconData,
                            size: 115,
                            color: primaryColor,
                          ),
                        ),

                        const SizedBox(height: 45),

                        // Title
                        Text(
                          item['title'] as String,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Description
                        Text(
                          item['description'] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.7,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              // Page indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  pages.length,
                  (index) {
                    final isActive = currentPage == index;

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(
                        horizontal: 4,
                      ),
                      width: isActive ? 28 : 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: isActive
                            ? primaryColor
                            : Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 30),

              // Navigation buttons
              Row(
                children: [

                  // Back button
                  if (currentPage > 0)
                    Expanded(
                      child: SizedBox(
                        height: 55,
                        child: OutlinedButton(
                          onPressed: isFinishing
                              ? null
                              : previousPage,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: primaryColor,
                            side: BorderSide(
                              color: primaryColor,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            isArabic ? 'السابق' : 'Back',
                          ),
                        ),
                      ),
                    ),

                  if (currentPage > 0)
                    const SizedBox(width: 12),

                  // Next / Get Started button
                  Expanded(
                    child: SizedBox(
                      height: 55,
                      child: ElevatedButton(
                        onPressed: isFinishing ? null : nextPage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: isFinishing
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : Text(
                                currentPage == pages.length - 1
                                    ? (isArabic
                                        ? 'ابدأ الآن'
                                        : 'Get Started')
                                    : (isArabic
                                        ? 'التالي'
                                        : 'Next'),
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }
}
