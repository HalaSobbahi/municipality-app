
import 'package:flutter/material.dart';

class AppFonts {
  // English font
  static const String english = 'IBMPlexSans';

  // Arabic font
  static const String arabic = 'IBMPlexSansArabic';

  // Select font automatically based on app language
  static String getFontFamily(Locale locale) {
    return locale.languageCode == 'ar' ? arabic : english;
  }

  // Font weights
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;
}
