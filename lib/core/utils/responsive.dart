import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

class Responsive {
  Responsive._();

  // --- Breakpoints ---
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;

  // --- Screen type ---
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.shortestSide < mobileBreakpoint;

  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.shortestSide >= mobileBreakpoint &&
      MediaQuery.of(context).size.shortestSide < tabletBreakpoint;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.shortestSide >= tabletBreakpoint;

  static bool isWideScreen(BuildContext context) =>
      MediaQuery.of(context).size.width >= tabletBreakpoint;

  static bool isNarrowScreen(BuildContext context) =>
      MediaQuery.of(context).size.width < 400;

  // --- Responsive padding ---
  static double padding(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    if (w >= desktopBreakpoint) return 32;
    if (w >= tabletBreakpoint) return 24;
    return 16;
  }

  static EdgeInsets symmetric(BuildContext context) =>
      EdgeInsets.all(padding(context));

  static EdgeInsets horizontal(BuildContext context) =>
      EdgeInsets.symmetric(horizontal: padding(context));

  // --- Responsive icon sizes ---
  static double iconSize(BuildContext context) {
    if (isDesktop(context)) return 28;
    if (isTablet(context)) return 24;
    final w = MediaQuery.of(context).size.width;
    if (w < 360) return 20;
    return 24;
  }

  static double smallIcon(BuildContext context) {
    final s = iconSize(context);
    return s * 0.65;
  }

  static double largeIcon(BuildContext context) {
    final s = iconSize(context);
    return s * 1.2;
  }

  // --- Responsive grid columns ---
  static int gridColumns(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    if (w < 400) return 1;
    if (w < 600) return 2;
    if (w < tabletBreakpoint) return 2;
    if (w < 1200) return 3;
    return 4;
  }

  // --- Form layout ---
  static bool isWideForm(BuildContext context) =>
      MediaQuery.of(context).size.width > 600;

  // --- Card sizing ---
  static double cardWidth(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    if (w < 400) return double.infinity;
    if (w < 600) return double.infinity;
    return 380;
  }

  // --- Button sizing ---
  static double buttonHeight(BuildContext context) =>
      isMobile(context) ? 48 : 44;

  static double minButtonWidth(BuildContext context) =>
      isWideScreen(context) ? 200 : double.infinity;

  // --- Font sizing scale ---
  static double fontSize(BuildContext context, double base) {
    final w = MediaQuery.of(context).size.width;
    if (w < 360) return base * 0.9;
    if (w > 1200) return base * 1.1;
    return base;
  }

  // --- Spacing (8pt grid system) ---
  static double get spacingXS => 4;
  static double get spacingS => 8;
  static double get spacingM => 16;
  static double get spacingL => 24;
  static double get spacingXL => 32;
  static double get spacingXXL => 48;

  // --- Image heights ---
  static double imageHeight(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    if (w < 400) return 200;
    if (w < 600) return 260;
    return 300;
  }

  // --- Aspect ratios ---
  static double get propertyCardAspectRatio => 0.72;
  static double get wideCardAspectRatio => 1.5;

  // --- Responsive builder ---
  static Widget builder({
    required BuildContext context,
    required Widget mobile,
    Widget? tablet,
    required Widget desktop,
  }) {
    if (isDesktop(context)) return desktop;
    if (isTablet(context)) return tablet ?? desktop;
    return mobile;
  }

  // --- Wrap spacing ---
  static double wrapSpacing(BuildContext context) =>
      isMobile(context) ? 12 : 20;

  static double wrapRunSpacing(BuildContext context) =>
      isMobile(context) ? 12 : 20;
}

class SliverGridDelegateWithResponsive extends SliverGridDelegate {
  SliverGridDelegateWithResponsive({
    this.crossAxisSpacing = 0,
    this.mainAxisSpacing = 0,
    this.childAspectRatio = 1,
    this.minChildWidth = 150,
  });

  final double crossAxisSpacing;
  final double mainAxisSpacing;
  final double childAspectRatio;
  final double minChildWidth;

  @override
  SliverGridLayout getLayout(SliverConstraints constraints) {
    final usableWidth = constraints.crossAxisExtent - crossAxisSpacing;
    final crossAxisCount =
        (usableWidth / (minChildWidth + crossAxisSpacing)).floor().clamp(1, 4);
    final actualChildWidth =
        (constraints.crossAxisExtent - crossAxisSpacing * (crossAxisCount - 1)) /
            crossAxisCount;
    return SliverGridRegularTileLayout(
      crossAxisCount: crossAxisCount,
      mainAxisStride: actualChildWidth * childAspectRatio + mainAxisSpacing,
      crossAxisStride: actualChildWidth + crossAxisSpacing,
      childCrossAxisExtent: actualChildWidth,
      childMainAxisExtent: actualChildWidth * childAspectRatio,
      reverseCrossAxis:
          axisDirectionIsReversed(constraints.crossAxisDirection),
    );
  }

  @override
  bool shouldRelayout(SliverGridDelegateWithResponsive oldDelegate) {
    return crossAxisSpacing != oldDelegate.crossAxisSpacing ||
        mainAxisSpacing != oldDelegate.mainAxisSpacing ||
        childAspectRatio != oldDelegate.childAspectRatio ||
        minChildWidth != oldDelegate.minChildWidth;
  }
}
