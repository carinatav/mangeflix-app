import 'package:flutter/material.dart';

import '../models/filme.dart';
import '../theme.dart';

/// Card com pôster, título, duração, ano e nota de um filme.
class FilmeCard extends StatelessWidget {
  const FilmeCard({super.key, required this.filme});

  final Filme filme;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Cores.superficie,
      elevation: 3,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      clipBehavior: Clip.antiAlias,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 110, height: 165, child: _Poster(url: filme.imagem, titulo: filme.titulo)),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    filme.titulo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  if (filme.genero.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      filme.genero,
                      style: const TextStyle(color: Cores.primariaClara, fontWeight: FontWeight.w600),
                    ),
                  ],
                  const SizedBox(height: 10),
                  _Info(icone: Icons.calendar_today, texto: 'Lançamento: ${filme.anoLancamento}'),
                  _Info(icone: Icons.schedule, texto: 'Duração: ${filme.duracao}'),
                  const SizedBox(height: 8),
                  _Nota(nota: filme.nota),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Poster extends StatelessWidget {
  const _Poster({required this.url, required this.titulo});

  final String url;
  final String titulo;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return _semImagem();
    return Image.network(
      url,
      fit: BoxFit.cover,
      loadingBuilder: (context, filho, progresso) => progresso == null
          ? filho
          : const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      errorBuilder: (context, erro, pilha) => _semImagem(),
    );
  }

  Widget _semImagem() => Container(
        color: const Color(0xFF2A0A0C),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.movie, size: 36, color: Cores.textoSuave),
            const SizedBox(height: 6),
            Text(titulo, textAlign: TextAlign.center, maxLines: 3, style: const TextStyle(fontSize: 12)),
          ],
        ),
      );
}

class _Info extends StatelessWidget {
  const _Info({required this.icone, required this.texto});

  final IconData icone;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icone, size: 15, color: Cores.textoSuave),
          const SizedBox(width: 6),
          Flexible(child: Text(texto, style: const TextStyle(color: Cores.textoSuave))),
        ],
      ),
    );
  }
}

class _Nota extends StatelessWidget {
  const _Nota({required this.nota});

  final double nota;

  @override
  Widget build(BuildContext context) {
    final estrelasCheias = nota.round().clamp(0, 5);
    return Row(
      children: [
        for (var i = 0; i < 5; i++)
          Icon(i < estrelasCheias ? Icons.star : Icons.star_border, size: 18, color: Cores.estrela),
        const SizedBox(width: 6),
        Text(nota.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
