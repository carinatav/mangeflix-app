import 'package:flutter/material.dart';

import '../config/rotas.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/logo_mangeflix.dart';
import '../widgets/mensagem_erro.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usuarioController = TextEditingController();
  final _senhaController = TextEditingController();
  final _api = ApiService();

  bool _carregando = false;
  bool _senhaVisivel = false;
  String? _erro;
  String? _sucesso;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Mensagem vinda da tela de cadastro
    final argumento = ModalRoute.of(context)?.settings.arguments;
    if (argumento is String && _sucesso == null) _sucesso = argumento;
  }

  @override
  void dispose() {
    _usuarioController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _carregando = true;
      _erro = null;
      _sucesso = null;
    });
    try {
      await _api.login(_usuarioController.text, _senhaController.text);
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(Rotas.filmes);
    } on ApiException catch (e) {
      setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const LogoMangeFlix(tamanho: 40),
                    const SizedBox(height: 8),
                    const Text(
                      'Seu catálogo de filmes',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Cores.textoSuave),
                    ),
                    const SizedBox(height: 36),
                    if (_sucesso != null) ...[
                      MensagemCaixa(texto: _sucesso!, sucesso: true),
                      const SizedBox(height: 16),
                    ],
                    if (_erro != null) ...[
                      MensagemCaixa(texto: _erro!),
                      const SizedBox(height: 16),
                    ],
                    TextFormField(
                      key: const Key('campoUsuario'),
                      controller: _usuarioController,
                      autocorrect: false,
                      textInputAction: TextInputAction.next,
                      decoration: decoracaoCampo('Usuário ou e-mail', Icons.person_outline),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Informe seu usuário.' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('campoSenha'),
                      controller: _senhaController,
                      obscureText: !_senhaVisivel,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _entrar(),
                      decoration: decoracaoCampo(
                        'Senha',
                        Icons.lock_outline,
                        sufixo: IconButton(
                          icon: Icon(_senhaVisivel ? Icons.visibility_off : Icons.visibility),
                          onPressed: () => setState(() => _senhaVisivel = !_senhaVisivel),
                        ),
                      ),
                      validator: (v) => (v == null || v.isEmpty) ? 'Informe sua senha.' : null,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      key: const Key('botaoEntrar'),
                      onPressed: _carregando ? null : _entrar,
                      child: _carregando
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                            )
                          : const Text('Entrar'),
                    ),
                    const SizedBox(height: 16),
                  Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,  children: [
                        const Text('Novo por aqui?', style: TextStyle(color: Cores.textoSuave)),
                        TextButton(
                          onPressed: _carregando
                              ? null
                              : () => Navigator.of(context).pushNamed(Rotas.cadastro),
                          child: const Text(
                            'Crie sua conta',
                            style: TextStyle(color: Cores.primariaClara, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
