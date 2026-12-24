import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Official AirVault brand color palette and semantic color roles.
///
/// Only the four official brand colors are used:
/// Navy Blue (#061B45), Electric Blue (#087CEB), Cyan (#08C8E8), White (#FFFFFF).
class AppColors {
  AppColors._();

  // Official Brand Colors
  static const Color navyBlue = Color(0xFF061B45);
  static const Color electricBlue = Color(0xFF087CEB);
  static const Color cyan = Color(0xFF08C8E8);
  static const Color white = Color(0xFFFFFFFF);

  // True Neutral Obsidian-Charcoal Dark Surfaces (zero muddy blue cast)
  static const Color darkCanvas = Color(0xFF0A0A0C);
  static const Color darkSurface = Color(0xFF141418);
  static const Color darkInputFill = Color(0xFF1C1C22);
  static const Color darkBorder = Color(0xFF2A2A34);
  static const Color darkMutedText = Color(0xFFA1A1AA);

  // Semantic Color Usage
  static const Color primary = navyBlue;
  static const Color secondary = electricBlue;
  static const Color accent = cyan;
  static const Color background = white;
  static const Color darkBackground = darkCanvas;

  static const Color primaryText = navyBlue;
  static const Color secondaryText = electricBlue;

  static const Color buttonBackground = electricBlue;
  static const Color buttonText = white;

  static const Color iconHighlight = cyan;

  static const Color inputBorder = electricBlue;
  static const Color inputFocusBorder = cyan;
}

/// Reusable Poppins typography styles for AirVault.
class AppTextStyles {
  AppTextStyles._();

  static TextStyle get displayHeading => GoogleFonts.poppins(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.primaryText,
  );

  static TextStyle get sectionHeading => GoogleFonts.poppins(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.primaryText,
  );

  static TextStyle get cardHeading => GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.primaryText,
  );

  static TextStyle get bodyText => GoogleFonts.poppins(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.primaryText,
  );

  static TextStyle get buttonText => GoogleFonts.poppins(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppColors.buttonText,
  );

  static TextStyle get smallText => GoogleFonts.poppins(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.secondaryText,
  );

  static TextTheme buildTextTheme({required bool isDark}) {
    final Color mainTextColor = isDark
        ? AppColors.white
        : AppColors.primaryText;
    final Color secondaryTextColor = isDark
        ? AppColors.accent
        : AppColors.secondaryText;

    return TextTheme(
      displaySmall: displayHeading.copyWith(color: mainTextColor),
      headlineMedium: displayHeading.copyWith(color: mainTextColor),
      headlineSmall: sectionHeading.copyWith(color: mainTextColor),
      titleLarge: sectionHeading.copyWith(color: mainTextColor),
      titleMedium: cardHeading.copyWith(color: mainTextColor),
      titleSmall: cardHeading.copyWith(color: secondaryTextColor),
      bodyLarge: bodyText.copyWith(color: mainTextColor),
      bodyMedium: bodyText.copyWith(color: mainTextColor),
      bodySmall: smallText.copyWith(color: secondaryTextColor),
      labelLarge: buttonText,
      labelMedium: smallText.copyWith(
        fontWeight: FontWeight.w600,
        color: mainTextColor,
      ),
      labelSmall: smallText.copyWith(color: secondaryTextColor),
    );
  }
}

/// Official AirVault light and dark theme configurations.
class AppTheme {
  AppTheme._();

  static const ColorScheme _lightColorScheme = ColorScheme.light(
    primary: AppColors.primary,
    onPrimary: AppColors.white,
    secondary: AppColors.secondary,
    onSecondary: AppColors.white,
    tertiary: AppColors.accent,
    onTertiary: AppColors.navyBlue,
    surface: AppColors.background,
    onSurface: AppColors.primaryText,
    surfaceContainerLowest: AppColors.white,
    surfaceContainerLow: AppColors.white,
    surfaceContainer: AppColors.white,
    surfaceContainerHigh: AppColors.white,
    surfaceContainerHighest: AppColors.white,
    error: AppColors.navyBlue,
    onError: AppColors.white,
    outline: AppColors.inputBorder,
    outlineVariant: AppColors.inputFocusBorder,
  );

