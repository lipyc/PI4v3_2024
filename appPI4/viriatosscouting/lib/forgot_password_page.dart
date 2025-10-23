import 'package:flutter/material.dart';
import 'verification_page.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  _ForgotPasswordPageState createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  String? selectedOption;

  @override
  Widget build(BuildContext context) {
    final ButtonStyle buttonStyle =
        Theme.of(context).elevatedButtonTheme.style!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recuperar Palavra Passe'),
        backgroundColor:
            Theme.of(context).colorScheme.primary, // Usa a cor primária do tema
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // Imagem no centro
              Image.asset(
                'images/logo.png', // Caminho para a tua imagem
                width: 100,
                height: 100,
              ),
              const SizedBox(height: 24.0),

              // Texto com instruções
              const Text(
                'Escolha o método de recuperação da palavra passe:',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16.0),
              ),
              const SizedBox(height: 24.0),

              // Dropdown para selecionar método de recuperação
              DropdownButtonFormField<String>(
                value: selectedOption,
                hint: const Text('Selecionar método'),
                items: const [
                  DropdownMenuItem(
                    value: 'email',
                    child: Text('Enviar por Email'),
                  ),
                  DropdownMenuItem(
                    value: 'sms',
                    child: Text('Enviar por SMS'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    selectedOption = value;
                  });
                },
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24.0),

              // Botão de continuar
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: buttonStyle,
                  onPressed: () {
                    if (selectedOption != null) {
                      if (selectedOption == 'email') {
                        // Lógica para enviar por email
                      } else if (selectedOption == 'sms') {
                        // Lógica para enviar por SMS
                      }
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const VerificationPage()),
                      );
                    } else {
                      // Mostra um aviso se não tiver nada selecionado
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text(
                                'Por favor, selecione um método de recuperação.')),
                      );
                    }
                  },
                  child: const Text('Continuar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}