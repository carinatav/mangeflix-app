import 'package:flutter/material.dart';

import '../theme.dart';

class LogoMangeFlix extends StatelessWidget {
  const LogoMangeFlix({super.key, this.tamanho = 36});

  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final estilo = TextStyle(fontSize: tamanho, fontWeight: FontWeight.w900, letterSpacing: 2);
    return Text.rich(
      TextSpan(children: [
        TextSpan(text: 'MANGE', style: estilo.copyWith(color: Cores.texto)),
        TextSpan(text: 'FLIX', style: estilo.copyWith(color: Cores.primaria)),
      ]),
      textAlign: TextAlign.center,
    );
  }
}
