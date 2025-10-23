import 'update_password_page.dart';
import 'package:flutter/material.dart';

class VerificationPage extends StatelessWidget {
  const VerificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Define o estilo do botão com um fallback se style for null
    final ButtonStyle buttonStyle = Theme.of(context).elevatedButtonTheme.style ??
        ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          textStyle: const TextStyle(fontSize: 16),
        );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verificar Código'),
        backgroundColor: Theme.of(context).colorScheme.primary, // Usa a cor primária do tema
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // Imagem no topo
              Image.asset(
                'images/logo.png', // Caminho para a tua imagem
                width: 100,
                height: 100,
              ),
              const SizedBox(height: 24.0),

              // Texto explicativo
              const Text(
                'Insira o código enviado para o seu email ou SMS:',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16.0),
              ),
              const SizedBox(height: 24.0),

              // Caixa de texto para o código
              const TextField(
                decoration: InputDecoration(
                  labelText: 'Código de Verificação',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 24.0),
              // Botão de Verificar
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: buttonStyle,
                  onPressed: () {
                    Navigator.push(
                        context,
                      MaterialPageRoute(
                        builder: (context) => const UpdatePasswordPage(),
                      ),
                      );
                    // Ação do botão de verificação
                  },
                  child: const Text('Verificar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
