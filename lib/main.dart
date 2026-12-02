import 'package:flutter/material.dart';

import 'config/rotas.dart';
import 'screens/cadastro_screen.dart';
import 'screens/login_screen.dart';
import 'screens/movies_screen.dart';
import 'services/api_service.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Se já existe um token salvo, abre direto no catálogo.
  final logado = await ApiService().tokenSalvo() != null;
  runApp(MangeFlixApp(logado: logado));
}

class MangeFlixApp extends StatelessWidget {
  const MangeFlixApp({super.key, this.logado = false});

  final bool logado;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MangeFlix',
      debugShowCheckedModeBanner: false,
      theme: temaMangeFlix(),
      // Tela inicial: catálogo (se já logado) ou login
      home: logado ? const MoviesScreen() : const LoginScreen(),
      routes: {
        Rotas.login: (_) => const LoginScreen(),
        Rotas.cadastro: (_) => const CadastroScreen(),
        Rotas.filmes: (_) => const MoviesScreen(),
      },
    );
  }
}