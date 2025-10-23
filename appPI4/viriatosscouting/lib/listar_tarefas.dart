import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

// Modelo para representar cada tarefa
class Task {
  final String date;
  final String horaInicio;
  final String horaFim;
  final bool jogaCasa;
  final String nomeAtleta;
  final String clubeAtleta;
  final String clubeContra;
  final String clubeAtletaIconUrl;
  final String clubeContraIconUrl;
  Uint8List? clubeAtletaIcon;
  Uint8List? clubeContraIcon;

  Task({
    required this.date,
    required this.horaInicio,
    required this.horaFim,
    required this.jogaCasa,
    required this.nomeAtleta,
    required this.clubeAtleta,
    required this.clubeContra,
    required this.clubeAtletaIconUrl,
    required this.clubeContraIconUrl,
    this.clubeAtletaIcon,
    this.clubeContraIcon,
  });
}

class ListarTarefas extends StatefulWidget {
  const ListarTarefas({Key? key}) : super(key: key);

  @override
  ListarTarefasState createState() => ListarTarefasState();
}

class ListarTarefasState extends State<ListarTarefas> {
  List<Task> tasks = [];
  bool isLoading = true;

  int tipoUtilizador = 2; // Ajuste conforme a lógica do seu app

  late Uint8List clubeAtletaImage;
  Uint8List clubeContraImage = Uint8List(0);


  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('authToken');
  }

  late final String apiUrl;

  @override
  void initState() {
    super.initState();
    apiUrl = dotenv.env['REACT_APP_SERVER_URL'] ?? 'http://localhost:8080';
    if (tipoUtilizador != 1) {
      fetchNextTasks();
    } else {
      isLoading = false;
    }
  }

  // Função para buscar uma imagem e armazená-la
  Future<Uint8List?> fetchImage(String imageUrl) async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse(imageUrl),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        return response.bodyBytes;
      } else {
        debugPrint('Erro ao buscar imagem: ${response.statusCode}');
        return null;
      }
    } catch (error) {
      debugPrint("Erro ao buscar imagem: $error");
      return null;
    }
  }

  Future<void> fetchNextTasks() async {
    List<Task> fetchedTasks = [];

    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse('$apiUrl/tarefas/proximas'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);

        if (jsonResponse['success'] == true) {
          final dynamic data = jsonResponse['data'];

          if (data is List) {
            for (var item in data) {
              Uint8List? atletaIcon =
                  await fetchImage(item['atleta']['clube']['icon'] ?? '');
              Uint8List? contraIcon =
                  await fetchImage(item['clube']['icon'] ?? '');

              fetchedTasks.add(Task(
                date: DateFormat('dd-MM-yyyy')
                    .format(DateTime.parse(item['data'])),
                horaInicio: DateFormat('HH:mm')
                    .format(DateTime.parse(item['horaInicio'])),
                horaFim:
                    DateFormat('HH:mm').format(DateTime.parse(item['horaFim'])),
                jogaCasa: item['jogaCasa'],
                nomeAtleta: item['atleta']['nome'],
                clubeAtleta: item['atleta']['clube']['nome'],
                clubeContra: item['clube']['nome'],
                clubeAtletaIconUrl: item['atleta']['clube']['icon'] ?? '',
                clubeContraIconUrl: item['clube']['icon'] ?? '',
                clubeAtletaIcon: atletaIcon,
                clubeContraIcon: contraIcon,
              ));
            }
          }
        }
      } else {
        debugPrint('Erro na requisição: ${response.statusCode}');
      }
    } catch (error) {
      debugPrint("Erro no servidor: $error");
    }

    setState(() {
      tasks = fetchedTasks;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tarefas"),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  if (tipoUtilizador != 1)
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: tasks.isNotEmpty
                            ? ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: tasks.length,
                                itemBuilder: (context, index) {
                                  final task = tasks[index];
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Tarefa ${index + 1}",
                                          style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Text(
                                              "${task.nomeAtleta} - ${task.clubeAtleta}",
                                              style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                            const SizedBox(width: 8),
                                            if (task.clubeAtletaIcon != null)
                                              ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(50),
                                                child: Image.memory(
                                                  task.clubeAtletaIcon!,
                                                  width: 32,
                                                  height: 32,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Text(
                                              "Jogo contra ${task.clubeContra}",
                                              style:
                                                  const TextStyle(fontSize: 14),
                                            ),
                                            const SizedBox(width: 8),
                                            if (task.clubeContraIcon != null)
                                              ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(50),
                                                child: Image.memory(
                                                  task.clubeContraIcon!,
                                                  width: 32,
                                                  height: 32,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          "Em casa do ${task.jogaCasa ? task.clubeAtleta : task.clubeContra}, "
                                          "das ${task.horaInicio} até ${task.horaFim} do dia ${task.date}",
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                        if (index != tasks.length - 1)
                                          const Divider(height: 24),
                                      ],
                                    ),
                                  );
                                },
                              )
                            : const Center(
                                child: Text(
                                  "Não há tarefas disponíveis no momento.",
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
