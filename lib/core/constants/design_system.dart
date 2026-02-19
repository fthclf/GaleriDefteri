import 'package:flutter/material.dart';

/// Mobile-first design system constants for Galeri Pro
class DesignSystem {
  // Color palette
  static const Color primaryBlue = Color(0xFF1976D2);
  static const Color turkishRed = Color(0xFFE53935);
  static const Color successGreen = Color(0xFF4CAF50);
  static const Color warningOrange = Color(0xFFFF9800);
  static const Color criticalRed = Color(0xFFF44336);
  
  // Touch target sizes (minimum 44dp for accessibility)
  static const double minTouchTarget = 44.0;
  static const double buttonHeight = 48.0;
  static const double largeButtonHeight = 56.0;
  static const double iconButtonSize = 48.0;
  
  // Spacing system (8dp grid)
  static const double spaceXS = 4.0;
  static const double spaceSM = 8.0;
  static const double spaceMD = 16.0;
  static const double spaceLG = 24.0;
  static const double spaceXL = 32.0;
  static const double spaceXXL = 48.0;
  
  // Typography sizes (minimum 16sp for readability)
  static const double fontSizeXS = 12.0;
  static const double fontSizeSM = 14.0;
  static const double fontSizeMD = 16.0;
  static const double fontSizeLG = 18.0;
  static const double fontSizeXL = 20.0;
  static const double fontSizeXXL = 24.0;
  static const double fontSizeTitle = 28.0;
  
  // Border radius
  static const double radiusSM = 4.0;
  static const double radiusMD = 8.0;
  static const double radiusLG = 12.0;
  static const double radiusXL = 16.0;
  
  // Elevation levels
  static const double elevationSM = 2.0;
  static const double elevationMD = 4.0;
  static const double elevationLG = 8.0;
  
  // Single-handed operation zones (based on 6" screen)
  static const double thumbReachZone = 200.0; // Bottom 200px easily reachable
  static const double comfortableReachZone = 350.0; // Bottom 350px comfortable
  
  // Animation durations
  static const Duration animationFast = Duration(milliseconds: 150);
  static const Duration animationMedium = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);
  
  // Content padding for different screen sizes
  static const EdgeInsets contentPadding = EdgeInsets.all(spaceMD);
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: spaceMD,
    vertical: spaceSM,
  );
  
  // List item heights
  static const double listItemHeight = 72.0;
  static const double compactListItemHeight = 56.0;
  
  // Card specifications
  static const EdgeInsets cardPadding = EdgeInsets.all(spaceMD);
  static const double cardElevation = elevationSM;
  static const BorderRadius cardBorderRadius = BorderRadius.all(
    Radius.circular(radiusMD),
  );
}

