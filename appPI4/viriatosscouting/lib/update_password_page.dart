import 'package:flutter/material.dart';
import 'login_page.dart';

class UpdatePasswordPage extends StatefulWidget {
  const UpdatePasswordPage({super.key});

  @override
  _UpdatePasswordPageState createState() => _UpdatePasswordPageState();
}

class _UpdatePasswordPageState extends State<UpdatePasswordPage> {
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ButtonStyle buttonStyle = Theme.of(context).elevatedButtonTheme.style ??
        ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          textStyle: const TextStyle(fontSize: 16),
        );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Atualizar Palavra-Passe'),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // Caixa de texto para a nova palavra-passe
              TextField(
                controller: _newPasswordController,
                decoration: const InputDecoration(
                  labelText: 'Nova Palavra-Passe',
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 16.0),

              // Caixa de texto para confirmar a nova palavra-passe
              TextField(
                controller: _confirmPasswordController,
                decoration: const InputDecoration(
                  labelText: 'Confirmar Nova Palavra-Passe',
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 24.0),

              // Botão de Atualizar Palavra-Passe
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: buttonStyle,
                  onPressed: () {
                    // Validação das palavras-passe
                    if (_newPasswordController.text == _confirmPasswordController.text) {
                      // Navega para a página de login
                      Navigator.push(
                        context,
                      MaterialPageRoute(
                        builder: (context) =>  LoginPage(),
                      ),
                      );
                    } else {
                      // Exibe uma mensagem de erro se as palavras-passe não coincidirem
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('As palavras-passe não coincidem.')),
                      );
                    }
                  },
                  child: const Text('Atualizar Palavra-Passe'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}