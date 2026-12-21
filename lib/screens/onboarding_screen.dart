
import 'package:flutter/material.dart';

import '../services/app_preferences.dart';

class OnboardingScreen extends StatefulWidget {
  final WidgetBuilder authGateBuilder;

  const OnboardingScreen({
    super.key,
    required this.authGateBuilder,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const Color _primaryColor = Color(0xFF014A46);
  static const Color _backgroundColor = Color(0xFFE6F4EE);

  static const Duration _pageDuration = Duration(milliseconds: 300);

  final PageController _pageController = PageController();

  int _currentPage = 0;
  bool _isFinishing = false;
  bool _isPageAnimating = false;

  bool get _isArabic =>
      Localizations.localeOf(context).languageCode == 'ar';

  List<_OnboardingPage> _getPages() {
    return [
      _OnboardingPage(
        icon: Icons.location_city_rounded,
        title: _isArabic
            ? 'مرحباً بكم في كفردينس'
            : 'Welcome to Kafardines',
        description: _isArabic
            ? 'بلديتكم أقرب إليكم. اكتشفوا التطبيق وابقوا على تواصل مع بلدتكم.'
            : 'Your municipality, closer to you. Discover the app and stay connected with your village.',
      ),
      _OnboardingPage(
        icon: Icons.miscellaneous_services_rounded,
        title: _isArabic
            ? 'الخدمات البلدية'
            : 'Municipal Services',
        description: _isArabic
            ? 'اطّلعوا على المعلومات والخدمات البلدية بسهولة وفي أي وقت.'
            : 'Access municipal information and services easily, whenever you need them.',
      ),
      _OnboardingPage(
        icon: Icons.notifications_active_rounded,
        title: _isArabic
            ? 'ابقوا على تواصل'
            : 'Stay Connected',
        description: _isArabic
            ? 'تابعوا الإعلانات والأخبار والمستجدات المتعلقة ببلدتكم.'
            : 'Stay informed about announcements, news and updates from your municipality.',
      ),
    ];
  }

  Future<void> _finishOnboarding() async {
    if (_isFinishing || _isPageAnimating) return;

    setState(() {
      _isFinishing = true;
    });

    try {
      await AppPreferences.completeOnboarding();

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: widget.authGateBuilder,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isFinishing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isArabic
                ? 'حدث خطأ، يرجى المحاولة مجدداً.'
                : 'Something went wrong. Please try again.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _moveToPage(int page) async {
    if (_isFinishing ||
        _isPageAnimating ||
        !_pageController.hasClients) {
      return;
    }

    setState(() {
      _isPageAnimating = true;
    });

    try {
      await _pageController.animateToPage(
        page,
        duration: _pageDuration,
        curve: Curves.easeInOut,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPageAnimating = false;
        });
      }
    }
  }

  void _nextPage(int pageCount) {
    if (_isFinishing || _isPageAnimating) return;

    if (_currentPage < pageCount - 1) {
      _moveToPage(_currentPage + 1);
    } else {
      _finishOnboarding();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _moveToPage(_currentPage - 1);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = _getPages();

    return Scaffold(
      backgroundColor: _backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 16,
          ),
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: _isFinishing || _isPageAnimating
                      ? null
                      : _finishOnboarding,
                  child: Text(
                    _isArabic ? 'تخطّي' : 'Skip',
                    style: const TextStyle(
                      color: _primaryColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: pages.length,
                  physics: _isFinishing || _isPageAnimating
                      ? const NeverScrollableScrollPhysics()
                      : const BouncingScrollPhysics(),
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    return _OnboardingPageView(
                      page: pages[index],
                      primaryColor: _primaryColor,
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  pages.length,
                  (index) {
                    final isActive = _currentPage == index;

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 4,
                      ),
                      width: isActive ? 28 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: isActive
                            ? _primaryColor
                            : Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 28),

              Row(
                children: [
                  if (_currentPage > 0) ...[
                    Expanded(
                      child: SizedBox(
                        height: 54,
                        child: OutlinedButton(
                          onPressed: _isFinishing || _isPageAnimating
                              ? null
                              : _previousPage,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _primaryColor,
                            side: const BorderSide(
                              color: _primaryColor,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            _isArabic ? 'السابق' : 'Back',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],

                  Expanded(
                    child: SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _isFinishing || _isPageAnimating
                            ? null
                            : () => _nextPage(pages.length),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isFinishing
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                _currentPage == pages.length - 1
                                    ? (_isArabic
                                        ? 'ابدأ الآن'
                                        : 'Get Started')
                                    : (_isArabic
                                        ? 'التالي'
                                        : 'Next'),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPage {
  final IconData icon;
  final String title;
  final String description;

  const _OnboardingPage({
    required this.icon,
    required this.title,
    required this.description,
  });
}

class _OnboardingPageView extends StatelessWidget {
  final _OnboardingPage page;
  final Color primaryColor;

  const _OnboardingPageView({
    required this.page,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final illustrationSize =
            constraints.maxHeight < 500 ? 170.0 : 230.0;

        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: illustrationSize,
                  height: illustrationSize,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    page.icon,
                    size: illustrationSize * 0.46,
                    color: primaryColor,
                  ),
                ),

                const SizedBox(height: 38),

                Text(
                  page.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: constraints.maxWidth < 350 ? 23 : 27,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  page.description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.7,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
