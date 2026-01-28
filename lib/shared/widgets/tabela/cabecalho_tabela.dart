import 'package:flutter/material.dart';
import 'package:controle_estoque/shared/models/configuracao_coluna_tabela.dart';
import 'package:controle_estoque/shared/models/enums/alinhamento_coluna.dart';

class CabecalhoTabela extends StatelessWidget {
  final List<ConfiguracaoColuna> colunas;
  final double? altura;

  const CabecalhoTabela({
    super.key,
    required this.colunas,
    this.altura = 48,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: altura,
      decoration: const BoxDecoration(
        color: Color(0xFFF8F9FA),
        border: Border(
          bottom: BorderSide(color: Color(0xFFE0E0E0), width: 1),
        ),
      ),
      child: Row(
        children: colunas.where((coluna) => coluna.visivel).map((coluna) {
          return Expanded(
            flex: coluna.largura?.round() ?? 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              alignment: _obterAlinhamento(coluna.alinhamento),
              child: Text(
                coluna.titulo,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Color(0xFF2C3E50),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          );
        }).toList(),
      ),
    );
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