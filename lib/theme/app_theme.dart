import 'package:flutter/material.dart';

/// Clase encargada de centralizar la identidad visual y el tema global (ThemeData)
/// de la aplicación LilaPet, manteniendo consistencia en colores y estilos.
class AppTheme {
  // Paleta de colores principal basada en tonos púrpura y lila
  static const Color primaryPurple = Color(0xFF6A1B9A);
  static const Color secondaryPurple = Color(0xFF9C27B0);
  static const Color lightLavender = Color(0xFFF3E5F5);
  static const Color emergencyRed = Color(0xFFD32F2F); // Color de alerta para emergencias offline
  static const Color backgroundWhite = Color(0xFFFAFAFA);

  /// Configuración del tema claro (Light Theme) utilizando Material 3
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,

      // Esquema de colores generado a partir del púrpura principal
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryPurple,
        primary: primaryPurple,
        secondary: secondaryPurple,
        surface: backgroundWhite,
      ),

      // Color de fondo por defecto para todas las pantallas (Scaffold)
      scaffoldBackgroundColor: backgroundWhite,

      // Estilo global de la barra superior (AppBar)
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryPurple,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 2,
      ),

      // Estilo global para las tarjetas (Card) con bordes redondeados y sombra ligera
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        color: Colors.white,
      ),

      // Diseño unificado para los campos de texto (TextField / TextFormField)
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.black26),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryPurple, width: 2),
        ),
      ),

      // Estilo por defecto para los botones principales (ElevatedButton)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryPurple,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}