import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Carrega as variáveis de ambiente do arquivo .env
  await dotenv.load(fileName: ".env");
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Athlete Report App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const AthleteReportPage(),
    );
  }
}

class AthleteReportPage extends StatefulWidget {
  const AthleteReportPage({super.key});

  @override
  State<AthleteReportPage> createState() => _AthleteReportPageState();
}

class _AthleteReportPageState extends State<AthleteReportPage> {
  Future<List<dynamic>>? _athletesFuture;
  List<dynamic> _reports = [];
  int? _selectedAthleteId;

  late final String apiUrl;

  @override
  void initState() {
    super.initState();
    // Caso a variável não esteja definida no .env, será usado o localhost
    apiUrl = dotenv.env['REACT_APP_SERVER_URL'] ?? 'http://localhost:8080';
    _athletesFuture = _loadAthletes();
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('authToken');
  }

  Future<List<dynamic>> _loadAthletes() async {
    final token = await _getToken();
    if (token == null) {
      _showDialog(
        "Erro", 
        "Token de autenticação não encontrado. Faça login novamente."
      );
      return [];
    }

    // Constrói a URL completa utilizando Uri.parse
    final url = Uri.parse('$apiUrl/atletas/todos');
    final headers = {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json"
    };

    try {
      final response = await http.get(url, headers: headers);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['data'] ?? [];
      } else {
        _showDialog("Erro", "Erro ao carregar atletas: ${response.statusCode}");
      }
    } catch (e) {
      _showDialog("Erro", "Falha na comunicação com o servidor: $e");
    }
    return [];
  }

  Future<void> _loadReports(int athleteId) async {
    setState(() {
      _selectedAthleteId = athleteId;
      _reports = [];
    });

    final token = await _getToken();
    if (token == null) {
      _showDialog(
        "Erro", 
        "Token de autenticação não encontrado. Faça login novamente."
      );
      return;
    }

    final url = Uri.parse('$apiUrl/relatorios/atleta/$athleteId');
    final headers = {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json"
    };

    try {
      final response = await http.get(url, headers: headers);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() => _reports = data['data'] ?? []);
      } else {
        _showDialog("Erro", "Atleta sem relatórios");
      }
    } catch (e) {
      _showDialog("Erro", "Falha na comunicação com o servidor: $e");
    }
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
            child: const Text("OK")
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Consultar Atletas e Relatórios"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _athletesFuture = _loadAthletes();
              });
            },
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _athletesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return const Center(child: Text("Erro ao carregar atletas"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Nenhum atleta encontrado"));
          }

          final athletes = snapshot.data!;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: athletes.length,
                    itemBuilder: (ctx, index) {
                      final athlete = athletes[index];
                      return ListTile(
                        title: Text(athlete['nome'] ?? 'Nome desconhecido'),
                        subtitle: Text(athlete['nacionalidade'] ??
                            'Nacionalidade desconhecida'),
                        trailing: Icon(
                          _selectedAthleteId == athlete['id']
                              ? Icons.check
                              : Icons.arrow_forward,
                        ),
                        onTap: () => _loadReports(athlete['id']),
                      );
                    },
                  ),
                ),
                if (_reports.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Relatórios do Atleta',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ..._reports.map((report) {
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            title: Text('Relatório de ${report['data']}'),
                            subtitle: Text('Avaliação final: ${report['avaliacaoFinal']}'),
                          ),
                        );
                      }).toList(),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
