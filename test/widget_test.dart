import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangeflix_app/main.dart';
import 'package:mangeflix_app/models/filme.dart';
import 'package:mangeflix_app/screens/movies_screen.dart';
import 'package:mangeflix_app/services/api_service.dart';
import 'package:mangeflix_app/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// ApiService falso: devolve filmes fixos sem acessar a rede.
class ApiFalsa extends ApiService {
  ApiFalsa({this.falhar = false});

  final bool falhar;

  @override
  Future<List<Filme>> listarFilmes() async {
    if (falhar) throw ApiException('Não foi possível conectar à API.');
    return const [
      Filme(id: 1, titulo: 'Matrix', sinopse: '', genero: 'Ação', anoLancamento: 1999,
          duracao: '2h16min', nota: 4.7, imagem: ''),
      Filme(id: 2, titulo: 'Ponyo', sinopse: '', genero: 'Animação', anoLancamento: 2006,
          duracao: '2.3 horas', nota: 3, imagem: ''),
    ];
  }

  @override
  Future<String> nomeUsuario() async => 'Ana';

  @override
  Future<String?> tokenSalvo() async => 'token-falso';
}

Widget _app(Widget tela) => MaterialApp(theme: temaMangeFlix(), home: tela);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Login valida campos obrigatórios', (tester) async {
    await tester.pumpWidget(const MangeFlixApp());
    await tester.tap(find.byKey(const Key('botaoEntrar')));
    await tester.pump();

    expect(find.text('Informe seu usuário.'), findsOneWidget);
    expect(find.text('Informe sua senha.'), findsOneWidget);
  });

  testWidgets('Login navega para a tela de cadastro', (tester) async {
    await tester.pumpWidget(const MangeFlixApp());
    await tester.tap(find.text('Crie sua conta'));
    await tester.pumpAndSettle();

    expect(find.text('Criar conta'), findsOneWidget);
    expect(find.text('Confirmar senha'), findsOneWidget);
  });

  testWidgets('MoviesScreen exibe os filmes vindos da API', (tester) async {
    await tester.pumpWidget(_app(MoviesScreen(api: ApiFalsa())));
    expect(find.byType(CircularProgressIndicator), findsWidgets); // indicador de carregamento
    await tester.pumpAndSettle();

    expect(find.text('Matrix'), findsWidgets);
    expect(find.text('Ponyo'), findsWidgets);
    expect(find.text('Lançamento: 1999'), findsOneWidget);
    expect(find.text('Duração: 2h16min'), findsOneWidget);
    expect(find.text('4.7'), findsOneWidget);
  });

  testWidgets('MoviesScreen mostra erro e botão de tentar novamente', (tester) async {
    await tester.pumpWidget(_app(MoviesScreen(api: ApiFalsa(falhar: true))));
    await tester.pumpAndSettle();

    expect(find.text('Não foi possível conectar à API.'), findsOneWidget);
    expect(find.text('Tentar novamente'), findsOneWidget);
  });
}
