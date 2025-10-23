import 'dart:convert';
import 'dart:typed_data'; // Adicionando import para trabalhar com Uint8List
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Importações para outras páginas
import 'listar_tarefas.dart';
import 'create_athlete_page.dart';
import 'report_page.dart';
import 'login_page.dart';

/// Modelo para representar cada tarefa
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
  });
}

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  // Lista de próximas tarefas
  List<Task> tasks = [];
  bool isLoading = true;

  // Exemplo: variável para tipo de usuário.
  int tipoUtilizador = 2; // Ajuste conforme a lógica do seu app

  // Variáveis para armazenar as imagens dos clubes (inicializadas com Uint8List vazio)
  Uint8List clubeAtletaImage = Uint8List(0);
  Uint8List clubeContraImage = Uint8List(0);

  int _selectedIndex = 0; // Índice do item selecionado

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
  Future<void> fetchImage(String imageUrl) async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse(imageUrl),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        // Armazenando a imagem do clube do atleta ou do clube contra
        if (imageUrl == tasks[0].clubeAtletaIconUrl) {
          clubeAtletaImage = response.bodyBytes;
        } else {
          clubeContraImage = response.bodyBytes;
        }
      } else {
        debugPrint('Erro ao buscar imagem: ${response.statusCode}');
      }
    } catch (error) {
      debugPrint("Erro ao buscar imagem: $error");
    }
  }

  Future<void> fetchNextTasks() async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse('$apiUrl/tarefas/proxima'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);

        if (jsonResponse['success'] == true) {
          final dynamic data = jsonResponse['data'];
          if (data is Map<String, dynamic>) {
            tasks = [
              Task(
                date: DateFormat('dd-MM-yyyy')
                    .format(DateTime.parse(data['data'])),
                horaInicio: DateFormat('HH:mm')
                    .format(DateTime.parse(data['horaInicio'])),
                horaFim:
                    DateFormat('HH:mm').format(DateTime.parse(data['horaFim'])),
                jogaCasa: data['jogaCasa'],
                nomeAtleta: data['atleta']['nome'],
                clubeAtleta: data['atleta']['clube']['nome'],
                clubeContra: data['clube']['nome'],
                clubeAtletaIconUrl: data['atleta']['clube']['icon'] ?? '',
                clubeContraIconUrl: data['clube']['icon'] ?? '',
              )
            ];
            if (tasks.isNotEmpty) {
              // Aguardando as imagens de ambos os clubes
              await fetchImage(tasks[0].clubeAtletaIconUrl);
              await fetchImage(tasks[0].clubeContraIconUrl);
            }
          }
        }
      } else if (response.statusCode == 404) {
        // Caso não haja tarefas, a lista ficará vazia
      } else {
        debugPrint('Erro na requisição: ${response.statusCode}');
      }
    } catch (error) {
      debugPrint("Erro no servidor: $error");
    }

    setState(() {
      isLoading = false;
    });
  }

  // Função de navegação para atualizar o índice
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // Função de logout: remove o token e redireciona para a tela de login
  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('authToken');

    setState(() {
      _selectedIndex =
          0; // Garante que a BottomNavigationBar fique em um índice válido
    });

    // Navega para a página de login e remove todas as páginas anteriores da pilha
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Adicionando o Drawer com as mesmas funções do BottomNavigationBar
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.black,
              ),
              child: Text(
                'Menu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Início'),
              onTap: () {
                _onItemTapped(0);
                Navigator.pop(context); // Fecha o Drawer
              },
            ),
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text('Criar Atleta'),
              onTap: () {
                _onItemTapped(1);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.report),
              title: const Text('Criar Relatório'),
              onTap: () {
                _onItemTapped(2);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.list),
              title: const Text('Próximas Tarefas'),
              onTap: () {
                _onItemTapped(3);
                Navigator.pop(context);
              },
            ),
            // Adicionando o item de Logout
            ListTile(
              leading: const Icon(Icons.exit_to_app),
              title: const Text('Logout'),
              onTap: () {
                Navigator.pop(context);
                // Fecha o Drawer e realiza o logout
                _logout();
              },
            ),
          ],
        ),
      ),
      appBar: _selectedIndex == 0
          ? AppBar(
              title: const Text("Início"),
            )
          : null, // Exibe o AppBar condicionalmente na primeira página
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : IndexedStack(
              index: _selectedIndex,
              children: [
                // Página de Início (mostra próximas tarefas e o botão "Todas as Tarefas")
                SingleChildScrollView(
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
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: tasks.length,
                                    itemBuilder: (context, index) {
                                      final task = tasks[index];
                                      return Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 16),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "Próxima Tarefa",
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
                                                      fontWeight:
                                                          FontWeight.bold),
                                                ),
                                                const SizedBox(width: 8),
                                                if (clubeAtletaImage.isNotEmpty)
                                                  ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            50),
                                                    child: Image.memory(
                                                      clubeAtletaImage,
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
                                                  style: const TextStyle(
                                                      fontSize: 14),
                                                ),
                                                const SizedBox(width: 8),
                                                if (clubeContraImage.isNotEmpty)
                                                  ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            50),
                                                    child: Image.memory(
                                                      clubeContraImage,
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
                                              style:
                                                  const TextStyle(fontSize: 14),
                                            ),
                                            // Divider para separar as tarefas (exceto a última)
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
                // Página para criar atleta
                const CreateAthletePage(),
                // Página para criar relatório
                const CreateReportPage(),
                // Página de Próximas Tarefas
                const ListarTarefas(),
              ],
            ),
      bottomNavigationBar: Theme(
        data: ThemeData(
          bottomNavigationBarTheme: const BottomNavigationBarThemeData(
            selectedItemColor: Colors.black, // Ícone selecionado em preto
            unselectedItemColor:
                Colors.black, // Ícones não selecionados em preto
            showUnselectedLabels: true, // Mostra rótulos não selecionados
            selectedLabelStyle: TextStyle(color: Colors.black),
            unselectedLabelStyle: TextStyle(color: Colors.black),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex, // Índice selecionado
          onTap: _onItemTapped, // Atualiza o índice na navegação
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Início',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.add),
              label: 'Criar Atleta',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.report),
              label: 'Criar Relatório',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.list),
              label: 'Próximas Tarefas',
            ),
          ],
        ),
      ),
    );
  }
}
