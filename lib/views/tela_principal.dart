import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/database_service.dart';
import '../viewmodels/home_viewmodel.dart';

// TELA 4: Tela de Resultados (Separada conforme requisito)
class TelaResultados extends StatelessWidget {
  final Map<String, dynamic> results;

  const TelaResultados({super.key, required this.results});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Resultados Detalhados")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildInfoRow('Total de Palavras:', '${results['numWords']}'),
            _buildInfoRow('Total de Frases:', '${results['numSentences']}'),
            _buildInfoRow('Tempo Estimado:', '${results['readingTime']} min'),
            const Divider(),
            _buildInfoRow('Letras:', '${results['letterCount']}'),
            _buildInfoRow('Números:', '${results['numberCount']}'),
            _buildInfoRow('Espaços:', '${results['whitespaceCount']}'),
            _buildInfoRow('Símbolos:', '${results['symbolCount']}'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }
}

// TELA 3: Tela Principal
class TelaPrincipal extends StatefulWidget {
  final User user;
  const TelaPrincipal({super.key, required this.user});

  @override
  State<TelaPrincipal> createState() => _TelaPrincipalState();
}

class _TelaPrincipalState extends State<TelaPrincipal> {
  final TextEditingController _textController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HomeViewModel(),
      child: Consumer<HomeViewModel>(
        builder: (context, vm, child) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Analisador de Texto'),
              centerTitle: true,
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text("Bem-vindo, ${widget.user.name}!", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _textController,
                    maxLines: 8,
                    decoration: const InputDecoration(
                      hintText: 'Digite ou cole seu texto aqui...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          vm.analyzeText(_textController.text);
                          // Se houver resultados, navega para Tela 4
                          if (vm.analysisResults != null) {
                             Navigator.push(
                               context,
                               MaterialPageRoute(
                                 builder: (context) => TelaResultados(results: vm.analysisResults!)
                               )
                             );
                          }
                        },
                        icon: const Icon(Icons.analytics),
                        label: const Text('Analisar e Ver Resultados'),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
                      ),
                      const SizedBox(width: 10),
                      TextButton.icon(
                        onPressed: () {
                          _textController.clear();
                          vm.clear();
                        },
                        icon: const Icon(Icons.clear),
                        label: const Text('Limpar'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}