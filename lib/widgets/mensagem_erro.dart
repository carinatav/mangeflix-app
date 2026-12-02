import 'package:flutter/material.dart';

import '../theme.dart';

/// Caixa de mensagem (erro ou sucesso) exibida nas telas.
class MensagemCaixa extends StatelessWidget {
  const MensagemCaixa({super.key, required this.texto, this.sucesso = false});

  final String texto;
  final bool sucesso;

  @override
  Widget build(BuildContext context) {
    final cor = sucesso ? Cores.sucesso : Cores.primariaClara;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: sucesso ? const Color(0x262ECC71) : const Color(0x26E50914),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cor),
      ),
      child: Row(
        children: [
          Icon(sucesso ? Icons.check_circle : Icons.error_outline, color: cor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(texto, style: TextStyle(color: cor, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
