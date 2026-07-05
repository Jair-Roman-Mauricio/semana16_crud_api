import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Sistema de diseño "De-Jobbing" — estética fintech glassmorphism verde.
/// Basado en el Diseño 3 de la referencia (tema claro + oscuro).
class AppColors {
  // Acento verde esmeralda / menta
  static const Color mint = Color(0xFF4ADE80);
  static const Color emerald = Color(0xFF10B981);
  static const Color emeraldDeep = Color(0xFF059669);
  static const Color glow = Color(0xFF34D399);

  // Gradiente de acento reutilizable
  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [mint, emerald, emeraldDeep],
  );

  // Fondo — oscuro
  static const List<Color> darkBackground = [
    Color(0xFF0A0F0D),
    Color(0xFF0E1A14),
    Color(0xFF0A130F),
  ];

  // Fondo — claro
  static const List<Color> lightBackground = [
    Color(0xFFEAF3EE),
    Color(0xFFDCEBE2),
    Color(0xFFE6F1EA),
  ];

  static const Color darkText = Color(0xFF0B1F17);
}

class AppTheme {
  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.darkBackground.first,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.mint,
        secondary: AppColors.emerald,
        surface: Color(0xFF0E1A14),
      ),
      textTheme: GoogleFonts.poppinsTextTheme(base.textTheme).apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
    );
  }

  static ThemeData get light {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.lightBackground.first,
      colorScheme: const ColorScheme.light(
        primary: AppColors.emeraldDeep,
        secondary: AppColors.emerald,
        surface: Color(0xFFEAF3EE),
      ),
      textTheme: GoogleFonts.poppinsTextTheme(base.textTheme).apply(
        bodyColor: AppColors.darkText,
        displayColor: AppColors.darkText,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
    );
  }
}
