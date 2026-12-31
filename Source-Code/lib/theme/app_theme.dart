import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const skyBlue = Color(0xFF29A8E0);
  static const lightBlue = Color(0xFFE3F2FB);
  static const white = Color(0xFFFFFFFF);
  static const textBlack = Color(0xFF111111);
  static const secondaryText = Color(0xFF6B7280);
  static const cardBorder = Color(0xFFE5E7EB);

  static ThemeData get light {
    final poppinsTextTheme = GoogleFonts.poppinsTextTheme();
    final interTextTheme = GoogleFonts.interTextTheme();
    final textTheme = interTextTheme.copyWith(
      displayLarge: poppinsTextTheme.displayLarge,
      displayMedium: poppinsTextTheme.displayMedium,
      displaySmall: poppinsTextTheme.displaySmall,
      headlineLarge: poppinsTextTheme.headlineLarge,
      headlineMedium: poppinsTextTheme.headlineMedium,
      headlineSmall: poppinsTextTheme.headlineSmall,
      titleLarge: poppinsTextTheme.titleLarge,
      titleMedium: poppinsTextTheme.titleMedium,
      titleSmall: poppinsTextTheme.titleSmall,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: skyBlue,
        onPrimary: white,
        primaryContainer: lightBlue,
        onPrimaryContainer: textBlack,
        secondary: skyBlue,
        onSecondary: white,
        secondaryContainer: lightBlue,
        onSecondaryContainer: textBlack,
        tertiary: lightBlue,
        onTertiary: textBlack,
        tertiaryContainer: lightBlue,
        onTertiaryContainer: textBlack,
        error: Color(0xFFB42318),
        onError: white,
        errorContainer: Color(0xFFFEE4E2),
        onErrorContainer: Color(0xFF7A271A),
        surface: white,
        onSurface: textBlack,
        onSurfaceVariant: secondaryText,
        outline: cardBorder,
        outlineVariant: cardBorder,
        shadow: Color(0x00000000),
        scrim: textBlack,
        inverseSurface: textBlack,
        onInverseSurface: white,
        inversePrimary: skyBlue,
        surfaceTint: white,
      ),
      scaffoldBackgroundColor: white,
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: white,
        foregroundColor: textBlack,
        surfaceTintColor: white,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: const CardThemeData(
        color: white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
          side: BorderSide(color: cardBorder),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: white,
        indicatorColor: lightBlue,
        surfaceTintColor: white,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => GoogleFonts.inter(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? skyBlue
                : secondaryText,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: skyBlue,
          foregroundColor: white,
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textBlack,
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600),
          side: const BorderSide(color: cardBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: skyBlue,
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: white,
        hintStyle: TextStyle(color: secondaryText),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          borderSide: BorderSide(color: cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          borderSide: BorderSide(color: cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          borderSide: BorderSide(color: skyBlue, width: 1.5),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: skyBlue,
        foregroundColor: white,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
      ),
      dividerTheme: const DividerThemeData(color: cardBorder, thickness: 1),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: textBlack,
        contentTextStyle: TextStyle(color: white),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
