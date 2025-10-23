// lib/app_theme.dart
import 'package:flutter/material.dart';

class AppTheme {
  // Tema Light Mode
  static final ThemeData lightTheme = ThemeData(
    colorScheme: const ColorScheme(
      primary: Colors.black, // Define a cor primária como preta
      secondary: Colors.grey, // Podes ajustar conforme necessário
      surface: Colors.white,
      error: Colors.red,
      onPrimary: Colors.white,
      onSecondary: Colors.black,
      onSurface: Colors.black,
      onError: Colors.white,
      brightness: Brightness.light,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.black, // Alterado para fundo preto no Light Mode
      titleTextStyle: TextStyle(
        color: Colors.white, // Texto branco na AppBar
        fontSize: 20,
      ),
      iconTheme: IconThemeData(color: Colors.white),
    ),
    useMaterial3: true,
    scaffoldBackgroundColor: Colors.white, // Fundo claro no Light Mode
    textTheme: const TextTheme(
      bodyMedium: TextStyle(color: Colors.black),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      labelStyle: TextStyle(color: Colors.black), // Texto preto no label
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.black),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.black),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        textStyle: const TextStyle(fontSize: 20),
      ),
    ),
  );

  // Tema Dark Mode
  static final ThemeData darkTheme = ThemeData(
    colorScheme: ColorScheme(
      primary: Colors.black, // Define a cor primária como preta
      secondary: Colors.grey, // Podes ajustar conforme necessário
      surface: Colors.grey[900]!, // Fundo escuro no Dark Mode
      error: Colors.red,
      onPrimary: Colors.white,
      onSecondary: Colors.black,
      onSurface: Colors.white,
      onError: Colors.white,
      brightness: Brightness.dark,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.black, // Fundo preto da AppBar no Dark Mode
      titleTextStyle: TextStyle(
        color: Colors.white, // Texto branco na AppBar
        fontSize: 20,
      ),
      iconTheme: IconThemeData(color: Colors.white),
    ),
    useMaterial3: true,
    scaffoldBackgroundColor: Colors.grey[900], // Fundo escuro no Dark Mode
    textTheme: const TextTheme(
      bodyMedium: TextStyle(color: Colors.white),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      labelStyle: TextStyle(color: Colors.white), // Texto branco no label
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.white),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.white),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        textStyle: const TextStyle(fontSize: 20),
      ),
    ),
  );
}
