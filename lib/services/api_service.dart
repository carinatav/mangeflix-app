import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../models/filme.dart';

/// Erro com mensagem pronta para mostrar ao usuário.
class ApiException implements Exception {
  final String mensagem;
  ApiException(this.mensagem);

  @override
  String toString() => mensagem;
}

/// Toda a comunicação HTTP com a API Django fica concentrada aqui.
class ApiService {
  ApiService({http.Client? cliente}) : _cliente = cliente ?? http.Client();

  final http.Client _cliente;
  static const _chaveToken = 'mangeflix_access_token';
  static const _chaveNome = 'mangeflix_nome_usuario';

  Uri _url(String caminho) => Uri.parse('${ApiConfig.baseUrl}$caminho');

  Map<String, String> _cabecalhos([String? token]) => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  // ---------------- Autenticação ----------------

  /// POST /api/token/ → salva o token JWT localmente.
  Future<void> login(String usuario, String senha) async {
    final resposta = await _enviar(() => _cliente.post(
          _url('/token/'),
          headers: _cabecalhos(),
          body: jsonEncode({'username': usuario.trim(), 'password': senha}),
        ));

    if (resposta.statusCode == 200) {
      final dados = jsonDecode(utf8.decode(resposta.bodyBytes)) as Map<String, dynamic>;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_chaveToken, dados['access'] as String);
      final usuarioJson = dados['usuario'] as Map<String, dynamic>?;
      final nome = (usuarioJson?['nome'] as String?)?.trim();
      await prefs.setString(
        _chaveNome,
        (nome == null || nome.isEmpty) ? usuario.trim() : nome,
      );
      return;
    }
    if (resposta.statusCode == 401 || resposta.statusCode == 400) {
      throw ApiException('Usuário ou senha inválidos.');
    }
    throw ApiException('Erro no servidor (${resposta.statusCode}). Tente novamente.');
  }

  /// POST /api/usuarios/cadastro/
  Future<void> cadastrar({
    required String nome,
    required String usuario,
    required String email,
    required String senha,
    required String confirmacao,
  }) async {
    final resposta = await _enviar(() => _cliente.post(
          _url('/usuarios/cadastro/'),
          headers: _cabecalhos(),
          body: jsonEncode({
            'nome': nome.trim(),
            'username': usuario.trim(),
            'email': email.trim(),
            'password': senha,
            'password2': confirmacao,
          }),
        ));

    if (resposta.statusCode == 201) return;
    throw ApiException(_extrairMensagem(resposta, 'Não foi possível concluir o cadastro.'));
  }

  Future<String?> tokenSalvo() async =>
      (await SharedPreferences.getInstance()).getString(_chaveToken);

  Future<String> nomeUsuario() async =>
      (await SharedPreferences.getInstance()).getString(_chaveNome) ?? '';

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_chaveToken);
    await prefs.remove(_chaveNome);
  }

  // ---------------- Filmes ----------------

  /// GET /api/filmes/
  Future<List<Filme>> listarFilmes() async {
    final token = await tokenSalvo();
    final resposta = await _enviar(
      () => _cliente.get(_url('/filmes/'), headers: _cabecalhos(token)),
    );

    if (resposta.statusCode == 401) {
      await logout();
      throw ApiException('Sua sessão expirou. Faça login novamente.');
    }
    if (resposta.statusCode != 200) {
      throw ApiException('Erro ao carregar filmes (${resposta.statusCode}).');
    }
    final lista = jsonDecode(utf8.decode(resposta.bodyBytes)) as List<dynamic>;
    return lista.map((item) => Filme.fromJson(item as Map<String, dynamic>)).toList();
  }

  // ---------------- Utilitários ----------------

  Future<http.Response> _enviar(Future<http.Response> Function() requisicao) async {
    try {
      return await requisicao().timeout(ApiConfig.timeout);
    } on SocketException {
      throw ApiException(
        'Não foi possível conectar à API em ${ApiConfig.baseUrl}. '
        'Verifique se o servidor está rodando e se o celular está na mesma rede Wi-Fi.',
      );
    } on TimeoutException {
      throw ApiException('O servidor demorou para responder. Tente novamente.');
    } on http.ClientException {
      throw ApiException('Falha de comunicação com a API (${ApiConfig.baseUrl}).');
    }
  }

  /// Converte erros do DRF ({"campo": ["mensagem"]}) em uma frase.
  String _extrairMensagem(http.Response resposta, String padrao) {
    try {
      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));
      if (dados is Map && dados.isNotEmpty) {
        if (dados['detail'] != null) return dados['detail'].toString();
        final primeiro = dados.values.first;
        if (primeiro is List && primeiro.isNotEmpty) return primeiro.first.toString();
        return primeiro.toString();
      }
    } catch (_) {
      // corpo não é JSON
    }
    return padrao;
  }
}
