import 'package:flutter/material.dart';

/// Design minimalista: fundo claro, uma única cor de destaque e bordas finas.
const corFundo = Color(0xFFF4F6F5);
const corTinta = Color(0xFF17252E);
const corDestaque = Color(0xFF0E6B66);
const corBorda = Color(0xFFD8DFDD);
const corCodigo = Color(0xFF14222B);

ThemeData criarTema() {
  final esquema = ColorScheme.fromSeed(
    seedColor: corDestaque,
    primary: corDestaque,
    surface: Colors.white,
    onSurface: corTinta,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: esquema,
    scaffoldBackgroundColor: corFundo,
    appBarTheme: const AppBarTheme(
      backgroundColor: corFundo,
      foregroundColor: corTinta,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    dividerTheme: const DividerThemeData(color: corBorda, space: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: corBorda),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: corBorda),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: Color(0xFFD5EAE8),
    ),
    textTheme: const TextTheme(
      bodyMedium: TextStyle(height: 1.5),
      bodyLarge: TextStyle(height: 1.6, fontSize: 16),
    ),
  );
}
