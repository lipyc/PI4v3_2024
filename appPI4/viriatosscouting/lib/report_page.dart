import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'create_athlete_page.dart'; // Certifique-se de importar a página de criação de atleta
import 'package:flutter_dotenv/flutter_dotenv.dart';

// Modelo que representa um Atleta
class Atleta {
  final int id;
  final String nome;

  Atleta({required this.id, required this.nome});

  factory Atleta.fromJson(Map<String, dynamic> json) {
    return Atleta(
      id: json['id'],
      nome: json['nome'],
    );
  }
}

// Função para buscar os atletas da API usando o token de autenticação
Future<List<Atleta>> fetchAtletas(String token) async {
  late final String apiUrl;
  apiUrl = dotenv.env['REACT_APP_SERVER_URL'] ?? 'http://localhost:8080';
  final url = Uri.parse('$apiUrl/atletas');
  final headers = {
    "Authorization": "Bearer $token",
    "Content-Type": "application/json",
  };

  final response = await http.get(url, headers: headers);

  if (response.statusCode == 200) {
    final jsonResponse = jsonDecode(response.body);
    if (jsonResponse is Map<String, dynamic> &&
        jsonResponse.containsKey('data')) {
      final data = jsonResponse['data'];
      if (data is List) {
        return data.map((json) => Atleta.fromJson(json)).toList();
      }
    }
    throw Exception('Formato inesperado da resposta: $jsonResponse');
  } else {
    throw Exception('Erro ao buscar atletas: ${response.statusCode}');
  }
}

class CreateReportPage extends StatefulWidget {
  const CreateReportPage({Key? key}) : super(key: key);

  @override
  State<CreateReportPage> createState() => _CreateReportPageState();
}

class _CreateReportPageState extends State<CreateReportPage> {
  int _tecnica = 1;
  int _velocidade = 1;
  int _atitudeCompetitiva = 1;
  int _inteligencia = 1;
  String? _altura;
  String? _morfologia;
  int? _selectedAtletaId;
  List<Atleta> _atletas = [];
  bool _isLoadingAtletas = true;
  bool _isLoading = false;

  late final String apiUrl;
  @override
  void initState() {
    super.initState();
    apiUrl = dotenv.env['REACT_APP_SERVER_URL'] ?? 'http://localhost:8080';
    _loadAtletas();
  }

  Future<void> _loadAtletas() async {
    final token = await _getToken();
    if (token == null) {
      setState(() {
        _isLoadingAtletas = false;
      });
      _showDialog("Erro",
          "Token de autenticação não encontrado. Faça login novamente.");
      return;
    }

    try {
      final atletas = await fetchAtletas(token);
      setState(() {
        _atletas = atletas;
        _isLoadingAtletas = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingAtletas = false;
      });
      _showDialog("Erro", "Não foi possível carregar os atletas: $e");
    }
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('authToken');
  }

  Future<void> _criarRelatorio() async {
    if (_selectedAtletaId == null || _altura == null || _morfologia == null) {
      _showDialog("Erro de validação", "Preencha todos os campos obrigatórios");
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final token = await _getToken();
    if (token == null) {
      _showDialog("Erro",
          "Token de autenticação não encontrado. Faça login novamente.");
      setState(() {
        _isLoading = false;
      });
      return;
    }

    final headers = {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    };

    final url = Uri.parse('$apiUrl/relatorios');
    final body = {
      "tecnica": _tecnica,
      "velocidade": _velocidade,
      "atitudeCompetitiva": _atitudeCompetitiva,
      "inteligencia": _inteligencia,
      "altura": int.parse(_altura!),
      "morfologia": int.parse(_morfologia!),
      "idAtleta": _selectedAtletaId,
    };

    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode(body),
    );

    setState(() {
      _isLoading = false;
    });

    if (response.statusCode == 201) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Relatório criado com sucesso"),
          backgroundColor: Colors.black,
        ),
      );

      _clearForm();
    } else {
      _showDialog("Erro ao criar relatório",
          "Erro: ${response.statusCode} - ${response.body}");
    }
  }

  void _clearForm() {
    setState(() {
      _tecnica = 1;
      _velocidade = 1;
      _atitudeCompetitiva = 1;
      _inteligencia = 1;
      _altura = null;
      _morfologia = null;
      _selectedAtletaId = null;
    });
  }

  void _showDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  Widget _buildSlider(String label, int value, ValueChanged<int> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        Slider(
          value: value.toDouble(),
          min: 1,
          max: 4,
          divisions: 3,
          label: value.toString(),
          onChanged: (newValue) {
            onChanged(newValue.toInt());
          },
          activeColor: const Color.fromARGB(255, 228, 160, 0),
          inactiveColor:
              const Color.fromARGB(255, 228, 160, 0).withOpacity(0.3),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Criar Relatório")),
      // Botão para acessar a criação de atletas
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateAthletePage()),
          );
          // Se um atleta foi criado, recarregue a lista de atletas
          if (result == true) {
            _loadAtletas();
          }
        },
        child: const Icon(Icons.add),
      ),
      body: _isLoading || _isLoadingAtletas
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Autocomplete para selecionar o atleta
                    Autocomplete<Atleta>(
                      optionsBuilder: (TextEditingValue textEditingValue) {
                        if (textEditingValue.text == '') {
                          return const Iterable<Atleta>.empty();
                        }
                        return _atletas.where((Atleta atleta) => atleta.nome
                            .toLowerCase()
                            .contains(textEditingValue.text.toLowerCase()));
                      },
                      displayStringForOption: (Atleta atleta) => atleta.nome,
                      fieldViewBuilder: (
                        BuildContext context,
                        TextEditingController fieldTextEditingController,
                        FocusNode fieldFocusNode,
                        VoidCallback onFieldSubmitted,
                      ) {
                        return TextField(
                          controller: fieldTextEditingController,
                          focusNode: fieldFocusNode,
                          decoration: const InputDecoration(
                            labelText: "Nome do Atleta",
                            border: OutlineInputBorder(),
                          ),
                        );
                      },
                      onSelected: (Atleta selection) {
                        setState(() {
                          _selectedAtletaId = selection.id;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildSlider("Técnica", _tecnica, (value) {
                      setState(() {
                        _tecnica = value;
                      });
                    }),
                    _buildSlider("Velocidade", _velocidade, (value) {
                      setState(() {
                        _velocidade = value;
                      });
                    }),
                    _buildSlider("Atitude Competitiva", _atitudeCompetitiva,
                        (value) {
                      setState(() {
                        _atitudeCompetitiva = value;
                      });
                    }),
                    _buildSlider("Inteligência", _inteligencia, (value) {
                      setState(() {
                        _inteligencia = value;
                      });
                    }),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _altura,
                      items: const [
                        DropdownMenuItem(value: "3", child: Text("Alto")),
                        DropdownMenuItem(value: "2", child: Text("Médio")),
                        DropdownMenuItem(value: "1", child: Text("Baixo")),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _altura = value;
                        });
                      },
                      decoration: const InputDecoration(
                        labelText: "Altura",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _morfologia,
                      items: const [
                        DropdownMenuItem(value: "1", child: Text("Ectomorfo")),
                        DropdownMenuItem(value: "2", child: Text("Mesomorfo")),
                        DropdownMenuItem(value: "3", child: Text("Endomorfo")),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _morfologia = value;
                        });
                      },
                      decoration: const InputDecoration(
                        labelText: "Morfologia",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _criarRelatorio,
                      child: const Text("Criar Relatório"),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Relatórios',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const CreateReportPage(),
    );
  }
}
