import 'package:flutter/material.dart';

class AppTheme {
  static const Color yesil = Color(0xFF1a5c38);
  static const Color yesilKoyu = Color(0xFF0d3a22);
  static const Color yesilAcik = Color(0xFF2e9e55);
  static const Color altin = Color(0xFFc8a84b);
  static const Color altinAcik = Color(0xFFe8c96a);
  static const Color krem = Color(0xFFf5f0e8);
  static const Color kremKoyu = Color(0xFFfaf7f0);

  static ThemeData acikTema = ThemeData(
    useMaterial3: true,
    colorScheme: const ColorScheme.light(
      primary: yesil,
      secondary: altin,
      surface: Colors.white,
      background: krem,
    ),
    scaffoldBackgroundColor: krem,
    appBarTheme: const AppBarTheme(
      backgroundColor: yesil,
      foregroundColor: altinAcik,
      elevation: 0,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: yesil,
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );

  static ThemeData karanlikTema = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: yesilAcik,
      secondary: altin,
      surface: Color(0xFF1a1a2e),
      background: Color(0xFF0f0f1a),
    ),
    scaffoldBackgroundColor: const Color(0xFF0f0f1a),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF0d2b1a),
      foregroundColor: altinAcik,
      elevation: 0,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Color(0xFF1a1a2e),
      selectedItemColor: yesilAcik,
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFF1a1a2e),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}
