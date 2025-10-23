import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:fl_chart/fl_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Importações para outras páginas
import 'create_athlete_page.dart';
import 'report_page.dart';
import 'login_page.dart';
import 'atletas_relatorio.dart';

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

// === Widgets dos Gráficos ===

// Gráfico de Pizza - Avaliação Global de Atletas
class PieChartWidget extends StatelessWidget {
  const PieChartWidget({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      height: 300,
      child: Column(
        children: [
          const Text("Avaliação Global de Atletas",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Expanded(
            child: PieChart(
              PieChartData(
                sections: _chartSections(),
                borderData: FlBorderData(show: false),
                sectionsSpace: 2,
                centerSpaceRadius: 40,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _chartSections() {
    final List<double> values = [20, 15, 10, 25, 30, 10];
    final List<Color> colors = [
      const Color(0xFFD5A107),
      const Color(0xFFBC900C),
      const Color(0xFF8B6D15),
      const Color(0xFF5A4B1F),
      const Color(0xFF282828),
      const Color(0xFFEDB202),
    ];
    final List<String> labels = ['1', '2', '3', '4', '5', 'Sem Avaliação'];

    return List.generate(values.length, (index) {
      return PieChartSectionData(
        value: values[index],
        color: colors[index],
        title: labels[index],
        radius: 50,
        titleStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    });
  }
}

// Gráfico de Barras - Equipas Criadas
class BarChartWidget extends StatelessWidget {
  const BarChartWidget({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      height: 300,
      child: Column(
        children: [
          const Text("Equipas Criadas",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Expanded(
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                barGroups: _chartGroups(),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: true)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final labels = [
                          'Escolinhas',
                          'Benjamins',
                          'Infantis',
                          'Iniciados',
                          'Juvenis',
                          'Juniores',
                          'Seniores'
                        ];
                        return Text(labels[value.toInt()]);
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<BarChartGroupData> _chartGroups() {
    final dataCompleta = [50, 40, 60, 70, 55, 80, 1];
    final dataIncompleta = [20, 10, 15, 5, 10, 25, 1];

    return List.generate(dataCompleta.length, (index) {
      return BarChartGroupData(x: index, barRods: [
        BarChartRodData(
            toY: dataCompleta[index].toDouble(),
            color: const Color(0xFF282828),
            width: 15),
        BarChartRodData(
            toY: dataIncompleta[index].toDouble(),
            color: const Color(0xFFEDB202),
            width: 15),
      ]);
    });
  }
}

// Gráfico de Linhas - Relatórios Criados e Tarefas
class LineChartWidget extends StatelessWidget {
  const LineChartWidget({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      height: 300,
      child: Column(
        children: [
          const Text("Relatórios Criados e Tarefas",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: true),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  _lineData(
                      [10, 15, 20, 25, 30], Colors.black, "Relatórios Criados"),
                  _lineData([5, 8, 6, 12, 10], const Color(0xFFEDB202),
                      "Olheiros Sem Tarefas"),
                  _lineData([2, 3, 1, 4, 3], const Color(0xFF5A4B1F),
                      "Tarefas Pendentes"),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  LineChartBarData _lineData(List<double> data, Color color, String label) {
    return LineChartBarData(
      spots: List.generate(
          data.length, (index) => FlSpot(index.toDouble(), data[index])),
      isCurved: true,
      color: color,
      barWidth: 3,
      belowBarData: BarAreaData(show: true, color: color.withOpacity(0.3)),
    );
  }
}

// Gráfico Doughnut - Tipo de Utilizadores
class DoughnutChartWidget extends StatelessWidget {
  const DoughnutChartWidget({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      height: 300,
      child: Column(
        children: [
          const Text("Tipo de Utilizadores",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Expanded(
            child: PieChart(
              PieChartData(
                sections: _chartSections(),
                borderData: FlBorderData(show: false),
                centerSpaceRadius: 50,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _chartSections() {
    final List<double> values = [50, 25, 15, 10];
    final List<Color> colors = [
      const Color(0xFF282828),
      const Color(0xFFEDB202),
      const Color(0xFF5A4B1F),
      const Color(0xFF8B6D15),
    ];
    final List<String> labels = ['Admin', 'Olheiro', 'Outro', 'Sem Permissões'];

    return List.generate(values.length, (index) {
      return PieChartSectionData(
        value: values[index],
        color: colors[index],
        title: labels[index],
        radius: 50,
        titleStyle: const TextStyle(
            fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
      );
    });
  }
}

class HomePageAdmin extends StatefulWidget {
  const HomePageAdmin({super.key});

  @override
  HomePageAdminState createState() => HomePageAdminState();
}

class HomePageAdminState extends State<HomePageAdmin> {
  // Variáveis e estado
  List<Task> tasks = [];
  bool isLoading = true;
  int tipoUtilizador = 2; // Exemplo de tipo de usuário
  late Uint8List clubeAtletaImage;
  Uint8List clubeContraImage = Uint8List(0);
  int _selectedIndex = 0;

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('authToken');
  }

  late final String apiUrl;

  @override
  void initState() {
    super.initState();
    apiUrl = dotenv.env['REACT_APP_SERVER_URL'] ?? 'http://localhost:8080';
    // Como removemos o fetchNextTasks, definimos isLoading como false diretamente.
    isLoading = false;
  }

  // (Opcional) Caso não esteja usando essa função em outro contexto, pode removê-la também.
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
        // Exemplo de lógica para armazenar imagens; ajuste conforme necessário.
        if (tasks.isNotEmpty && imageUrl == tasks[0].clubeAtletaIconUrl) {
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
      _selectedIndex = 0;
    });

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Drawer com as opções de navegação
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
                Navigator.pop(context);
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
              leading: const Icon(Icons.assignment),
              title: const Text('Relatórios'),
              onTap: () {
                _onItemTapped(3);
                Navigator.pop(context);
              },
            ),
            // Item de Logout
            ListTile(
              leading: const Icon(Icons.exit_to_app),
              title: const Text('Logout'),
              onTap: () {
                Navigator.pop(context);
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
          : null,
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : IndexedStack(
              index: _selectedIndex,
              children: [
                // Página de Início com os gráficos
                SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: const [
                      PieChartWidget(),
                      BarChartWidget(),
                      LineChartWidget(),
                      DoughnutChartWidget(),
                    ],
                  ),
                ),
                // Página para criar atleta
                const CreateAthletePage(),
                // Página para criar relatório
                const CreateReportPage(),
                // Página de relatórios
                const AthleteReportPage(),
              ],
            ),
      bottomNavigationBar: Theme(
        data: ThemeData(
          bottomNavigationBarTheme: const BottomNavigationBarThemeData(
            selectedItemColor: Colors.black,
            unselectedItemColor: Colors.black,
            showUnselectedLabels: true,
            selectedLabelStyle: TextStyle(color: Colors.black),
            unselectedLabelStyle: TextStyle(color: Colors.black),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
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
              icon: Icon(Icons.assignment),
              label: 'Relatórios',
            ),
          ],
        ),
      ),
    );
  }
}
