import 'package:flutter/material.dart';

class AppSpacing {
  AppSpacing._();

  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double xxxxl = 40;
  static const double xxxxxl = 48;

  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 20;
  static const double radiusXxl = 24;

  static const double cardPadding = 16;
  static const double appBarHeight = 56;

  static EdgeInsets get screenPadding => EdgeInsets.symmetric(horizontal: lg);

  static double responsivePadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 1200) return 32;
    if (width > 900) return 24;
    if (width > 600) return 20;
    return 16;
  }

  static EdgeInsets screenPaddingResponsive(BuildContext context) {
    return EdgeInsets.symmetric(horizontal: responsivePadding(context));
  }
}
