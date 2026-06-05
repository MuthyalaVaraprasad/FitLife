import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const String fontOutfit = 'Outfit';
  
  // Theme mode toggle state placeholder (managed by provider)
  static bool isDarkMode = true;

  // Dark Theme Colors
  static const Color darkBgPrimary = Color(0xFF0B0C1E);
  static const Color darkBgSecondary = Color(0xFF131429);
  static const Color darkCardBg = Color(0x15FFFFFF);
  static const Color darkBorder = Color(0x1FFFFFFF);
  
  // Neon Palette
  static const Color neonPurple = Color(0xFF9D4EDD);
  static const Color neonPink = Color(0xFFFF007F);
  static const Color neonViolet = Color(0xFF7B2CBF);
  static const Color neonBlue = Color(0xFF00E5FF);
  static const Color neonGreen = Color(0xFF00E676);
  static const Color accentOrange = Color(0xFFFF9100);

  // Gradients
  static const LinearGradient purpleGradient = LinearGradient(
    colors: [neonPurple, neonViolet],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient pinkPurpleGradient = LinearGradient(
    colors: [neonPink, neonPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkCardGradient = LinearGradient(
    colors: [Color(0x1AFFFFFF), Color(0x05FFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [darkBgPrimary, darkBgSecondary],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Light Theme Colors (Optional, for Dark Mode Toggle support)
  static const Color lightBgPrimary = Color(0xFFF8F9FA);
  static const Color lightBgSecondary = Color(0xFFE9ECEF);
  static const Color lightCardBg = Colors.white;
  static const Color lightBorder = Color(0xFFDEE2E6);

  // Get active background color
  static Color get bgPrimary => isDarkMode ? darkBgPrimary : lightBgPrimary;
  static Color get bgSecondary => isDarkMode ? darkBgSecondary : lightBgSecondary;
  static Color get cardBg => isDarkMode ? darkCardBg : lightCardBg;
  static Color get borderColor => isDarkMode ? darkBorder : lightBorder;
  static Color get textColorPrimary => isDarkMode ? Colors.white : Colors.black87;
  static Color get textColorSecondary => isDarkMode ? Colors.white60 : Colors.black54;

  // Glassmorphic Card Decoration
  static BoxDecoration glassDecoration({
    Color? color,
    BorderRadius? borderRadius,
    bool showBorder = true,
    bool glow = false,
  }) {
    return BoxDecoration(
      color: color ?? (isDarkMode ? darkCardBg : Colors.white.withOpacity(0.85)),
      borderRadius: borderRadius ?? BorderRadius.circular(16),
      border: showBorder 
        ? Border.all(color: isDarkMode ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.08), width: 1.0)
        : null,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(isDarkMode ? 0.4 : 0.05),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
        if (glow && isDarkMode)
          BoxShadow(
            color: neonPurple.withOpacity(0.15),
            blurRadius: 16,
            offset: const Offset(0, 0),
            spreadRadius: 1,
          ),
      ],
    );
  }

  // ThemeData getter
  static ThemeData get themeData {
    final baseTheme = isDarkMode ? ThemeData.dark() : ThemeData.light();
    
    return baseTheme.copyWith(
      scaffoldBackgroundColor: bgPrimary,
      primaryColor: neonPurple,
      colorScheme: baseTheme.colorScheme.copyWith(
        primary: neonPurple,
        secondary: neonViolet,
        surface: bgSecondary,
        background: bgPrimary,
        error: Colors.redAccent,
        brightness: isDarkMode ? Brightness.dark : Brightness.light,
      ),
      textTheme: GoogleFonts.outfitTextTheme(baseTheme.textTheme).copyWith(
        displayLarge: GoogleFonts.outfit(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: textColorPrimary,
        ),
        headlineMedium: GoogleFonts.outfit(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: textColorPrimary,
        ),
        titleLarge: GoogleFonts.outfit(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textColorPrimary,
        ),
        bodyLarge: GoogleFonts.outfit(
          fontSize: 16,
          color: textColorPrimary,
        ),
        bodyMedium: GoogleFonts.outfit(
          fontSize: 14,
          color: textColorSecondary,
        ),
      ),
      cardTheme: CardTheme(
        color: cardBg,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: borderColor,
            width: 1,
          ),
        ),
      ),
    );
  }
}
