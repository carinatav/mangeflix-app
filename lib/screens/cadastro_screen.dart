import 'package:flutter/material.dart';

import '../config/rotas.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/mensagem_erro.dart';

class CadastroScreen extends StatefulWidget {
  const CadastroScreen({super.key});

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _usuario = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  final _confirmacao = TextEditingController();
  final _api = ApiService();

  bool _carregando = false;
  String? _erro;

  static final _regexEmail = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  @override
  void dispose() {
    for (final c in [_nome, _usuario, _email, _senha, _confirmacao]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _cadastrar() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      await _api.cadastrar(
        nome: _nome.text,
        usuario: _usuario.text,
        email: _email.text,
        senha: _senha.text,
        confirmacao: _confirmacao.text,
      );
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        Rotas.login,
        (_) => false,
        arguments: 'Cadastro realizado com sucesso! Faça login para continuar.',
      );
    } on ApiException catch (e) {
      setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Widget _espaco() => const SizedBox(height: 14);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Cores.fundo,
        foregroundColor: Cores.texto,
        title: const Text('Criar conta'),
      ),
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
                    if (_erro != null) ...[MensagemCaixa(texto: _erro!), _espaco()],
                    TextFormField(
                      controller: _nome,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: decoracaoCampo('Nome', Icons.badge_outlined),
                      validator: (v) => (v ?? '').trim().isEmpty ? 'Informe seu nome.' : null,
                    ),
                    _espaco(),
                    TextFormField(
                      controller: _usuario,
                      autocorrect: false,
                      textInputAction: TextInputAction.next,
                      decoration: decoracaoCampo('Nome de usuário', Icons.person_outline),
                      validator: (v) => (v ?? '').trim().isEmpty ? 'Escolha um nome de usuário.' : null,
                    ),
                    _espaco(),
                    TextFormField(
                      controller: _email,
                      autocorrect: false,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: decoracaoCampo('E-mail', Icons.email_outlined),
                      validator: (v) {
                        final email = (v ?? '').trim();
                        if (email.isEmpty) return 'Informe seu e-mail.';
                        if (!_regexEmail.hasMatch(email)) return 'E-mail inválido.';
                        return null;
                      },
                    ),
                    _espaco(),
                    TextFormField(
                      controller: _senha,
                      obscureText: true,
                      textInputAction: TextInputAction.next,
                      decoration: decoracaoCampo('Senha', Icons.lock_outline),
                      validator: (v) {
                        if ((v ?? '').isEmpty) return 'Crie uma senha.';
                        if (v!.length < 6) return 'A senha deve ter pelo menos 6 caracteres.';
                        return null;
                      },
                    ),
                    _espaco(),
                    TextFormField(
                      controller: _confirmacao,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _cadastrar(),
                      decoration: decoracaoCampo('Confirmar senha', Icons.lock_reset),
                      validator: (v) => v != _senha.text ? 'As senhas não conferem.' : null,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _carregando ? null : _cadastrar,
                      child: _carregando
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                            )
                          : const Text('Cadastrar'),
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
