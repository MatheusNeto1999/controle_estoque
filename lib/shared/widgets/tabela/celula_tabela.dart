import 'package:flutter/material.dart';
import 'package:controle_estoque/shared/models/configuracao_coluna_tabela.dart';
import 'package:controle_estoque/shared/models/enums/tipo_coluna.dart';
import 'package:controle_estoque/shared/models/enums/alinhamento_coluna.dart';

class CelulaTabela extends StatelessWidget {
  final ConfiguracaoColuna coluna;
  final dynamic valor;
  final Map<String, dynamic> linha;
  final bool ehParImpar;
  final Function(Map<String, dynamic>)? aoEditar;
  final Function(Map<String, dynamic>)? aoExcluir;

  const CelulaTabela({
    super.key,
    required this.coluna,
    required this.valor,
    required this.linha,
    this.ehParImpar = false,
    this.aoEditar,
    this.aoExcluir,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: ehParImpar ? Colors.grey.shade50 : Colors.transparent,
      ),
      alignment: _obterAlinhamento(coluna.alinhamento),
      child: _construirConteudoCelula(),
    );
  }

  Widget _construirConteudoCelula() {
    if (coluna.construirCelula != null) {
      return coluna.construirCelula!(valor, linha);
    }

    final textoFormatado = _formatarTexto(valor);

    switch (coluna.tipo) {
      case TipoColuna.numero:
        return Text(
          textoFormatado,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF2C3E50),
          ),
          textAlign: coluna.alinhamento.textAlign,
          overflow: TextOverflow.ellipsis,
        );
      case TipoColuna.data:
        return Text(
          textoFormatado,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF7F8C8D),
          ),
          textAlign: coluna.alinhamento.textAlign,
          overflow: TextOverflow.ellipsis,
        );
      case TipoColuna.acoes:
        return Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, size: 18, color: Color(0xFF3498DB)),
              onPressed: aoEditar != null ? () => aoEditar!(linha) : null,
              tooltip: 'Editar',
              padding: const EdgeInsets.all(4),
              constraints: const BoxConstraints(
                minWidth: 32,
                minHeight: 32,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete, size: 18, color: Color(0xFFE74C3C)),
              onPressed: aoExcluir != null ? () => aoExcluir!(linha) : null,
              tooltip: 'Excluir',
              padding: const EdgeInsets.all(4),
              constraints: const BoxConstraints(
                minWidth: 32,
                minHeight: 32,
              ),
            ),
          ],
        );
      case TipoColuna.texto:
      case TipoColuna.personalizada:
      default:
        return Text(
          textoFormatado,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF2C3E50),
          ),
          textAlign: coluna.alinhamento.textAlign,
          overflow: TextOverflow.ellipsis,
        );
    }
  }

  String _formatarTexto(dynamic valor) {
    if (coluna.formatarTexto != null) {
      return coluna.formatarTexto!(valor);
    }
    
    if (valor == null) return '';
    return valor.toString();
  }

  Alignment _obterAlinhamento(AlinhamentoColuna alinhamento) {
    switch (alinhamento) {
      case AlinhamentoColuna.esquerda:
        return Alignment.centerLeft;
      case AlinhamentoColuna.centro:
        return Alignment.center;
      case AlinhamentoColuna.direita:
        return Alignment.centerRight;
    }
  }
}