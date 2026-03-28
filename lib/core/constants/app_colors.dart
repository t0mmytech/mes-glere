import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary palette
  static const rosePink = Color(0xFFF8A4B8);
  static const lavender = Color(0xFFCDB4DB);
  static const peach = Color(0xFFFFD6A5);
  static const softMint = Color(0xFFB5EAD7);
  static const babyBlue = Color(0xFFA2D2FF);

  // Phase colors
  static const menstrualRed = Color(0xFFE8747C);
  static const follicularPink = Color(0xFFF4A7B9);
  static const ovulationPeach = Color(0xFFFFBE86);
  static const lutealLavender = Color(0xFFCDB4DB);

  // Neutrals
  static const background = Color(0xFFFFF5F7);
  static const surface = Color(0xFFFFFFFF);
  static const textPrimary = Color(0xFF4A3B4A);
  static const textSecondary = Color(0xFF8A7B8A);
  static const textLight = Color(0xFFB8A8B8);

  // Semantic
  static const fertileGreen = Color(0xFF7BC67E);
  static const warningAmber = Color(0xFFFFB74D);
  static const error = Color(0xFFE57373);

  // Gradient
  static const primaryGradient = LinearGradient(
    colors: [rosePink, lavender],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const softGradient = LinearGradient(
    colors: [Color(0xFFFFF0F3), Color(0xFFF3E8FF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