  static const ColorScheme _darkColorScheme = ColorScheme.dark(
    primary: AppColors.secondary,
    onPrimary: AppColors.white,
    secondary: AppColors.accent,
    onSecondary: AppColors.darkCanvas,
    tertiary: AppColors.accent,
    onTertiary: AppColors.darkCanvas,
    surface: AppColors.darkSurface,
    onSurface: AppColors.white,
    surfaceContainerLowest: AppColors.darkCanvas,
    surfaceContainerLow: AppColors.darkSurface,
    surfaceContainer: AppColors.darkSurface,
    surfaceContainerHigh: AppColors.darkInputFill,
    surfaceContainerHighest: AppColors.darkInputFill,
    error: AppColors.cyan,
    onError: AppColors.darkCanvas,
    outline: AppColors.darkBorder,
    outlineVariant: AppColors.inputFocusBorder,
  );

  static ThemeData get lightTheme => _buildTheme(isDark: false);

  static ThemeData get darkTheme => _buildTheme(isDark: true);

  static ThemeData _buildTheme({required bool isDark}) {
    final colorScheme = isDark ? _darkColorScheme : _lightColorScheme;
    final textTheme = AppTextStyles.buildTextTheme(isDark: isDark);
    final scaffoldBg = isDark ? AppColors.darkCanvas : AppColors.background;
    final surfaceBg = isDark ? AppColors.darkSurface : AppColors.background;
    final inputFill = isDark ? AppColors.darkInputFill : AppColors.background;
    final primaryTextColor = isDark ? AppColors.white : AppColors.primaryText;
    final secondaryTextColor = isDark
        ? AppColors.darkMutedText
        : AppColors.secondaryText;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.inputBorder;
    final focusBorderColor = AppColors.inputFocusBorder;
    final errorBorderColor = isDark ? AppColors.cyan : AppColors.navyBlue;
    final cardBorderColor = isDark ? AppColors.darkBorder : AppColors.secondary;

    final borderRadius = BorderRadius.circular(12);

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBg,
      fontFamily: GoogleFonts.poppins().fontFamily,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.primary,
        foregroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: AppTextStyles.sectionHeading.copyWith(
          color: AppColors.white,
        ),
        iconTheme: const IconThemeData(color: AppColors.iconHighlight),
        actionsIconTheme: const IconThemeData(color: AppColors.iconHighlight),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 70,
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: isDark
            ? AppColors.cyan.withValues(alpha: 0.18)
            : AppColors.electricBlue.withValues(alpha: 0.14),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          if (isDark) {
            return IconThemeData(
              color: isSelected ? AppColors.cyan : AppColors.darkMutedText,
              size: 24,
            );
          }
          return IconThemeData(
            color: isSelected ? AppColors.electricBlue : AppColors.navyBlue,
            size: 24,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return AppTextStyles.smallText.copyWith(
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isDark
                ? (isSelected ? AppColors.cyan : AppColors.darkMutedText)
                : (isSelected ? AppColors.electricBlue : AppColors.navyBlue),
          );
        }),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.buttonBackground,
          foregroundColor: AppColors.buttonText,
          disabledBackgroundColor: isDark
              ? AppColors.electricBlue
              : AppColors.navyBlue,
          disabledForegroundColor: AppColors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: borderRadius),
          textStyle: AppTextStyles.buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: surfaceBg,
          foregroundColor: primaryTextColor,
          side: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.electricBlue,
            width: 1.2,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: borderRadius),
          textStyle: AppTextStyles.buttonText.copyWith(color: primaryTextColor),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: secondaryTextColor,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          textStyle: AppTextStyles.buttonText.copyWith(
            color: secondaryTextColor,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        labelStyle: AppTextStyles.bodyText.copyWith(color: secondaryTextColor),
        floatingLabelStyle: AppTextStyles.smallText.copyWith(
          color: isDark ? AppColors.accent : AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
        hintStyle: AppTextStyles.bodyText.copyWith(color: secondaryTextColor),
        helperStyle: AppTextStyles.smallText.copyWith(
          color: secondaryTextColor,
        ),
        errorStyle: AppTextStyles.smallText.copyWith(color: errorBorderColor),
        prefixIconColor: AppColors.iconHighlight,
        suffixIconColor: AppColors.iconHighlight,
        border: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: borderColor, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: borderColor, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: focusBorderColor, width: 2.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: errorBorderColor, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: errorBorderColor, width: 2.0),
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceBg,
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: cardBorderColor, width: 1.0),
        ),
      ),
      iconTheme: const IconThemeData(color: AppColors.iconHighlight, size: 24),
      primaryIconTheme: const IconThemeData(
        color: AppColors.iconHighlight,
        size: 24,
      ),
      dividerTheme: DividerThemeData(
        color: isDark ? AppColors.darkBorder : AppColors.navyBlue,
        thickness: 0.8,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.accent,
        selectionColor: AppColors.secondary,
        selectionHandleColor: primaryTextColor,
      ),
    );
  }
}
