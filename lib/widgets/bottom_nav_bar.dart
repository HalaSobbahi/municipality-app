
import 'package:flutter/material.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool isArabic;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.isArabic,
  });

  static const Color primaryColor = Color(0xFF014A46);
  static const Color inactiveColor = Color(0xFF9AA9A3);
  static const Color backgroundColor = Colors.white;

  @override
  Widget build(BuildContext context) {
    final items = [
      {
        'icon': Icons.home_rounded,
        'label': isArabic ? 'الرئيسية' : 'Home',
      },
      {
        'icon': Icons.grid_view_rounded,
        'label': isArabic ? 'الخدمات' : 'Services',
      },
      {
        'icon': Icons.people_alt_rounded,
        'label': isArabic ? 'المجتمع' : 'Community',
      },
      {
        'icon': Icons.person_rounded,
        'label': isArabic ? 'حسابي' : 'Profile',
      },
    ];

    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: backgroundColor,
          border: Border(
            top: BorderSide(
              color: primaryColor.withValues(alpha: 0.08),
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withValues(alpha: 0.05),
              blurRadius: 15,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.only(
            top: 8,
            bottom: 5,
          ),
          child: Row(
            children: List.generate(items.length, (index) {
              final selected = currentIndex == index;

              return Expanded(
                child: InkWell(
                  onTap: () => onTap(index),
                  splashColor: primaryColor.withValues(alpha: 0.06),
                  highlightColor: Colors.transparent,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Animated selected indicator
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        width: selected ? 30 : 0,
                        height: 3,
                        decoration: BoxDecoration(
                          color: primaryColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),

                      const SizedBox(height: 9),

                      // Navigation Icon
                      AnimatedScale(
                        scale: selected ? 1.12 : 1.0,
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOutBack,
                        child: Icon(
                          items[index]['icon'] as IconData,
                          size: 25,
                          color: selected
                              ? primaryColor
                              : inactiveColor,
                        ),
                      ),

                      const SizedBox(height: 5),

                      // Navigation Label
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 250),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: selected
                              ? primaryColor
                              : inactiveColor,
                        ),
                        child: Text(
                          items[index]['label'] as String,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      const SizedBox(height: 5),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
