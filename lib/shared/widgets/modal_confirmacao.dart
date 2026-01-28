import 'package:flutter/material.dart';
import 'package:controle_estoque/shared/widgets/botao_primario.dart';

class ModalConfirmacao extends StatelessWidget {
  final String titulo;
  final String mensagem;
  final String textoBotaoConfirmar;
  final String textoBotaoCancelar;
  final VoidCallback? aoConfirmar;
  final VoidCallback? aoCancelar;
  final bool carregando;
  final Color? corBotaoConfirmar;

  const ModalConfirmacao({
    super.key,
    required this.titulo,
    required this.mensagem,
    this.textoBotaoConfirmar = 'Confirmar',
    this.textoBotaoCancelar = 'Cancelar',
    this.aoConfirmar,
    this.aoCancelar,
    this.carregando = false,
    this.corBotaoConfirmar,
  });

  static Future<bool?> mostrar({
    required BuildContext context,
    required String titulo,
    required String mensagem,
    String textoBotaoConfirmar = 'Confirmar',
    String textoBotaoCancelar = 'Cancelar',
    Color? corBotaoConfirmar,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => ModalConfirmacao(
        titulo: titulo,
        mensagem: mensagem,
        textoBotaoConfirmar: textoBotaoConfirmar,
        textoBotaoCancelar: textoBotaoCancelar,
        corBotaoConfirmar: corBotaoConfirmar,
        aoConfirmar: () => Navigator.of(context).pop(true),
        aoCancelar: () => Navigator.of(context).pop(false),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              mensagem,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF7F8C8D),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: carregando ? null : aoCancelar,
                  child: Text(
                    textoBotaoCancelar,
                    style: const TextStyle(
                      color: Color(0xFF7F8C8D),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                BotaoPrimario(
                  rotulo: textoBotaoConfirmar,
                  aoClicar: aoConfirmar,
                  carregando: carregando,
                  corFundo: corBotaoConfirmar ?? const Color(0xFFE74C3C),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}