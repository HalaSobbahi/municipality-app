
import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'services_screen.dart';
import 'community_screen.dart';
import 'profile_screen.dart';
import 'report_issue_screen.dart';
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

  bool isReportIssueOpen = false;

  void openReportIssue() {
    setState(() {
      isReportIssueOpen = true;
    });
  }

  void closeReportIssue() {
    setState(() {
      isReportIssueOpen = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isArabic =
        Localizations.localeOf(context).languageCode == 'ar';

    final screens = [
      HomeScreen(
        onReportIssueTap: openReportIssue,
      ),
      ServicesScreen(
        onReportIssueTap: openReportIssue,
      ),
      const CommunityScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFE6F4EE),

      body: Stack(
        children: [
          // Keep the four main tabs alive.
          Offstage(
            offstage: isReportIssueOpen,
            child: IndexedStack(
              index: selectedIndex,
              children: screens,
            ),
          ),

          // Display Report Issue above the selected tab.
          if (isReportIssueOpen)
            const ReportIssueScreen(),
        ],
      ),

      // Bottom navigation stays visible.
      bottomNavigationBar: BottomNavBar(
        currentIndex: selectedIndex,
        isArabic: isArabic,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
            isReportIssueOpen = false;
          });
        },
      ),
    );
  }
}
