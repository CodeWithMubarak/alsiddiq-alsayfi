import 'package:flutter/material.dart';

class AppColors {
  // Brand Official Colors (from Logo & Guidelines)
  // Green is primary, Brown is secondary, Black for text/details, White for background
  static const Color primaryGreen = Color(0xFF0F6E3F);       // Industrial Emerald Green
  static const Color primaryGreenDark = Color(0xFF0A4E2C);   // Deep Forest Green
  static const Color primaryGreenLight = Color(0xFF229A5C);  // Soft Sage / Mint Green
  static const Color primaryGreenSurface = Color(0xFFEAF5EE);// Very light green tint

  static const Color secondaryBrown = Color(0xFF8B4B24);     // Warm Industrial Cedar Brown
  static const Color secondaryBrownDark = Color(0xFF5E2F13); // Dark Roasted Brown
  static const Color secondaryBrownLight = Color(0xFFB56D3D);// Light Ochre / Bronze
  static const Color secondaryBrownSurface = Color(0xFFF9F3EE);

  // Neutral Colors
  static const Color backgroundWhite = Color(0xFFFFFFFF);
  static const Color backgroundSoft = Color(0xFFF8F9FA);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  
  // Text Colors
  static const Color textBlack = Color(0xFF14171A);
  static const Color textDark = Color(0xFF2D3134);
  static const Color textMuted = Color(0xFF6B7280);
  static const Color textLight = Color(0xFF9CA3AF);

  // Industrial Accent & Borders
  static const Color borderLight = Color(0xFFE5E7EB);
  static const Color borderMedium = Color(0xFFD1D5DB);
  static const Color dividerColor = Color(0xFFF0F2F5);

  // Status & Highlights
  static const Color goldAccent = Color(0xFFD97706);
  static const Color success = Color(0xFF10B981);

  // Gradients
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [primaryGreen, secondaryBrown],
  );

  static const LinearGradient brandGradientHorizontal = LinearGradient(
    begin: Alignment.centerRight,
    end: Alignment.centerLeft,
    colors: [primaryGreen, secondaryBrown],
  );

  static const LinearGradient greenGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [primaryGreen, primaryGreenDark],
  );

  static const LinearGradient darkCardGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.transparent, Color(0xCC000000)],
  );

  static const LinearGradient heroOverlay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0x990A4E2C),
      Color(0xCC14171A),
    ],
  );
}
