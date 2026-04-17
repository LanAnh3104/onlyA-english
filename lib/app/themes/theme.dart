// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Brand Colors - Core
  static const Color primary = Color(0xFF3B82F6); // Royal Blue
  static const Color accent = Color(0xFFFF7F50); // Coral
  static const Color success = Color(0xFF10B981); // Mint-ish Green
  static const Color error = Color(0xFFF43F5E); // Rose Red
  static const Color warning = Color(0xFFF59E0B); // Amber

  // Light Palette
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color textPrimaryLight = Color(0xFF1E293B);
  static const Color textSecondaryLight = Color(0xFF64748B);
  static const Color borderLight = Color(0xFFE2E8F0);

  // Dark Palette (Premium Slate/Navy)
  static const Color backgroundDark = Color(0xFF0F172A); // Slate 900
  static const Color surfaceDark = Color(0xFF1E293B);    // Slate 800
  static const Color textPrimaryDark = Color(0xFFF8FAFC); // Slate 50
  static const Color textSecondaryDark = Color(0xFF94A3B8); // Slate 400
  static const Color borderDark = Color(0xFF334155);    // Slate 700

  // Dynamic Color Getters - Using Get.theme for live updates
  static Color get background => Get.theme.scaffoldBackgroundColor;
  static Color get surface => Get.theme.cardColor;
  static Color get cardBg => Get.theme.cardColor;
  static Color get textPrimary => Get.theme.textTheme.bodyLarge?.color ?? (Get.isDarkMode ? textPrimaryDark : textPrimaryLight);
  static Color get textSecondary => Get.theme.textTheme.bodyMedium?.color ?? (Get.isDarkMode ? textSecondaryDark : textSecondaryLight);
  static Color get border => Get.isDarkMode ? borderDark : borderLight;
  
  // Auth Cosmic Glow Colors
  static const Color authGradientStart = Color(0xFF1E293B); // Deep Navy
  static const Color authGradientMid = Color(0xFF4F46E5);   // Indigo
  static const Color authGradientEnd = Color(0xFF7C3AED);   // Violet
  static const Color glassWhite = Color(0x26FFFFFF);        // White with 15% opacity

  // Premium Light Theme Configuration
  static final lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: primary,
    scaffoldBackgroundColor: backgroundLight,
    cardColor: surfaceLight,
    
    colorScheme: ColorScheme.light(
      primary: primary,
      secondary: accent,
      surface: surfaceLight,
      background: backgroundLight,
      error: error,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: textPrimaryLight,
      onBackground: textPrimaryLight,
    ),

    textTheme: GoogleFonts.outfitTextTheme(ThemeData.light().textTheme).copyWith(
      displayLarge: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold, color: textPrimaryLight),
      titleLarge: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w700, color: textPrimaryLight),
      bodyLarge: GoogleFonts.outfit(fontSize: 16, color: textPrimaryLight, height: 1.5),
      bodyMedium: GoogleFonts.outfit(fontSize: 14, color: textSecondaryLight),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 8,
        shadowColor: primary.withOpacity(0.3),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceLight,
      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: borderLight)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: borderLight)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: primary, width: 2)),
      hintStyle: GoogleFonts.outfit(color: textSecondaryLight.withOpacity(0.7)),
    ),
  );

  // Premium Dark Theme Configuration
  static final darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: primary,
    scaffoldBackgroundColor: backgroundDark,
    cardColor: surfaceDark,
    
    colorScheme: ColorScheme.dark(
      primary: primary,
      secondary: accent,
      surface: surfaceDark,
      background: backgroundDark,
      error: error,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: textPrimaryDark,
      onBackground: textPrimaryDark,
    ),

    textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme).copyWith(
      displayLarge: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold, color: textPrimaryDark),
      titleLarge: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w700, color: textPrimaryDark),
      bodyLarge: GoogleFonts.outfit(fontSize: 16, color: textPrimaryDark, height: 1.5),
      bodyMedium: GoogleFonts.outfit(fontSize: 14, color: textSecondaryDark),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceDark,
      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: borderDark)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: borderDark)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: primary, width: 2)),
      hintStyle: GoogleFonts.outfit(color: textSecondaryDark.withOpacity(0.7)),
    ),
  );

  // Legacy mappings for code compatibility
  static Color get blue => primary;
  static Color get orange => accent;
  static Color get color_appbar => surface;
  static Color get light_blue => const Color(0xFFE0F2FE);
}

