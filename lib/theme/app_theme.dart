import 'package:flutter/material.dart';

class AppTheme {
  static const Color kanvasUtama = Color(0xFFF6F7F4);
  static const Color permukaanKartu = Color(0xFFFFFFFF);
  static const Color tintaUtama = Color(0xFF18221D);
  static const Color tintaSekunder = Color(0xFF43534B);
  static const Color garisBatas = Color(0xFF5C6F66);

  static const Color hijauPinus = Color(0xFF1B5E4A);
  static const Color latarLencanaAman = Color(0xFFE6F2EE);
  static const Color teksLencanaAman = Color(0xFF114233);

  static const Color aksenDarurat = Color(0xFFB84A14);
  static const Color latarLencanaDarurat = Color(0xFFFCEEE7);
  static const Color teksLencanaDarurat = Color(0xFF7D2D07);

  static ThemeData bangunTemaTerang() {
    const skemaWarna = ColorScheme(
      brightness: Brightness.light,
      primary: hijauPinus,
      onPrimary: Colors.white,
      primaryContainer: latarLencanaAman,
      onPrimaryContainer: teksLencanaAman,
      secondary: tintaSekunder,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFE8ECE9),
      onSecondaryContainer: tintaUtama,
      error: aksenDarurat,
      onError: Colors.white,
      errorContainer: latarLencanaDarurat,
      onErrorContainer: teksLencanaDarurat,
      surface: permukaanKartu,
      onSurface: tintaUtama,
      onSurfaceVariant: tintaSekunder,
      outline: garisBatas,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: skemaWarna,
      scaffoldBackgroundColor: kanvasUtama,
      appBarTheme: const AppBarTheme(
        backgroundColor: permukaanKartu,
        foregroundColor: tintaUtama,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: tintaUtama,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          height: 1.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: permukaanKartu,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: garisBatas, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: hijauPinus,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: tintaUtama,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          side: const BorderSide(color: garisBatas, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: hijauPinus,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: permukaanKartu,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        labelStyle: const TextStyle(color: tintaSekunder, fontSize: 14),
        hintStyle: const TextStyle(color: tintaSekunder, fontSize: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: garisBatas, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: hijauPinus, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: aksenDarurat, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: aksenDarurat, width: 2),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: permukaanKartu,
        indicatorColor: latarLencanaAman,
        height: 68,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: tintaUtama,
          ),
        ),
      ),
    );
  }
}
