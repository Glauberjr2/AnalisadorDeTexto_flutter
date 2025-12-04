import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/database_service.dart';

class CadastroViewModel extends ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();

  // Controladores
  final nameController = TextEditingController();
  final cpfController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final birthDateController = TextEditingController();

  // Estado de Validação da Senha (Visual)
  bool hasUpper = false;
  bool hasLower = false;
  bool hasDigit = false;
  bool hasSpecial = false;
  bool isPasswordVisible = false;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Atualiza validação da senha em tempo real
  void onPasswordChanged(String value) {
    hasUpper = value.contains(RegExp(r'[A-Z]'));
    hasLower = value.contains(RegExp(r'[a-z]'));
    hasDigit = value.contains(RegExp(r'[0-9]'));
    hasSpecial = value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
    notifyListeners();
  }

  void togglePasswordVisibility() {
    isPasswordVisible = !isPasswordVisible;
    notifyListeners();
  }

  // Verifica se o formulário está apto para ativar o botão
  bool get isFormValid {
    // Regras de senha completas
    bool passComplex = hasUpper && hasLower && hasDigit && hasSpecial;
    bool passMatch = passwordController.text == confirmPasswordController.text;
    bool fieldsFilled = nameController.text.isNotEmpty && 
                        cpfController.text.isNotEmpty && 
                        emailController.text.isNotEmpty &&
                        birthDateController.text.isNotEmpty;
    
    return passComplex && passMatch && fieldsFilled;
  }

Future<bool> register() async {
    if (!isFormValid) return false;

    _isLoading = true;
    notifyListeners();

    User newUser = User(
      name: nameController.text,
      cpf: cpfController.text,
      email: emailController.text,
      password: passwordController.text,
      birthDate: birthDateController.text,
    );

    // CORREÇÃO AQUI:
    // Recebe o bool direto do serviço (não use int)
    bool success = await _dbService.registerUser(newUser); 
    
    _isLoading = false;
    notifyListeners();

    return success; // Retorna o resultado direto (true ou false)
  }

  void atualizarEstado() {
    notifyListeners();
  }
  
}