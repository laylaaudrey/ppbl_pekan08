import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get lightTheme => _buat(Brightness.light);
  static ThemeData get darkTheme => _buat(Brightness.dark);

  static ThemeData _buat(Brightness brightness) {
    final gelap = brightness == Brightness.dark;
    final warna = ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0),
        brightness: brightness);
    return ThemeData(useMaterial3: true, colorScheme: warna,
      scaffoldBackgroundColor: gelap ? const Color(0xFF101923) : const Color(0xFFF1F5F9),
      appBarTheme: AppBarTheme(backgroundColor: gelap ? const Color(0xFF173554) : const Color(0xFF123B63),
        foregroundColor: Colors.white, centerTitle: false),
      inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: warna.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
      elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(
        backgroundColor: warna.primary, foregroundColor: warna.onPrimary,
        minimumSize: const Size(0, 48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)))),
    );
  }
}