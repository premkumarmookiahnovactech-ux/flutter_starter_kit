import 'package:flutter/material.dart';

class AppTypography {
  static const fontFamily = 'Roboto';

  static const displayLarge = TextStyle(fontSize: 57, fontWeight: FontWeight.w400, letterSpacing: -0.25);
  static const displayMedium = TextStyle(fontSize: 45, fontWeight: FontWeight.w400);
  static const headlineLarge = TextStyle(fontSize: 32, fontWeight: FontWeight.w700);
  static const headlineMedium = TextStyle(fontSize: 28, fontWeight: FontWeight.w600);
  static const headlineSmall = TextStyle(fontSize: 24, fontWeight: FontWeight.w600);
  static const titleLarge = TextStyle(fontSize: 22, fontWeight: FontWeight.w600);
  static const titleMedium = TextStyle(fontSize: 16, fontWeight: FontWeight.w500, letterSpacing: 0.15);
  static const titleSmall = TextStyle(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.1);
  static const bodyLarge = TextStyle(fontSize: 16, fontWeight: FontWeight.w400, letterSpacing: 0.5);
  static const bodyMedium = TextStyle(fontSize: 14, fontWeight: FontWeight.w400, letterSpacing: 0.25);
  static const bodySmall = TextStyle(fontSize: 12, fontWeight: FontWeight.w400, letterSpacing: 0.4);
  static const labelLarge = TextStyle(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.1);
  static const labelMedium = TextStyle(fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 0.5);
  static const labelSmall = TextStyle(fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.5);
}

class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double xxxl = 64;
}

class AppRadius {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double full = 999;

  static const sm_ = BorderRadius.all(Radius.circular(sm));
  static const md_ = BorderRadius.all(Radius.circular(md));
  static const lg_ = BorderRadius.all(Radius.circular(lg));
  static const xl_ = BorderRadius.all(Radius.circular(xl));
}

class AppShadows {
  static const List<BoxShadow> sm = [
    BoxShadow(color: Color(0x1A000000), blurRadius: 4, offset: Offset(0, 1)),
  ];
  static const List<BoxShadow> md = [
    BoxShadow(color: Color(0x1A000000), blurRadius: 8, offset: Offset(0, 4)),
    BoxShadow(color: Color(0x0D000000), blurRadius: 4, offset: Offset(0, 2)),
  ];
  static const List<BoxShadow> lg = [
    BoxShadow(color: Color(0x1A000000), blurRadius: 24, offset: Offset(0, 8)),
    BoxShadow(color: Color(0x0D000000), blurRadius: 8, offset: Offset(0, 4)),
  ];
}
