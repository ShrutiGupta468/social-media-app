import 'dart:ui';
import 'package:flutter/material.dart';
import '../../config/app_theme.dart';

class AppStyles {
  // Common Borders & Spacings
  static const double radiusXS = 8.0;
  static const double radiusSM = 12.0;
  static const double radiusMD = 16.0;
  static const double radiusLG = 24.0;
  static const double radiusXL = 32.0;

  static const EdgeInsets paddingXS = EdgeInsets.all(6.0);
  static const EdgeInsets paddingSM = EdgeInsets.all(12.0);
  static const EdgeInsets paddingMD = EdgeInsets.all(16.0);
  static const EdgeInsets paddingLG = EdgeInsets.all(24.0);

  // Soft shadows
  static List<BoxShadow> get softShadow => [
    BoxShadow(
      color: Colors.black.withOpacity(0.12),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> get activeShadow => [
    BoxShadow(
      color: AppTheme.darkAccent.withOpacity(0.4),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];

  // Neon Gradient border helper
  static BoxDecoration gradientBorderDecoration({
    double radius = radiusMD,
    required LinearGradient gradient,
    required Color backgroundColor,
    double borderWidth = 1.5,
  }) {
    return BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: Colors.transparent,
        width: 0,
      ),
    );
  }

  // Premium outer avatar active stories ring decorator
  static BoxDecoration avatarRingDecoration() {
    return const BoxDecoration(
      shape: BoxShape.circle,
      gradient: SweepGradient(
        colors: [
          Color(0xFFEC4899),
          Color(0xFF8B5CF6),
          Color(0xFF06B6D4),
          Color(0xFFEC4899),
        ],
      ),
    );
  }

  // Frosted Glass custom card
  static Widget glassCard({
    required Widget child,
    double blur = 20.0,
    double radius = radiusMD,
    Color? borderColor,
    Color? fillColor,
    EdgeInsetsGeometry? padding,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding ?? paddingMD,
          decoration: BoxDecoration(
            color: fillColor ?? Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: borderColor ?? Colors.white.withOpacity(0.08),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
