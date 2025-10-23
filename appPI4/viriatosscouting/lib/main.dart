import 'package:flutter/material.dart';
import 'login_page.dart'; // Importa a página LoginPage
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:developer';

// Importa o arquivo de temas
import 'app_theme.dart'; 

void main() async {
  try {
    await dotenv.load(fileName: 'assets/.env'); 
    log('Ficheiro .env carregado com sucesso!', name: 'AppInit');
  } catch (e) {
    log('Erro ao carregar o ficheiro .env: $e', name: 'AppInit', level: 1000);
  }
  // Carregar a variável de ambiente
  final apiUrl = dotenv.env['REACT_APP_SERVER_URL'] ?? 'http://localhost:8080';
  log('URL da API: $apiUrl', name: 'AppInit');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App de Gestão de Atletas',
      // Define o tema da aplicação utilizando o lightTheme importado
      theme: AppTheme.lightTheme,
      home: const LoginPage(), // Define a página inicial como LoginPage
    );
  }
}
