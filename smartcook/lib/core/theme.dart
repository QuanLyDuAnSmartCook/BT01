import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const primary = Color(0xFFE4572E);
  static const primaryDark = Color(0xFFB8401D);
  static const primarySoft = Color(0xFFFFEBE2);
  static const green = Color(0xFF2E8B57);
  static const greenSoft = Color(0xFFE2F4E9);
  static const amber = Color(0xFFF2A93B);
  static const amberSoft = Color(0xFFFFF3DA);
  static const bg = Color(0xFFFFF9F3);
  static const ink = Color(0xFF2B1F18);
  static const muted = Color(0xFF8B7B6D);
  static const line = Color(0xFFF1E5D9);
  static const dark = Color(0xFF241812);
}

const softShadow = [
  BoxShadow(color: Color(0x14603A1E), blurRadius: 24, offset: Offset(0, 8)),
];

/// Tiêu đề (serif sang trọng, hỗ trợ tiếng Việt)
TextStyle hd(double size, {Color color = AppColors.ink}) => GoogleFonts.playfairDisplay(
    fontSize: size, fontWeight: FontWeight.w700, color: color, height: 1.2);

/// Nội dung
TextStyle tx(double size,
        {FontWeight w = FontWeight.w400, Color color = AppColors.ink, double height = 1.4}) =>
    GoogleFonts.beVietnamPro(fontSize: size, fontWeight: w, color: color, height: height);

class AppTheme {
  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.green,
        brightness: Brightness.light,
      ),
    );
    final text = GoogleFonts.beVietnamProTextTheme(base.textTheme)
        .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink);
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c, width: w));
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.bg,
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        foregroundColor: AppColors.ink,
        titleTextStyle: hd(22),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: tx(14, color: AppColors.muted),
        border: border(AppColors.line),
        enabledBorder: border(AppColors.line),
        focusedBorder: border(AppColors.primary, 1.6),
        errorBorder: border(Colors.redAccent),
        focusedErrorBorder: border(Colors.redAccent, 1.6),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(64, 52),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: tx(15, w: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.ink,
          minimumSize: const Size(64, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          side: const BorderSide(color: AppColors.line, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: tx(15, w: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: tx(14, w: FontWeight.w600),
        ),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.line, space: 1, thickness: 1),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.dark,
        contentTextStyle: tx(14, color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      ),
    );
  }
}
