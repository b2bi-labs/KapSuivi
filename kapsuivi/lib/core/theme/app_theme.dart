import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Thèmes Material 3 clair et sombre de KapSuivi.
class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        // Contrôles de sélection en secondary (surbrillance)
        radioTheme: RadioThemeData(
          fillColor: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.selected)
                  ? AppColors.secondaryDark
                  : null),
        ),
        checkboxTheme: CheckboxThemeData(
          fillColor: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.selected)
                  ? AppColors.secondaryDark
                  : null),
        ),
        switchTheme: _switchTheme,
        colorScheme: const ColorScheme(
          brightness: Brightness.light,
          primary: AppColors.primary,
          onPrimary: Colors.white,
          primaryContainer: Color(0xFFB0E0EC),
          onPrimaryContainer: AppColors.primaryDark,
          secondary: AppColors.secondary,
          onSecondary: AppColors.primaryDark,
          secondaryContainer: AppColors.secondaryLight,
          onSecondaryContainer: AppColors.primaryDark,
          tertiary: AppColors.accent,
          onTertiary: Colors.white,
          tertiaryContainer: Color(0xFFFFDFA0),
          onTertiaryContainer: Color(0xFF3A2800),
          error: AppColors.error,
          onError: Colors.white,
          errorContainer: Color(0xFFFFDAD6),
          onErrorContainer: Color(0xFF410002),
          surface: AppColors.surfaceLight,
          onSurface: AppColors.textPrimaryLight,
          onSurfaceVariant: AppColors.textSecondaryLight,
          outline: Color(0xFF6F8E96),
          outlineVariant: Color(0xFFBFD8DF),
          shadow: Colors.black,
          scrim: Colors.black,
          inverseSurface: Color(0xFF1E3137),
          onInverseSurface: Color(0xFFEBF3F6),
          inversePrimary: AppColors.secondary,
        ),
        cardTheme: CardThemeData(
          color: AppColors.cardLight,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFBFD8DF), width: 1),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
        navigationRailTheme: const NavigationRailThemeData(
          backgroundColor: AppColors.primary,
          selectedIconTheme: IconThemeData(color: Colors.white),
          unselectedIconTheme: IconThemeData(color: Color(0xFFB0D8E0)),
          selectedLabelTextStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          unselectedLabelTextStyle: TextStyle(color: Color(0xFFB0D8E0)),
          indicatorColor: AppColors.primaryLight,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
        ),
        chipTheme: ChipThemeData(
          backgroundColor: AppColors.secondaryLight,
          labelStyle: const TextStyle(color: AppColors.primaryDark),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFBFD8DF)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFBFD8DF)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary, width: 2),
          ),
        ),
      );

  /// Interrupteurs : piste `secondary` et **point `primary`** quand actif, pour
  /// un contraste suffisant (le point `secondaryDark` sur piste `secondary` se
  /// distinguait mal). Commun aux thèmes clair et sombre.
  static final SwitchThemeData _switchTheme = SwitchThemeData(
    thumbColor: WidgetStateProperty.resolveWith((states) =>
        states.contains(WidgetState.selected) ? AppColors.primary : null),
    trackColor: WidgetStateProperty.resolveWith((states) =>
        states.contains(WidgetState.selected) ? AppColors.secondary : null),
  );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        switchTheme: _switchTheme,
        colorScheme: const ColorScheme(
          brightness: Brightness.dark,
          primary: AppColors.secondary,
          onPrimary: AppColors.primaryDark,
          primaryContainer: AppColors.primary,
          onPrimaryContainer: AppColors.secondaryLight,
          secondary: AppColors.secondaryDark,
          onSecondary: AppColors.primaryDark,
          secondaryContainer: Color(0xFF2A5050),
          onSecondaryContainer: AppColors.secondaryLight,
          tertiary: AppColors.accent,
          onTertiary: Color(0xFF3A2800),
          tertiaryContainer: Color(0xFF553B00),
          onTertiaryContainer: Color(0xFFFFDFA0),
          error: Color(0xFFFFB4AB),
          onError: Color(0xFF690005),
          errorContainer: Color(0xFF93000A),
          onErrorContainer: Color(0xFFFFDAD6),
          surface: AppColors.surfaceDark,
          onSurface: AppColors.textPrimaryDark,
          onSurfaceVariant: AppColors.textSecondaryDark,
          outline: Color(0xFF4A6E78),
          outlineVariant: Color(0xFF2A4550),
          shadow: Colors.black,
          scrim: Colors.black,
          inverseSurface: Color(0xFFDBEDF2),
          onInverseSurface: Color(0xFF1E3137),
          inversePrimary: AppColors.primary,
        ),
        cardTheme: CardThemeData(
          color: AppColors.cardDark,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFF2A4550), width: 1),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0D1B1E),
          foregroundColor: AppColors.textPrimaryDark,
          elevation: 0,
          centerTitle: false,
        ),
        navigationRailTheme: const NavigationRailThemeData(
          backgroundColor: Color(0xFF0D1B1E),
          selectedIconTheme: IconThemeData(color: AppColors.secondary),
          unselectedIconTheme: IconThemeData(color: Color(0xFF4A6E78)),
          selectedLabelTextStyle: TextStyle(color: AppColors.secondary, fontWeight: FontWeight.w600),
          unselectedLabelTextStyle: TextStyle(color: Color(0xFF4A6E78)),
          indicatorColor: AppColors.primary,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.cardDark,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2A4550)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2A4550)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.secondary, width: 2),
          ),
        ),
      );
}
