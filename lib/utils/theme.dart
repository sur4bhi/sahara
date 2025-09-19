import 'package:flutter/material.dart';

class AppTheme {
  // Colors
  static const Color primaryColor = Color(0xFF4A90E2);
  static const Color primaryDarkColor = Color(0xFF2C5F8F);
  static const Color secondaryColor = Color(0xFF7ED321);
  static const Color accentColor = Color(0xFFFF9500);
  static const Color errorColor = Color(0xFFD0021B);
  static const Color successColor = Color(0xFF50E3C2);
  static const Color warningColor = Color(0xFFFFD700);
  
  // Senior-friendly colors
  static const Color backgroundLight = Color(0xFFFAFAFA);
  static const Color backgroundDark = Color(0xFF1E1E1E);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF2D2D2D);
  static const Color textPrimary = Color(0xFF2C3E50);
  static const Color textSecondary = Color(0xFF7F8C8D);
  static const Color textLight = Color(0xFFFFFFFF);
  static const Color divider = Color(0xFFE8E8E8);
  
  // Font sizes (larger for seniors)
  static const double headlineLarge = 32.0;
  static const double headlineMedium = 28.0;
  static const double headlineSmall = 24.0;
  static const double titleLarge = 22.0;
  static const double titleMedium = 20.0;
  static const double titleSmall = 18.0;
  static const double bodyLarge = 18.0;
  static const double bodyMedium = 16.0;
  static const double bodySmall = 14.0;
  static const double labelLarge = 16.0;
  static const double labelMedium = 14.0;
  static const double labelSmall = 12.0;

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.light,
        primary: primaryColor,
        secondary: secondaryColor,
        tertiary: accentColor,
        error: errorColor,
        surface: cardLight,
        background: backgroundLight,
      ),
      
      // Typography with larger fonts
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          fontSize: headlineLarge,
          fontWeight: FontWeight.bold,
          color: textPrimary,
          height: 1.3,
        ),
        headlineMedium: TextStyle(
          fontSize: headlineMedium,
          fontWeight: FontWeight.w600,
          color: textPrimary,
          height: 1.3,
        ),
        headlineSmall: TextStyle(
          fontSize: headlineSmall,
          fontWeight: FontWeight.w600,
          color: textPrimary,
          height: 1.4,
        ),
        titleLarge: TextStyle(
          fontSize: titleLarge,
          fontWeight: FontWeight.w600,
          color: textPrimary,
          height: 1.4,
        ),
        titleMedium: TextStyle(
          fontSize: titleMedium,
          fontWeight: FontWeight.w500,
          color: textPrimary,
          height: 1.4,
        ),
        titleSmall: TextStyle(
          fontSize: titleSmall,
          fontWeight: FontWeight.w500,
          color: textSecondary,
          height: 1.4,
        ),
        bodyLarge: TextStyle(
          fontSize: bodyLarge,
          color: textPrimary,
          height: 1.5,
        ),
        bodyMedium: TextStyle(
          fontSize: bodyMedium,
          color: textPrimary,
          height: 1.5,
        ),
        bodySmall: TextStyle(
          fontSize: bodySmall,
          color: textSecondary,
          height: 1.5,
        ),
        labelLarge: TextStyle(
          fontSize: labelLarge,
          fontWeight: FontWeight.w500,
          color: textPrimary,
        ),
        labelMedium: TextStyle(
          fontSize: labelMedium,
          fontWeight: FontWeight.w500,
          color: textSecondary,
        ),
        labelSmall: TextStyle(
          fontSize: labelSmall,
          fontWeight: FontWeight.w400,
          color: textSecondary,
        ),
      ),
      
      // Button themes with larger sizes
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: Size(120, 56), // Larger touch targets
          textStyle: TextStyle(fontSize: bodyLarge, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
      ),
      
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: Size(120, 56),
          textStyle: TextStyle(fontSize: bodyLarge, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: Size(120, 56),
          textStyle: TextStyle(fontSize: bodyLarge, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          side: BorderSide(width: 2),
        ),
      ),
      
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: Size(88, 48),
          textStyle: TextStyle(fontSize: bodyMedium, fontWeight: FontWeight.w600),
        ),
      ),
      
      // Card theme
      cardTheme: CardTheme(
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      
      // Input decoration theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: divider, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: divider, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: errorColor, width: 2),
        ),
        labelStyle: TextStyle(fontSize: bodyMedium),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      
      // App bar theme
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: primaryColor,
        foregroundColor: textLight,
        titleTextStyle: TextStyle(
          fontSize: titleLarge,
          fontWeight: FontWeight.w600,
          color: textLight,
        ),
        iconTheme: IconThemeData(color: textLight, size: 28),
      ),
      
      // Icon theme with larger icons
      iconTheme: IconThemeData(
        size: 28,
        color: textSecondary,
      ),
      
      // Floating action button theme
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accentColor,
        foregroundColor: textLight,
        iconSize: 32,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      
      // Bottom navigation bar theme
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: cardLight,
        selectedItemColor: primaryColor,
        unselectedItemColor: textSecondary,
        selectedLabelStyle: TextStyle(fontSize: labelMedium, fontWeight: FontWeight.w600),
        unselectedLabelStyle: TextStyle(fontSize: labelSmall),
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      
      // Divider theme
      dividerTheme: DividerThemeData(
        color: divider,
        thickness: 1,
        space: 32,
      ),
      
      // Slider theme
      sliderTheme: SliderThemeData(
        thumbShape: RoundSliderThumbShape(enabledThumbRadius: 12),
        trackHeight: 6,
      ),
      
      // Switch theme
      switchTheme: SwitchThemeData(
        thumbColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return primaryColor;
          }
          return null;
        }),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.dark,
        primary: primaryColor,
        secondary: secondaryColor,
        tertiary: accentColor,
        error: errorColor,
        surface: cardDark,
        background: backgroundDark,
      ),
      
      // Use same text theme but with light colors
      textTheme: lightTheme.textTheme.copyWith(
        headlineLarge: lightTheme.textTheme.headlineLarge?.copyWith(color: textLight),
        headlineMedium: lightTheme.textTheme.headlineMedium?.copyWith(color: textLight),
        headlineSmall: lightTheme.textTheme.headlineSmall?.copyWith(color: textLight),
        titleLarge: lightTheme.textTheme.titleLarge?.copyWith(color: textLight),
        titleMedium: lightTheme.textTheme.titleMedium?.copyWith(color: textLight),
        titleSmall: lightTheme.textTheme.titleSmall?.copyWith(color: Colors.grey[300]),
        bodyLarge: lightTheme.textTheme.bodyLarge?.copyWith(color: textLight),
        bodyMedium: lightTheme.textTheme.bodyMedium?.copyWith(color: textLight),
        bodySmall: lightTheme.textTheme.bodySmall?.copyWith(color: Colors.grey[400]),
        labelLarge: lightTheme.textTheme.labelLarge?.copyWith(color: textLight),
        labelMedium: lightTheme.textTheme.labelMedium?.copyWith(color: Colors.grey[300]),
        labelSmall: lightTheme.textTheme.labelSmall?.copyWith(color: Colors.grey[400]),
      ),
      
      // Inherit button themes from light theme
      elevatedButtonTheme: lightTheme.elevatedButtonTheme,
      filledButtonTheme: lightTheme.filledButtonTheme,
      outlinedButtonTheme: lightTheme.outlinedButtonTheme,
      textButtonTheme: lightTheme.textButtonTheme,
      
      // Card theme for dark mode
      cardTheme: lightTheme.cardTheme?.copyWith(
        color: cardDark,
      ),
      
      // Input decoration for dark mode
      inputDecorationTheme: lightTheme.inputDecorationTheme?.copyWith(
        fillColor: cardDark,
      ),
      
      // App bar for dark mode
      appBarTheme: lightTheme.appBarTheme?.copyWith(
        backgroundColor: backgroundDark,
      ),
      
      // Icon theme
      iconTheme: lightTheme.iconTheme?.copyWith(
        color: Colors.grey[300],
      ),
      
      // Bottom navigation bar for dark mode
      bottomNavigationBarTheme: lightTheme.bottomNavigationBarTheme?.copyWith(
        backgroundColor: cardDark,
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.grey[400],
      ),
      
      // Other inherited themes
      floatingActionButtonTheme: lightTheme.floatingActionButtonTheme,
      dividerTheme: lightTheme.dividerTheme?.copyWith(
        color: Colors.grey[800],
      ),
      sliderTheme: lightTheme.sliderTheme,
      switchTheme: lightTheme.switchTheme,
    );
  }
}

// Custom button styles for specific use cases
class SeniorButtonStyles {
  static ButtonStyle get primaryLarge => ElevatedButton.styleFrom(
    minimumSize: Size(double.infinity, 64),
    textStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
    elevation: 4,
  );
  
  static ButtonStyle get secondaryLarge => OutlinedButton.styleFrom(
    minimumSize: Size(double.infinity, 64),
    textStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
    side: BorderSide(width: 3),
  );
  
  static ButtonStyle get voiceButton => FilledButton.styleFrom(
    backgroundColor: AppTheme.accentColor,
    minimumSize: Size(72, 72),
    shape: CircleBorder(),
    elevation: 6,
  );
}