import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors (Moneybox Brand)
  static const Color primary = Color(0xFF1A73E8); // Moneybox Blue
  static const Color primaryDark = Color(0xFF1557B0);
  static const Color primaryLight = Color(0xFF4285F4);
  
  // Game Colors (Moneybox Style)
  static const Color correct = Color(0xFF34A853); // Moneybox Green
  static const Color present = Color(0xFFFBBC04); // Moneybox Yellow
  static const Color absent = Color(0xFF5F6368); // Moneybox Gray
  
  // Background Colors (Moneybox Style)
  static const Color background = Color(0xFFFAFAFA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF5F5F5);
  
  // Text Colors
  static const Color textPrimary = Color(0xFF2D3436);
  static const Color textSecondary = Color(0xFF636E72);
  static const Color textDisabled = Color(0xFFB2BEC3);
  
  // Border Colors
  static const Color border = Color(0xFFDDD6FE);
  static const Color borderFocused = Color(0xFF6C5CE7);
  
  // Status Colors
  static const Color success = Color(0xFF00B894);
  static const Color warning = Color(0xFFFDCB6E);
  static const Color error = Color(0xFFE17055);
  static const Color info = Color(0xFF74B9FF);
  
  // Keyboard Colors
  static const Color keyboardKey = Color(0xFFD1D5DB);
  static const Color keyboardKeyPressed = Color(0xFF9CA3AF);
  
  // Animation Colors
  static const Color shimmerBase = Color(0xFFE0E0E0);
  static const Color shimmerHighlight = Color(0xFFF5F5F5);
  
  // Color Blind Support
  static const Color correctColorBlind = Color(0xFF00B894); // Green with pattern
  static const Color presentColorBlind = Color(0xFFFDCB6E); // Yellow with pattern
  static const Color absentColorBlind = Color(0xFF636E72); // Gray with pattern
  
  // Gradient Colors
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient successGradient = LinearGradient(
    colors: [correct, Color(0xFF00A085)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Shadow Colors
  static const Color shadowLight = Color(0x1A000000);
  static const Color shadowMedium = Color(0x33000000);
  static const Color shadowDark = Color(0x4D000000);
}
