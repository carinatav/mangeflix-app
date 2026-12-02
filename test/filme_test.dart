import 'package:flutter_test/flutter_test.dart';
import 'package:mangeflix_app/models/filme.dart';

void main() {
  test('Filme.fromJson converte os campos da API', () {
    final filme = Filme.fromJson({
      'id': 3,
      'titulo': 'Matrix',
      'sinopse': 'Neo...',
      'genero': 'Ficção científica',
      'ano_lancamento': 1999,
      'duracao': '2h16min',
      'nota': '4.7',
      'imagem': 'http://192.168.0.10:8000/static/filmes/posters/matrix.png',
    });

    expect(filme.id, 3);
    expect(filme.titulo, 'Matrix');
    expect(filme.anoLancamento, 1999);
    expect(filme.duracao, '2h16min');
    expect(filme.nota, 4.7);
  });

  test('Filme.fromJson tolera campos ausentes', () {
    final filme = Filme.fromJson({'id': 1, 'titulo': 'X', 'ano_lancamento': '2004', 'nota': null});
    expect(filme.anoLancamento, 2004);
    expect(filme.nota, 0);
    expect(filme.imagem, '');
  });
}
