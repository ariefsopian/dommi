import 'package:material_ui/material_ui.dart';

/// Warna Dommi: biru muda (keputusan desain 9 Des 2026).
class DommiColors {
  static const primary = Color(0xFF0369A1); // tombol dan teks penting
  static const primaryDark = Color(0xFF075985);
  static const deepText = Color(0xFF0C4A6E);
  static const accent = Color(0xFF7DD3FC);
  static const soft = Color(0xFFE0F2FE); // latar biru muda
  static const softer = Color(0xFFBAE6FD);
  static const expense = Color(0xFFB3401A);
  static const expenseSoft = Color(0xFFFDEBE4);
  static const ground = Color(0xFFF5F6F3);
  static const ink = Color(0xFF1B1F1C);
  static const muted = Color(0xFF5B635E);
  static const line = Color(0xFFE3E6E1);
}

class DommiTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: DommiColors.primary,
      brightness: Brightness.light,
    ).copyWith(
      primary: DommiColors.primary,
      onPrimary: Colors.white,
      primaryContainer: DommiColors.soft,
      onPrimaryContainer: DommiColors.deepText,
      secondary: DommiColors.accent,
      error: DommiColors.expense,
      surface: Colors.white,
    );

    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFFD5DAD3)),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: DommiColors.ground,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: DommiColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: DommiColors.primary, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: DommiColors.soft,
      ),
    );
  }
}
