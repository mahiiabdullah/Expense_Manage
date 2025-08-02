import 'package:flutter/material.dart';

class AppTheme {
  static const Color incomeColor = Color(0xFF10B981);
  static const Color expenseColor = Color(0xFFEF4444);
  static const Color balanceColor = Color(0xFF6366F1);
  
  // Light theme colors
  static const Color lightPrimary = Color(0xFF6366F1);
  static const Color lightSecondary = Color(0xFF8B5CF6);
  static const Color lightSurface = Color(0xFFFAFAFA);
  static const Color lightBackground = Color(0xFFFFFFFF);
  static const Color lightOnBackground = Color(0xFF1F2937);
  static const Color lightOnSurface = Color(0xFF374151);
  
  // Dark theme colors
  static const Color darkPrimary = Color(0xFF818CF8);
  static const Color darkSecondary = Color(0xFFA78BFA);
  static const Color darkSurface = Color(0xFF1F2937);
  static const Color darkBackground = Color(0xFF111827);
  static const Color darkOnBackground = Color(0xFFF9FAFB);
  static const Color darkOnSurface = Color(0xFFE5E7EB);
  
  // Enhanced dark theme colors for better contrast
  static const Color darkCardSurface = Color(0xFF374151);
  static const Color darkInputSurface = Color(0xFF4B5563);
  static const Color darkBorder = Color(0xFF6B7280);
  
  // Gradient colors
  static const Color primaryGradientStart = Color(0xFF667eea);
  static const Color primaryGradientEnd = Color(0xFF764ba2);
  
  // Light gradients
  static const Color lightGradientStart = Color(0xFF667eea);
  static const Color lightGradientEnd = Color(0xFF764ba2);
  
  // Dark gradients
  static const Color darkGradientStart = Color(0xFF2D1B69);
  static const Color darkGradientEnd = Color(0xFF11998e);
  
  static const Color incomeGradientStart = Color(0xFF11998e);
  static const Color incomeGradientEnd = Color(0xFF38ef7d);
  
  static const Color expenseGradientStart = Color(0xFFfc4a1a);
  static const Color expenseGradientEnd = Color(0xFFf7b733);

  static LinearGradient get primaryGradient => const LinearGradient(
    colors: [primaryGradientStart, primaryGradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get lightGradient => const LinearGradient(
    colors: [lightGradientStart, lightGradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get darkGradient => const LinearGradient(
    colors: [darkGradientStart, darkGradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get incomeGradient => const LinearGradient(
    colors: [incomeGradientStart, incomeGradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get expenseGradient => const LinearGradient(
    colors: [expenseGradientStart, expenseGradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: lightPrimary,
      brightness: Brightness.light,
      primary: lightPrimary,
      secondary: lightSecondary,
      surface: lightSurface,
      background: lightBackground,
      onBackground: lightOnBackground,
      onSurface: lightOnSurface,
    ),
    scaffoldBackgroundColor: lightBackground,
    cardTheme: CardTheme(
      elevation: 3,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      color: lightSurface,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 1,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: lightOnBackground,
      ),
      iconTheme: IconThemeData(color: lightOnBackground),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 2,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        backgroundColor: lightPrimary,
        foregroundColor: Colors.white,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: lightPrimary,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      filled: true,
      fillColor: Colors.grey.shade50,
      labelStyle: TextStyle(color: lightOnSurface),
      hintStyle: TextStyle(color: lightOnSurface.withOpacity(0.6)),
    ),
    textTheme: TextTheme(
      headlineSmall: TextStyle(
        color: lightOnBackground,
        fontWeight: FontWeight.bold,
      ),
      bodyMedium: TextStyle(
        color: lightOnSurface,
      ),
      bodySmall: TextStyle(
        color: lightOnSurface.withOpacity(0.7),
      ),
    ),
    iconTheme: IconThemeData(color: lightOnSurface),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: darkPrimary,
      brightness: Brightness.dark,
      primary: darkPrimary,
      secondary: darkSecondary,
      surface: darkSurface,
      background: darkBackground,
      onBackground: darkOnBackground,
      onSurface: darkOnSurface,
    ),
    scaffoldBackgroundColor: darkBackground,
    cardTheme: CardTheme(
      elevation: 3,
      shadowColor: Colors.black.withOpacity(0.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      color: darkCardSurface,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 1,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: darkOnBackground,
      ),
      iconTheme: IconThemeData(color: darkOnBackground),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 2,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        backgroundColor: darkPrimary,
        foregroundColor: darkBackground,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: darkPrimary,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      filled: true,
      fillColor: darkInputSurface,
      labelStyle: TextStyle(color: darkOnSurface),
      hintStyle: TextStyle(color: darkOnSurface.withOpacity(0.6)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: darkBorder.withOpacity(0.5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: darkPrimary, width: 2),
      ),
    ),
    textTheme: TextTheme(
      headlineSmall: TextStyle(
        color: darkOnBackground,
        fontWeight: FontWeight.bold,
      ),
      bodyMedium: TextStyle(
        color: darkOnSurface,
      ),
      bodySmall: TextStyle(
        color: darkOnSurface.withOpacity(0.7),
      ),
    ),
    iconTheme: IconThemeData(color: darkOnSurface),
  );
}
