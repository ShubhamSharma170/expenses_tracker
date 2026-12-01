import 'package:flutter/material.dart';

class AppColors {
  // Private constructor so no one can instantiate this class
  AppColors._();

  // Brand & Primary Palette
  static const Color primary = Color(0xFF4A80F0);
  static const Color secondary = Color(0xFF1FC8DB);
  static const Color cardGradientStart = primary;
  static const Color cardGradientEnd = secondary;

  // Background, Surface & Borders (Minimal Light Theme)
  static const Color background = Color(0xFFF8F9FD);
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFE2E8F0);
  static const Color grey = Color(0xFFE2E8F0);

  // Typography Colors
  static const Color textDark = Color(0xFF1E293B);
  static const Color textGrey = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);

  // Semantic Indicators
  static const Color incomeGreen = Color(0xFF2ECC71);
  static const Color expenseRed = Color(0xFFE74C3C);
  static const Color warningAmber = Color(0xFFF59E0B);

  // Base Utilities
  static const Color trans = Colors.transparent;
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color red = expenseRed;
  static const Color green = incomeGreen;

  // Category Colors
  static const Color categoryFood = Color(0xFFFF7043);
  static const Color categoryTransport = Color(0xFF42A5F5);
  static const Color categoryEntertainment = Color(0xFFAB47BC);
  static const Color categoryBills = Color(0xFFEF5350);
  static const Color categoryClothes = Color(0xFF26A69A);
  static const Color categoryOther = Color(0xFF78909C);
}