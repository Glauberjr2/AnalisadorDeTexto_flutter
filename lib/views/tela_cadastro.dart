import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:intl/intl.dart';
import '../viewmodels/cadastro_viewmodel.dart';

class TelaCadastro extends StatelessWidget {
  final _formKey = GlobalKey<FormState>();
  final _cpfMask = MaskTextInputFormatter(mask: '###.###.###-##', filter: { "#": RegExp(r'[0-9]') });

  TelaCadastro({super.key});

  @override
  Widget build(BuildContext context) {
    // Usamos ChangeNotifierProvider aqui para criar a instância do ViewModel
    return ChangeNotifierProvider(
      create: (_) => CadastroViewModel(),
      child: Consumer<CadastroViewModel>(
        builder: (context, vm, child) {
          return Scaffold(
            appBar: AppBar(title: const Text('Cadastro de Usuário')),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                onChanged: () => vm.atualizarEstado(), // Atualiza estado do botão
                child: Column(
                  children: [
                    TextFormField(
                      controller: vm.nameController,
                      decoration: const InputDecoration(labelText: 'Nome Completo', border: OutlineInputBorder()),
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Obrigatório';
                        if (value.trim().split(' ').length < 2) return 'Digite nome e sobrenome';
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: vm.cpfController,
                      inputFormatters: [_cpfMask],
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'CPF', border: OutlineInputBorder()),
                      validator: (value) => (value == null || value.length < 14) ? 'CPF inválido' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: vm.birthDateController,
                      readOnly: true,
                      decoration: const InputDecoration(labelText: 'Data de Nascimento', border: OutlineInputBorder(), suffixIcon: Icon(Icons.calendar_today)),
                      validator: (value) => (value == null || value.isEmpty) ? 'Obrigatório' : null,
                      onTap: () async {
                        DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime(2000),
                          firstDate: DateTime(1900),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          vm.birthDateController.text = DateFormat('dd/MM/yyyy').format(picked);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: vm.emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'E-mail', border: OutlineInputBorder()),
                      validator: (value) => (value != null && !value.contains('@')) ? 'E-mail inválido' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: vm.passwordController,
                      obscureText: !vm.isPasswordVisible,
                      onChanged: vm.onPasswordChanged,
                      decoration: InputDecoration(
                        labelText: 'Senha',
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(vm.isPasswordVisible ? Icons.visibility : Icons.visibility_off),
                          onPressed: vm.togglePasswordVisibility,
                        ),
                      ),
                    ),
                    // Validador Visual de Senha
                    _buildPasswordRequirement('Maiúscula', vm.hasUpper),
                    _buildPasswordRequirement('Minúscula', vm.hasLower),
                    _buildPasswordRequirement('Número', vm.hasDigit),
                    _buildPasswordRequirement('Especial (!@#...)', vm.hasSpecial),
                    
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: vm.confirmPasswordController,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Confirmar Senha', border: OutlineInputBorder()),
                      validator: (value) => value != vm.passwordController.text ? 'As senhas não coincidem' : null,
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: vm.isFormValid 
                          ? () async {
                              if (_formKey.currentState!.validate()) {
                                bool success = await vm.register();
                                if (success && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cadastro realizado!')));
                                  Navigator.pop(context); // Volta para Login
                                } else if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Erro: E-mail já cadastrado.')));
                                }
                              }
                            } 
                          : null, // Desabilita se inválido
                        child: vm.isLoading ? const CircularProgressIndicator() : const Text('Cadastrar'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPasswordRequirement(String text, bool met) {
    return Row(
      children: [
        Icon(met ? Icons.check_circle : Icons.cancel, color: met ? Colors.green : Colors.red, size: 16),
        const SizedBox(width: 5),
        Text(text, style: TextStyle(color: met ? Colors.green : Colors.red)),
      ],
    );
  }
}