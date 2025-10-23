import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart'; // Para formatação de datas

class CreateAthletePage extends StatefulWidget {
  const CreateAthletePage({super.key});

  @override
  CreateAthletePageState createState() => CreateAthletePageState();
}

class CreateAthletePageState extends State<CreateAthletePage> {
  // Controladores de texto
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _dataNascimentoController =
      TextEditingController();
  final TextEditingController _anoNascimentoController =
      TextEditingController();
  final TextEditingController _nacionalidadeController =
      TextEditingController();
  final TextEditingController _nomeAgenteController = TextEditingController();
  final TextEditingController _numeroAgenteController = TextEditingController();
  final TextEditingController _linkController = TextEditingController();

  String? _selectedPosition;
  String? _selectedClub;
  String? _selectedCategory;
  final List<String> _links = [];

  List<dynamic> _clubes = [];
  List<dynamic> _escaloes = [];

  bool _isLoading = false;

  late final String apiUrl;

  @override
  void initState() {
    apiUrl = dotenv.env['REACT_APP_SERVER_URL'] ?? 'http://localhost:8080';
    super.initState();
    _fetchClubes();
    _fetchEscaloes();
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('authToken');
  }

  Future<void> _fetchClubes() async {
    final token = await _getToken();
    final response = await http.get(
      Uri.parse('$apiUrl/clubes'),
      headers: {"Authorization": "Bearer $token"},
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      setState(() {
        _clubes = data['data'];
      });
    } else {
      print("Erro ao buscar clubes: ${response.statusCode}");
    }
  }

  Future<void> _fetchEscaloes() async {
    final token = await _getToken();
    final response = await http.get(
      Uri.parse('$apiUrl/escaloes'),
      headers: {"Authorization": "Bearer $token"},
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      setState(() {
        _escaloes = data['data'];
      });
    } else {
      print("Erro ao buscar escalões: ${response.statusCode}");
    }
  }

  Future<void> _criarAtleta() async {
    if (!_formKey.currentState!.validate()) {
      return; // Se a validação falhar, não faz nada
    }

    setState(() {
      _isLoading = true;
    });

    final token = await _getToken();
    final url = Uri.parse('$apiUrl/atletas');

    // Criar o corpo da requisição apenas com os campos obrigatórios
    final Map<String, dynamic> body = {
      "nome": _nomeController.text,
      "anoNascimento": int.tryParse(_anoNascimentoController.text) ?? 0,
      "nacionalidade": _nacionalidadeController.text,
    };

    // Campos opcionais: adicionar apenas se estiverem preenchidos corretamente
    if (_dataNascimentoController.text.isNotEmpty) {
      final regexDataNascimento =
          RegExp(r'^\d{4}-\d{2}-\d{2}$'); // Formato YYYY-MM-DD
      if (regexDataNascimento.hasMatch(_dataNascimentoController.text)) {
        body["dataNascimento"] = _dataNascimentoController.text;
      }
    }

    if (_selectedPosition != null && _selectedPosition!.isNotEmpty) {
      final posicao = int.tryParse(_selectedPosition!);
      if (posicao != null && posicao >= 1) {
        body["posicao"] = posicao;
      }
    }

    if (_selectedClub != null && _selectedClub!.isNotEmpty) {
      final idClube = int.tryParse(_selectedClub!);
      if (idClube != null && idClube >= 1) {
        body["idClube"] = idClube;
      }
    }

    if (_selectedCategory != null && _selectedCategory!.isNotEmpty) {
      final idEscalao = int.tryParse(_selectedCategory!);
      if (idEscalao != null && idEscalao >= 1) {
        body["idEscalao"] = idEscalao;
      }
    }

    if (_nomeAgenteController.text.isNotEmpty) {
      final regexNomeAgente = RegExp(r'^[a-zA-ZÀ-ÿ\s\-]+$');
      if (regexNomeAgente.hasMatch(_nomeAgenteController.text)) {
        body["nomeAgente"] = _nomeAgenteController.text;
      }
    }

    if (_numeroAgenteController.text.isNotEmpty) {
      final regexNumeroAgente = RegExp(r'^\+351\s9\d{8}$');
      if (regexNumeroAgente.hasMatch(_numeroAgenteController.text)) {
        body["numeroAgente"] = _numeroAgenteController.text;
      }
    }

    if (_links.isNotEmpty) {
      body["links"] = _links;
    }

    final response = await http.post(
      url,
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );

    setState(() {
      _isLoading = false;
    });

    if (response.statusCode == 201) {
      _showSnackBar("Atleta criado com sucesso!");
      _clearForm();
    } else {
      _showSnackBar("Erro ao criar atleta: ${response.body}");
    }
  }

