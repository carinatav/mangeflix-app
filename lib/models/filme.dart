/// Modelo de filme retornado por GET /api/filmes/.
class Filme {
  final int id;
  final String titulo;
  final String sinopse;
  final String genero;
  final int anoLancamento;
  final String duracao;
  final double nota;
  final String imagem;

  const Filme({
    required this.id,
    required this.titulo,
    required this.sinopse,
    required this.genero,
    required this.anoLancamento,
    required this.duracao,
    required this.nota,
    required this.imagem,
  });

  factory Filme.fromJson(Map<String, dynamic> json) {
    return Filme(
      id: json['id'] as int,
      titulo: (json['titulo'] ?? '').toString(),
      sinopse: (json['sinopse'] ?? '').toString(),
      genero: (json['genero'] ?? '').toString(),
      anoLancamento: int.tryParse('${json['ano_lancamento']}') ?? 0,
      duracao: (json['duracao'] ?? '').toString(),
      // O DRF envia DecimalField como texto ("4.5")
      nota: double.tryParse('${json['nota']}') ?? 0,
      imagem: (json['imagem'] ?? '').toString(),
    );
  }
}