/// Mobile-optimized theme configuration
class MobileTheme {
  static ThemeData get lightTheme {
    const colorScheme = ColorScheme.light(
      primary: DesignSystem.primaryBlue,
      secondary: DesignSystem.turkishRed,
      surface: Colors.white,
      background: Color(0xFFF5F5F5),
      error: DesignSystem.criticalRed,
    );
    
    return ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
      
      // Typography optimized for mobile reading
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: DesignSystem.fontSizeTitle,
          fontWeight: FontWeight.bold,
          height: 1.2,
        ),
        headlineLarge: TextStyle(
          fontSize: DesignSystem.fontSizeXXL,
          fontWeight: FontWeight.w600,
          height: 1.3,
        ),
        headlineMedium: TextStyle(
          fontSize: DesignSystem.fontSizeXL,
          fontWeight: FontWeight.w600,
          height: 1.3,
        ),
        titleLarge: TextStyle(
          fontSize: DesignSystem.fontSizeLG,
          fontWeight: FontWeight.w600,
          height: 1.4,
        ),
        titleMedium: TextStyle(
          fontSize: DesignSystem.fontSizeMD,
          fontWeight: FontWeight.w500,
          height: 1.4,
        ),
        bodyLarge: TextStyle(
          fontSize: DesignSystem.fontSizeMD,
          height: 1.5,
        ),
        bodyMedium: TextStyle(
          fontSize: DesignSystem.fontSizeSM,
          height: 1.5,
        ),
        labelLarge: TextStyle(
          fontSize: DesignSystem.fontSizeMD,
          fontWeight: FontWeight.w500,
          height: 1.2,
        ),
      ),
      
      // App bar theme
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: const TextStyle(
          fontSize: DesignSystem.fontSizeLG,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
        toolbarHeight: DesignSystem.largeButtonHeight + DesignSystem.spaceMD,
      ),
      
      // Button themes optimized for touch
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, DesignSystem.buttonHeight),
          padding: const EdgeInsets.symmetric(
            horizontal: DesignSystem.spaceLG,
            vertical: DesignSystem.spaceSM,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
              Radius.circular(DesignSystem.radiusMD),
            ),
          ),
          elevation: DesignSystem.elevationSM,
          textStyle: const TextStyle(
            fontSize: DesignSystem.fontSizeMD,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(double.infinity, DesignSystem.buttonHeight),
          padding: const EdgeInsets.symmetric(
            horizontal: DesignSystem.spaceLG,
            vertical: DesignSystem.spaceSM,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
              Radius.circular(DesignSystem.radiusMD),
            ),
          ),
          textStyle: const TextStyle(
            fontSize: DesignSystem.fontSizeMD,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, DesignSystem.buttonHeight),
          padding: const EdgeInsets.symmetric(
            horizontal: DesignSystem.spaceLG,
            vertical: DesignSystem.spaceSM,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
              Radius.circular(DesignSystem.radiusMD),
            ),
          ),
          side: BorderSide(color: colorScheme.outline),
          textStyle: const TextStyle(
            fontSize: DesignSystem.fontSizeMD,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      
      // Text button for secondary actions
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, DesignSystem.minTouchTarget),
          padding: const EdgeInsets.symmetric(
            horizontal: DesignSystem.spaceMD,
            vertical: DesignSystem.spaceSM,
          ),
          textStyle: const TextStyle(
            fontSize: DesignSystem.fontSizeMD,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      
      // Icon button theme
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(
            DesignSystem.iconButtonSize,
            DesignSystem.iconButtonSize,
          ),
          padding: const EdgeInsets.all(DesignSystem.spaceSM),
        ),
      ),
      
      // Input decoration theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceVariant.withOpacity(0.3),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(DesignSystem.radiusMD),
          ),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(
            Radius.circular(DesignSystem.radiusMD),
          ),
          borderSide: BorderSide(
            color: colorScheme.outline.withOpacity(0.3),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(
            Radius.circular(DesignSystem.radiusMD),
          ),
          borderSide: BorderSide(
            color: colorScheme.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(
            Radius.circular(DesignSystem.radiusMD),
          ),
          borderSide: BorderSide(color: colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(
            Radius.circular(DesignSystem.radiusMD),
          ),
          borderSide: BorderSide(
            color: colorScheme.error,
            width: 2,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: DesignSystem.spaceMD,
          vertical: DesignSystem.spaceSM + 4,
        ),
        hintStyle: TextStyle(
          fontSize: DesignSystem.fontSizeMD,
          color: colorScheme.onSurfaceVariant,
        ),
        labelStyle: const TextStyle(
          fontSize: DesignSystem.fontSizeMD,
        ),
      ),
      
      // Card theme
      cardTheme: CardThemeData(
        elevation: DesignSystem.cardElevation,
        shape: const RoundedRectangleBorder(
          borderRadius: DesignSystem.cardBorderRadius,
        ),
        margin: const EdgeInsets.symmetric(
          horizontal: DesignSystem.spaceMD,
          vertical: DesignSystem.spaceSM,
        ),
      ),
      
      // List tile theme
      listTileTheme: const ListTileThemeData(
        minVerticalPadding: DesignSystem.spaceSM,
        contentPadding: EdgeInsets.symmetric(
          horizontal: DesignSystem.spaceMD,
          vertical: DesignSystem.spaceSM,
        ),
        titleTextStyle: TextStyle(
          fontSize: DesignSystem.fontSizeMD,
          fontWeight: FontWeight.w500,
        ),
        subtitleTextStyle: TextStyle(
          fontSize: DesignSystem.fontSizeSM,
        ),
      ),
      
      // Bottom navigation bar theme
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        type: BottomNavigationBarType.fixed,
        elevation: DesignSystem.elevationMD,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: colorScheme.onSurfaceVariant,
        selectedLabelStyle: const TextStyle(
          fontSize: DesignSystem.fontSizeXS,
          fontWeight: FontWeight.w500,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: DesignSystem.fontSizeXS,
        ),
      ),
      
      // Floating action button theme
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: DesignSystem.elevationMD,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(DesignSystem.radiusXL),
          ),
        ),
      ),
      
      // Chip theme
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceVariant,
        selectedColor: colorScheme.primaryContainer,
        labelStyle: const TextStyle(
          fontSize: DesignSystem.fontSizeSM,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: DesignSystem.spaceSM,
          vertical: DesignSystem.spaceSM,
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(DesignSystem.radiusLG),
          ),
        ),
      ),
      
      // Dialog theme
      dialogTheme: const DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(DesignSystem.radiusLG),
          ),
        ),
        titleTextStyle: TextStyle(
          fontSize: DesignSystem.fontSizeLG,
          fontWeight: FontWeight.w600,
        ),
        contentTextStyle: TextStyle(
          fontSize: DesignSystem.fontSizeMD,
        ),
      ),
      
      // Snack bar theme
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: TextStyle(
          color: colorScheme.onInverseSurface,
          fontSize: DesignSystem.fontSizeMD,
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(DesignSystem.radiusMD),
          ),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      
      // Visual density for mobile
      visualDensity: VisualDensity.adaptivePlatformDensity,
      splashFactory: InkRipple.splashFactory,
    );
  }
}