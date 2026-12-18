
import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'services_screen.dart';
import 'community_screen.dart';
import 'profile_screen.dart';
import '../widgets/bottom_nav_bar.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState
    extends State<MainNavigationScreen> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isArabic =
        Localizations.localeOf(context).languageCode == 'ar';

    final screens = [
      const HomeScreen(),
      const ServicesScreen(),
      const CommunityScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF8),

      body: IndexedStack(
        index: selectedIndex,
        children: screens,
      ),

      bottomNavigationBar: BottomNavBar(
        currentIndex: selectedIndex,
        isArabic: isArabic,
        onTap: (index) {
          if (selectedIndex == index) return;

          setState(() {
            selectedIndex = index;
          });
        },
      ),
    );
  }
}
