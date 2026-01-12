import 'package:flutter/material.dart';

class ResponsiveHelper {
  //* Private constructor to prevent instantiation
  ResponsiveHelper._();

  //* Breakpoints constants
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 768;
  static const double desktopBreakpoint = 1024;

  //* Device type detection
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < mobileBreakpoint;
  }

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= tabletBreakpoint && width < desktopBreakpoint;
  }

  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= desktopBreakpoint;
  }

  //* Grid configuration
  static int getCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    
    if (width >= desktopBreakpoint) return 4;  // iPad Pro
    if (width >= tabletBreakpoint) return 3;   // iPad
    if (width >= mobileBreakpoint) return 2;   // Large phones
    return 2;                                   // iPhone
  }
  
  static double getChildAspectRatio(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    
    if (width >= desktopBreakpoint) return 0.75;  // iPad Pro
    if (width >= tabletBreakpoint) return 0.70;   // iPad
    if (width >= mobileBreakpoint) return 0.65;   // Large phones
    return 0.62;                                   // iPhone
  }

  static double getChildAspectRatioPrivate(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    
    if (width >= desktopBreakpoint) return 2.12;  // iPad Pro
    if (width >= tabletBreakpoint) return 2.07;   // iPad
    if (width >= mobileBreakpoint) return 2.03;   // Large phones
    return 2;                                   // iPhone
  }
  
  static double getItemHeight(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    
    if (width >= desktopBreakpoint) return 360;  // iPad Pro
    if (width >= tabletBreakpoint) return 300;   // iPad
    if (width >= mobileBreakpoint) return 320;   // Large phones
    return 300;                                   // iPhone
  }
  
  static double getSpacing(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= tabletBreakpoint ? 16.0 : 12.0;
  }

  //* Calculate aspect ratio for specific height
  static double calculateAspectRatioForHeight(
    BuildContext context,
    double desiredHeight,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = getCrossAxisCount(context);
    
    final horizontalPadding = 32.0;
    final spacing = (crossAxisCount - 1) * getSpacing(context);
    final availableWidth = screenWidth - horizontalPadding - spacing;
    final itemWidth = availableWidth / crossAxisCount;
    
    return itemWidth / desiredHeight;
  }

  //* Responsive padding
  static EdgeInsets getScreenPadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    
    if (width >= desktopBreakpoint) {
      return const EdgeInsets.symmetric(horizontal: 24, vertical: 16);
    } else if (width >= tabletBreakpoint) {
      return const EdgeInsets.symmetric(horizontal: 20, vertical: 16);
    } else {
      return const EdgeInsets.symmetric(horizontal: 16, vertical: 12);
    }
  }

  //* Responsive font sizes
  static double getTitleFontSize(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    
    if (width >= desktopBreakpoint) return 24;
    if (width >= tabletBreakpoint) return 20;
    return 18;
  }

  static double getBodyFontSize(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    
    if (width >= desktopBreakpoint) return 16;
    if (width >= tabletBreakpoint) return 15;
    return 14;
  }
}