import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:hive_flutter/hive_flutter.dart';

// Modelo de Usuário (Mantivemos igual)
class User {
  final String name;
  final String cpf;
  final String email;
  final String password;
  final String birthDate;

  User({
    required this.name, 
    required this.cpf, 
    required this.email, 
    required this.password, 
    required this.birthDate
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'cpf': cpf,
      'email': email,
      'password': password,
      'birthDate': birthDate,
    };
  }

  factory User.fromMap(Map<dynamic, dynamic> map) {
    return User(
      name: map['name'],
      cpf: map['cpf'],
      email: map['email'],
      password: map['password'],
      birthDate: map['birthDate'],
    );
  }
}

class DatabaseService {
  // Singleton (Padrão para garantir uma única instância)
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  // Pega a caixa 'users' que abrimos no main.dart
  Box get _box => Hive.box('users');

  // Método auxiliar para Hash de Senha
  String hashPassword(String password) {
    var bytes = utf8.encode(password);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  // CADASTRAR (Salvar na caixa)
  Future<bool> registerUser(User user) async {
    // Verifica se email já existe varrendo a lista
    final usersList = _box.values.toList();
    
    // Procura se já tem alguém com esse email
    bool emailExists = usersList.any((u) => u['email'] == user.email);
    if (emailExists) return false; // Erro: Já existe

    // Cria o usuário com a senha criptografada
    var userToSave = {
      'name': user.name,
      'cpf': user.cpf,
      'email': user.email,
      'password': hashPassword(user.password),
      'birthDate': user.birthDate
    };

    // Salva no Hive
    await _box.add(userToSave);
    return true; // Sucesso
  }

  // LOGIN (Buscar na caixa)
  Future<User?> loginUser(String email, String password) async {
    final hashedPassword = hashPassword(password);
    
    // Varre a caixa procurando email E senha iguais
    try {
      final userMap = _box.values.firstWhere(
        (user) => user['email'] == email && user['password'] == hashedPassword
      );
      
      // Se achou, converte de volta para objeto User
      return User.fromMap(userMap);
    } catch (e) {
      // Se não achou ninguém (firstWhere falhou), retorna nulo
      return null;
    }
  }
}