import 'package:flutter/material.dart';

/// App color palette for StudyMate
/// Follows Material Design 3 principles with custom branding
class AppColors {
  AppColors._();

  // Primary - Blue (Trust, Focus, Learning)
  static const primary = Color(0xFF2563EB);
  static const primaryLight = Color(0xFF60A5FA);
  static const primaryDark = Color(0xFF1E40AF);
  static const onPrimary = Color(0xFFFFFFFF);

  // Secondary - Orange (Energy, Motivation)
  static const secondary = Color(0xFFF97316);
  static const secondaryLight = Color(0xFFFB923C);
  static const secondaryDark = Color(0xFFEA580C);
  static const onSecondary = Color(0xFFFFFFFF);

  // Status Colors
  static const success = Color(0xFF10B981);
  static const successLight = Color(0xFF34D399);
  static const warning = Color(0xFFF59E0B);
  static const warningLight = Color(0xFFFBBF24);
  static const error = Color(0xFFEF4444);
  static const errorLight = Color(0xFFF87171);
  static const info = Color(0xFF3B82F6);
  static const infoLight = Color(0xFF60A5FA);

  // Light Mode
  static const backgroundLight = Color(0xFFFFFFFF);
  static const surfaceLight = Color(0xFFF9FAFB);
  static const surfaceVariantLight = Color(0xFFF3F4F6);
  static const textPrimaryLight = Color(0xFF1F2937);
  static const textSecondaryLight = Color(0xFF6B7280);
  static const textTertiaryLight = Color(0xFF9CA3AF);
  static const dividerLight = Color(0xFFE5E7EB);
  static const cardLight = Color(0xFFFFFFFF);

  // Dark Mode
  static const backgroundDark = Color(0xFF111827);
  static const surfaceDark = Color(0xFF1F2937);
  static const surfaceVariantDark = Color(0xFF374151);
  static const textPrimaryDark = Color(0xFFF9FAFB);
  static const textSecondaryDark = Color(0xFFD1D5DB);
  static const textTertiaryDark = Color(0xFF9CA3AF);
  static const dividerDark = Color(0xFF374151);
  static const cardDark = Color(0xFF1F2937);

  // Gradient combinations
  static const primaryGradient = LinearGradient(
    colors: [primary, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const secondaryGradient = LinearGradient(
    colors: [secondary, secondaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const successGradient = LinearGradient(
    colors: [successLight, success],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Subject colors (for exams/courses)
  static const subjectColors = [
    Color(0xFF2563EB), // Blue
    Color(0xFF10B981), // Green
    Color(0xFFF97316), // Orange
    Color(0xFF8B5CF6), // Purple
    Color(0xFFEC4899), // Pink
    Color(0xFF14B8A6), // Teal
    Color(0xFFF59E0B), // Amber
    Color(0xFF6366F1), // Indigo
  ];

  /// Get a color for a subject based on index
  static Color getSubjectColor(int index) {
    return subjectColors[index % subjectColors.length];
  }
}
