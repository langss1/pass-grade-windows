
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Colors - Updated Palette
  // "Gradien Navy ke Gold" components
  static const Color navyPrimary = Color(0xFF1E3A8A); 
  static const Color goldSecondary = Color(0xFFFFD700); 
  static const Color white = Color(0xFFFFFFFF); 

  // Aliases for backward compatibility (mapped to new theme)
  static const Color cyanPrimary = navyPrimary; 

  static const LinearGradient navyGoldGradient = LinearGradient(
    colors: [navyPrimary, goldSecondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Deprecated but kept for compatibility if needed, aliased to new one
  static const LinearGradient cyanGoldGradient = navyGoldGradient;

  // Light Mode Colors
  static const Color lightBackground = white; 
  static const Color lightSurface = Color(0xFFF8FAFC); 
  static const Color lightTextPrimary = Colors.black; 
  static const Color lightTextSecondary = Colors.black87;
  
  // Dark Mode Colors
  static const Color darkBackground = Color(0xFF0F172A); 
  static const Color darkSurface = Color(0xFF1E293B); 
  static const Color darkTextPrimary = Colors.white;
  static const Color darkTextSecondary = Colors.white; // Strict white

  static const Color primary = Color(0xFF1E293B); 
  static const Color secondary = navyPrimary; // Use Navy as main accent
  
  static const Color success = Color(0xFF10B981); 
  static const Color warning = Color(0xFFF59E0B); 
  static const Color error = Color(0xFFEF4444); 

  // Text Styles
  static TextStyle get headlineLarge => GoogleFonts.outfit(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.5,
  );
  
  static TextStyle get headlineMedium => GoogleFonts.outfit(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
  );

  static TextStyle get titleLarge => GoogleFonts.outfit(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
  );

  static TextStyle get bodyLarge => GoogleFonts.plusJakartaSans(
    fontSize: 16,
    fontWeight: FontWeight.w400,
  );

  static TextStyle get bodyMedium => GoogleFonts.plusJakartaSans(
    fontSize: 14,
    fontWeight: FontWeight.w400,
  );

  // Light Theme
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBackground,
      primaryColor: primary,
      colorScheme: ColorScheme.light(
        primary: primary, 
        secondary: secondary,
        surface: lightSurface,
        background: lightBackground,
        error: error,
      ),
      textTheme: TextTheme(
        headlineLarge: headlineLarge.copyWith(color: lightTextPrimary),
        headlineMedium: headlineMedium.copyWith(color: lightTextPrimary),
        titleLarge: titleLarge.copyWith(color: lightTextPrimary),
        bodyLarge: bodyLarge.copyWith(color: lightTextSecondary),
        bodyMedium: bodyMedium.copyWith(color: lightTextSecondary),
      ),
      cardTheme: CardTheme(
        color: lightBackground, 
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.grey.withOpacity(0.1)),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: titleLarge.copyWith(color: lightTextPrimary),
        iconTheme: IconThemeData(color: lightTextPrimary),
      ),
    );
  }

  // Dark Theme
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBackground,
      primaryColor: Colors.white,
      colorScheme: ColorScheme.dark(
        primary: Colors.white,
        secondary: secondary,
        surface: darkSurface,
        background: darkBackground,
        error: error,
      ),
      textTheme: TextTheme(
        headlineLarge: headlineLarge.copyWith(color: darkTextPrimary),
        headlineMedium: headlineMedium.copyWith(color: darkTextPrimary),
        titleLarge: titleLarge.copyWith(color: darkTextPrimary),
        bodyLarge: bodyLarge.copyWith(color: darkTextSecondary),
        bodyMedium: bodyMedium.copyWith(color: darkTextSecondary),
      ),
      cardTheme: CardTheme(
        color: darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withOpacity(0.05)),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: titleLarge.copyWith(color: darkTextPrimary),
        iconTheme: IconThemeData(color: darkTextPrimary),
      ),
    );
  }
}
