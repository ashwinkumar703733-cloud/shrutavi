import 'package:flutter/material.dart';

/// Core color tokens for Shrutivi's Deep Obsidian & Electric Violet
/// glassmorphism design system.
class AppColors {
  AppColors._();

  // Base surfaces
  static const Color obsidianBlack = Color(0xFF0B0B13);
  static const Color deepVoid = Color(0xFF07070D);
  static const Color slateGlass = Color(0xFF181826);
  static const Color slateElevated = Color(0xFF212134);

  // Brand accents
  static const Color electricViolet = Color(0xFF8B5CF6);
  static const Color deepViolet = Color(0xFF6D28D9);
  static const Color softLavender = Color(0xFFC084FC);
  static const Color glowPurple = Color(0xFFA855F7);

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB4B4C7);
  static const Color textMuted = Color(0xFF7B7B93);

  // Borders & Glass
  static Color glassSurface = slateGlass.withValues(alpha: 0.75);
  static Color glassBorder = electricViolet.withValues(alpha: 0.25);
  static Color glassBorderStrong = softLavender.withValues(alpha: 0.45);

  // Semantic
  static const Color liveGreen = Color(0xFF10B981);
  static const Color liveRose = Color(0xFFF43F5E);
  static const Color warningAmber = Color(0xFFF59E0B);

  // Gradients
  static const LinearGradient violetButtonGradient = LinearGradient(
    colors: [electricViolet, deepViolet],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroBannerGradient = LinearGradient(
    colors: [
      Color(0xFF3B1D7A),
      Color(0xFF6D28D9),
      Color(0xFF1B1433),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient likedCardGradient = LinearGradient(
    colors: [
      Color(0xFF7C3AED),
      Color(0xFF4C1D95),
      Color(0xFF181826),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
