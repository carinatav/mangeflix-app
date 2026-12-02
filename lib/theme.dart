import 'package:flutter/material.dart';

/// Paleta e estilos padronizados do MangeFlix.
class Cores {
  static const fundo = Color(0xFF0B0B0F);
  static const superficie = Color(0xFF16161D);
  static const borda = Color(0xFF2A2A35);
  static const campo = Color(0xFF0F0F14);
  static const texto = Color(0xFFF5F5F7);
  static const textoSuave = Color(0xFFA1A1B0);
  static const primaria = Color(0xFFE50914);
  static const primariaClara = Color(0xFFFF4D57);
  static const sucesso = Color(0xFF2ECC71);
  static const estrela = Color(0xFFFFC107);
}

ThemeData temaMangeFlix() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: Cores.fundo,
    colorScheme: const ColorScheme.dark(
      primary: Cores.primaria,
      secondary: Cores.primariaClara,
      surface: Cores.superficie,
      error: Cores.primariaClara,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Cores.primaria,
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0x99E50914),
        disabledForegroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
  );
}

OutlineInputBorder _borda(Color cor, [double largura = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: cor, width: largura),
    );

/// Decoração padrão dos campos de formulário.
InputDecoration decoracaoCampo(String rotulo, IconData icone, {Widget? sufixo}) {
  return InputDecoration(
    labelText: rotulo,
    labelStyle: const TextStyle(color: Cores.textoSuave),
    prefixIcon: Icon(icone, color: Cores.textoSuave),
    suffixIcon: sufixo,
    filled: true,
    fillColor: Cores.campo,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: _borda(Cores.borda),
    enabledBorder: _borda(Cores.borda),
    focusedBorder: _borda(Cores.primaria, 2),
    errorBorder: _borda(Cores.primariaClara),
    focusedErrorBorder: _borda(Cores.primariaClara, 2),
  );
}
