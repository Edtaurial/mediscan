import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color background = Color(0xFF0A0F1C);
  static const Color card = Color(0xFF111928);
  static const Color secondary = Color(0xFF1E293B);
  static const Color primary = Color(0xFF00D8FF);
  static const Color primaryForeground = Color(0xFF0A0F1C);
  static const Color muted = Color(0xFF94A3B8);
  static const Color accent = Color(0xFF162E40);
  static const Color urgent = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color success = Color(0xFF10B981);
  static const Color purple = Color(0xFF8B5CF6);
  static const Color border = Color(0xFF1E293B);

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        background: background,
        surface: card,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Color(0xCC0A0F1C),
        indicatorColor: Color(0xFF162E40),
        labelTextStyle: WidgetStateProperty.all(
          TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
        ),
      ),
      textTheme: GoogleFonts.interTextTheme(
        ThemeData.dark().textTheme,
      ),
    );
  }
}