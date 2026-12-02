import 'package:flutter/material.dart';

import '../config/rotas.dart';
import '../models/filme.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/filme_card.dart';
import '../widgets/logo_mangeflix.dart';

/// Tela de catálogo: consulta GET /api/filmes/ sempre que é carregada.
class MoviesScreen extends StatefulWidget {
  const MoviesScreen({super.key, this.api});

  /// Permite injetar um ApiService falso nos testes.
  final ApiService? api;

  @override
  State<MoviesScreen> createState() => _MoviesScreenState();
}

class _MoviesScreenState extends State<MoviesScreen> {
  late final ApiService _api = widget.api ?? ApiService();

  List<Filme> _filmes = [];
  bool _carregando = true;
  String? _erro;
  String _nomeUsuario = '';

  @override
  void initState() {
    super.initState();
    _carregarFilmes(); // busca na API toda vez que a tela abre (inclusive após reiniciar o app)
    _api.nomeUsuario().then((nome) {
      if (mounted) setState(() => _nomeUsuario = nome);
    });
  }

  Future<void> _carregarFilmes() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final filmes = await _api.listarFilmes();
      if (!mounted) return;
      setState(() => _filmes = filmes);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _erro = e.mensagem);
      final semSessao = await _api.tokenSalvo() == null;
      if (semSessao && mounted) _irParaLogin(e.mensagem);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<void> _sair() async {
    await _api.logout();
    if (mounted) _irParaLogin(null);
  }

  void _irParaLogin(String? mensagem) {
    final avisos = ScaffoldMessenger.of(context);
    Navigator.of(context).pushNamedAndRemoveUntil(Rotas.login, (_) => false);
    if (mensagem != null) avisos.showSnackBar(SnackBar(content: Text(mensagem)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Cores.fundo,
        foregroundColor: Cores.texto,
        title: const LogoMangeFlix(tamanho: 24),
        actions: [
          IconButton(
            tooltip: 'Atualizar',
            icon: const Icon(Icons.refresh),
            onPressed: _carregando ? null : _carregarFilmes,
          ),
          IconButton(
            key: const Key('botaoSair'),
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: _sair,
          ),
        ],
      ),
      body: SafeArea(child: _conteudo()),
    );
  }

  Widget _conteudo() {
    if (_carregando && _filmes.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Carregando filmes...', style: TextStyle(color: Cores.textoSuave)),
          ],
        ),
      );
    }

    if (_erro != null && _filmes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 64, color: Cores.textoSuave),
              const SizedBox(height: 16),
              Text(_erro!, textAlign: TextAlign.center),
              const SizedBox(height: 20),
              SizedBox(
                width: 220,
                child: ElevatedButton.icon(
                  onPressed: _carregarFilmes,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Tentar novamente'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: Cores.primaria,
      onRefresh: _carregarFilmes,
      child: LayoutBuilder(
        builder: (context, restricoes) {
          // Responsivo: 1 coluna no celular, 2 em telas largas (iPad / paisagem)
          final colunas = restricoes.maxWidth >= 700 ? 2 : 1;
          return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: (_filmes.length / colunas).ceil() + 1,
            itemBuilder: (context, indice) {
              if (indice == 0) return _cabecalho();
              final inicio = (indice - 1) * colunas;
              final linha = _filmes.skip(inicio).take(colunas).toList();
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < colunas; i++) ...[
                      if (i > 0) const SizedBox(width: 14),
                      Expanded(
                        child: i < linha.length ? FilmeCard(filme: linha[i]) : const SizedBox(),
                      ),
                    ],
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _cabecalho() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _nomeUsuario.isEmpty ? 'Catálogo de filmes' : 'Olá, $_nomeUsuario 👋',
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            '${_filmes.length} filmes disponíveis • puxe para atualizar',
            style: const TextStyle(color: Cores.textoSuave),
          ),
        ],
      ),
    );
  }
}
