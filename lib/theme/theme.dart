import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class PSColors {
  static const Color ember        = Color(0xFFB8622A);
  static const Color emberLight   = Color(0xFFD4844E);
  static const Color emberDeep    = Color(0xFF7A3D17);
  static const Color emberGlow    = Color(0x1AB8622A);

  static const Color bgBase       = Color(0xFF130D08);
  static const Color bgSurface    = Color(0xFF1A1209);
  static const Color bgCard       = Color(0xFF221710);
  static const Color bgInput      = Color(0xFF1E1410);
  static const Color bgElevated   = Color(0xFF2C1F1A);

  static const Color textPrimary      = Color(0xFFF5EBD8);
  static const Color textSecondary    = Color(0xFFA8896B);
  static const Color textMuted        = Color(0xFF6B5040);
  static const Color textPlaceholder  = Color(0xFF4A3326);

  static const Color borderSubtle  = Color(0xFF2E1F14);
  static const Color borderDefault = Color(0xFF3D2918);
  static const Color borderFocus   = Color(0xFF7A3D17);

  static const Color success      = Color(0xFF4A8C5C);
  static const Color successLight = Color(0xFF2E4A35);
  static const Color error        = Color(0xFFB84040);
  static const Color errorLight   = Color(0xFF3A1818);

  // Added 2026-08-07: palette aliases referenced across screens but previously undefined
  static const Color copper      = Color(0xFFB87333);
  static const Color walnut      = Color(0xFF5C3A21);
  static const Color cream       = Color(0xFFF5EBD8);
  static const Color background  = Color(0xFF130D08);
}

class PSTheme {
  static ThemeData get dark {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    final base = ThemeData.dark();

    return base.copyWith(
      useMaterial3: true,
      scaffoldBackgroundColor: PSColors.bgBase,
      colorScheme: const ColorScheme.dark(
        primary:   PSColors.ember,
        onPrimary: Color(0xFF2A1206),
        surface:   PSColors.bgCard,
        onSurface: PSColors.textPrimary,
        error:     PSColors.error,
      ),
      textTheme: _buildTextTheme(base.textTheme),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: PSColors.bgInput,
        hintStyle: GoogleFonts.dmSans(color: PSColors.textPlaceholder, fontSize: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: PSColors.borderSubtle, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: PSColors.borderSubtle, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: PSColors.borderFocus, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: PSColors.error, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: PSColors.error, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        errorStyle: GoogleFonts.dmSans(color: PSColors.error, fontSize: 12),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: PSColors.ember,
          foregroundColor: const Color(0xFF2A1206),
          disabledBackgroundColor: PSColors.bgCard,
          disabledForegroundColor: PSColors.textMuted,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w500),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: PSColors.textSecondary,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          side: const BorderSide(color: PSColors.borderDefault, width: 1),
          textStyle: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w400),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return PSColors.ember;
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(const Color(0xFF2A1206)),
        side: const BorderSide(color: PSColors.borderDefault, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: PSColors.bgElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: PSColors.bgCard,
        contentTextStyle: GoogleFonts.dmSans(color: PSColors.textPrimary, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        behavior: SnackBarBehavior.floating,
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: PSColors.ember,
        inactiveTrackColor: PSColors.borderDefault,
        thumbColor: PSColors.ember,
        overlayColor: PSColors.emberGlow,
        valueIndicatorColor: PSColors.emberDeep,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS:     CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  static TextTheme _buildTextTheme(TextTheme base) {
    return base.copyWith(
      displayLarge: GoogleFonts.playfairDisplay(
        color: PSColors.textPrimary, fontSize: 36, fontWeight: FontWeight.w400, letterSpacing: 0.02),
      displayMedium: GoogleFonts.playfairDisplay(
        color: PSColors.textPrimary, fontSize: 28, fontWeight: FontWeight.w400),
      headlineLarge: GoogleFonts.playfairDisplay(
        color: PSColors.textPrimary, fontSize: 26, fontWeight: FontWeight.w400),
      headlineMedium: GoogleFonts.playfairDisplay(
        color: PSColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w400),
      titleLarge: GoogleFonts.dmSans(
        color: PSColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w500),
      titleMedium: GoogleFonts.dmSans(
        color: PSColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w500),
      bodyLarge: GoogleFonts.dmSans(
        color: PSColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w400, height: 1.6),
      bodyMedium: GoogleFonts.dmSans(
        color: PSColors.textSecondary, fontSize: 14, fontWeight: FontWeight.w400, height: 1.6),
      bodySmall: GoogleFonts.dmSans(
        color: PSColors.textMuted, fontSize: 12, fontWeight: FontWeight.w400),
      labelSmall: GoogleFonts.dmSans(
        color: PSColors.textMuted, fontSize: 10, fontWeight: FontWeight.w500, letterSpacing: 0.10),
    );
  }
}

final psTheme = PSTheme.dark;