  void _clearForm() {
    setState(() {
      _nomeController.clear();
      _dataNascimentoController.clear();
      _anoNascimentoController.clear();
      _nacionalidadeController.clear();
      _nomeAgenteController.clear();
      _numeroAgenteController.clear();
      _linkController.clear();
      _selectedPosition = null;
      _selectedClub = null;
      _selectedCategory = null;
      _links.clear();
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Função para abrir o DatePicker
  Future<void> _selectDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2101),
    );

    if (pickedDate != null) {
      final formattedDate = DateFormat('yyyy-MM-dd').format(pickedDate);
      setState(() {
        _dataNascimentoController.text = formattedDate;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Criar Atleta")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Nome
                      TextFormField(
                        controller: _nomeController,
                        decoration: const InputDecoration(
                          labelText: "Nome",
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Por favor, insira o nome do atleta";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Data de Nascimento
                      GestureDetector(
                        onTap: () => _selectDate(context),
                        child: AbsorbPointer(
                          child: TextFormField(
                            controller: _dataNascimentoController,
                            decoration: const InputDecoration(
                              labelText: "Data de Nascimento (YYYY-MM-DD)",
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.datetime,
                            validator: (value) {
                              if (value != null && value.isNotEmpty) {
                                final dateRegex =
                                    RegExp(r'^\d{4}-\d{2}-\d{2}$');
                                if (!dateRegex.hasMatch(value)) {
                                  return "Data inválida. Use o formato YYYY-MM-DD";
                                }
                              }
                              return null; // Permite que o campo fique vazio
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Ano de Nascimento
                      TextFormField(
                        controller: _anoNascimentoController,
                        decoration: const InputDecoration(
                          labelText: "Ano de Nascimento",
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Por favor, insira o ano de nascimento";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Nacionalidade
                      TextFormField(
                        controller: _nacionalidadeController,
                        decoration: const InputDecoration(
                          labelText: "Nacionalidade",
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Por favor, insira a nacionalidade";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Posição
                      DropdownButtonFormField<String>(
                        value: _selectedPosition,
                        items: const [
                          DropdownMenuItem(
                              value: "1", child: Text("Guarda-Redes")),
                          DropdownMenuItem(value: "2", child: Text("Defesa")),
                          DropdownMenuItem(value: "3", child: Text("Médio")),
                          DropdownMenuItem(value: "4", child: Text("Avançado")),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedPosition = value;
                          });
                        },
                        decoration: const InputDecoration(
                          labelText: "Posição",
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Clube
                      DropdownButtonFormField<String>(
                        value: _selectedClub,
                        items: _clubes.map((clube) {
                          return DropdownMenuItem(
                            value: clube['id'].toString(),
                            child: Text(clube['nome']),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedClub = value;
                          });
                        },
                        decoration: const InputDecoration(
                          labelText: "Clube",
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Escalão
                      DropdownButtonFormField<String>(
                        value: _selectedCategory,
                        items: _escaloes.map((escalao) {
                          return DropdownMenuItem(
                            value: escalao['id'].toString(),
                            child: Text(escalao['nome']),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedCategory = value;
                          });
                        },
                        decoration: const InputDecoration(
                          labelText: "Escalão",
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Nome do Agente
                      TextFormField(
                        controller: _nomeAgenteController,
                        decoration: const InputDecoration(
                          labelText: "Nome do Agente",
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Número do Agente
                      TextFormField(
                        controller: _numeroAgenteController,
                        decoration: const InputDecoration(
                          labelText: "Número do Agente",
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Links
                      TextFormField(
                        controller: _linkController,
                        decoration: const InputDecoration(
                          labelText: "Link (opcional)",
                          border: OutlineInputBorder(),
                        ),
                        onFieldSubmitted: (value) {
                          if (value.isNotEmpty) {
                            setState(() {
                              _links.add(value);
                            });
                            _linkController.clear();
                          }
                        },
                      ),
                      const SizedBox(height: 16),

                      // Botão de Enviar
                      ElevatedButton(
                        onPressed: _criarAtleta,
                        child: const Text("Criar Atleta"),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
