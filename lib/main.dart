import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'views/tela_login.dart';

void main() async {
  // Inicialização do Hive
  await Hive.initFlutter();
  await Hive.openBox('users'); // Abre a caixa de usuários
  
  runApp(const TextAnalyzerApp());
}

// Esta é a classe que estava faltando:
class TextAnalyzerApp extends StatelessWidget {
  const TextAnalyzerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Analisador de Texto',
      debugShowCheckedModeBanner: false, // Remove a faixa "Debug"
      theme: ThemeData(
        useMaterial3: true,
        primarySwatch: Colors.blue,
      ),
      home: const TelaLogin(), // Começa pela tela de Login
    );
  }
}