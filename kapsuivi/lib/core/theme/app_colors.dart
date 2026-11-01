import 'package:flutter/material.dart';

/// Palette de couleurs KapSuivi.
class AppColors {
  AppColors._();

  // Couleurs de marque
  static const Color primary = Color(0xFF005F73);
  static const Color secondary = Color(0xFF94D2BD);
  static const Color accent = Color(0xFFEE9B00);

  // Variantes primary
  static const Color primaryLight = Color(0xFF0A7890);
  static const Color primaryDark = Color(0xFF004557);

  // Variantes secondary
  static const Color secondaryLight = Color(0xFFB8E3D5);
  static const Color secondaryDark = Color(0xFF6FB5A0);

  // Neutres
  static const Color surfaceLight = Color(0xFFF8FAFA);
  static const Color surfaceDark = Color(0xFF121820);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF1E272F);

  // Sémantiques
  static const Color error = Color(0xFFBA1A1A);
  static const Color success = Color(0xFF1B6B3A);
  static const Color warning = Color(0xFFEE9B00);
  static const Color info = Color(0xFF005F73);

  // Texte
  static const Color textPrimaryLight = Color(0xFF0D1B1E);
  static const Color textSecondaryLight = Color(0xFF4A6572);
  static const Color textPrimaryDark = Color(0xFFE0F2F5);
  static const Color textSecondaryDark = Color(0xFF90B4BC);

  /// Palette de sélection (Material Design, teinte 500), valeurs ARGB.
  /// Partagée par les tags et les plages d'interprétation des scores.
  static const List<int> palette = [
    0xFFF44336, // Red
    0xFFE91E63, // Pink
    0xFF9C27B0, // Purple
    0xFF673AB7, // Deep Purple
    0xFF3F51B5, // Indigo
    0xFF2196F3, // Blue
    0xFF03A9F4, // Light Blue
    0xFF009688, // Teal
    0xFF4CAF50, // Green
    0xFFFF9800, // Orange
    0xFF795548, // Brown
    0xFF607D8B, // Blue Grey
  ];
}
