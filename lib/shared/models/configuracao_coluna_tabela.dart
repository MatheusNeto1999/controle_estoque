import 'package:flutter/material.dart';
import 'package:controle_estoque/shared/models/enums/tipo_coluna.dart';
import 'package:controle_estoque/shared/models/enums/alinhamento_coluna.dart';

class ConfiguracaoColuna {
  final String chave;
  final String titulo;
  final double? largura;
  final double larguraMinima;
  final bool redimensionavel;
  final bool visivel;
  final TipoColuna tipo;
  final AlinhamentoColuna alinhamento;
  final Widget Function(dynamic valor, Map<String, dynamic> linha)? construirCelula;
  final String Function(dynamic valor)? formatarTexto;

  const ConfiguracaoColuna({
    required this.chave,
    required this.titulo,
    this.largura,
    this.larguraMinima = 80,
    this.redimensionavel = true,
    this.visivel = true,
    this.tipo = TipoColuna.texto,
    this.alinhamento = AlinhamentoColuna.esquerda,
    this.construirCelula,
    this.formatarTexto,
  });

  ConfiguracaoColuna copiarCom({
    String? chave,
    String? titulo,
    double? largura,
    double? larguraMinima,
    bool? redimensionavel,
    bool? visivel,
    TipoColuna? tipo,
    AlinhamentoColuna? alinhamento,
    Widget Function(dynamic valor, Map<String, dynamic> linha)? construirCelula,
    String Function(dynamic valor)? formatarTexto,
  }) {
    return ConfiguracaoColuna(
      chave: chave ?? this.chave,
      titulo: titulo ?? this.titulo,
      largura: largura ?? this.largura,
      larguraMinima: larguraMinima ?? this.larguraMinima,
      redimensionavel: redimensionavel ?? this.redimensionavel,
      visivel: visivel ?? this.visivel,
      tipo: tipo ?? this.tipo,
      alinhamento: alinhamento ?? this.alinhamento,
      construirCelula: construirCelula ?? this.construirCelula,
      formatarTexto: formatarTexto ?? this.formatarTexto,
    );
  }
}