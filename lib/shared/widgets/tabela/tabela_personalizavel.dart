import 'package:flutter/material.dart';
import 'package:controle_estoque/shared/models/configuracao_coluna_tabela.dart';
import 'package:controle_estoque/shared/widgets/tabela/cabecalho_tabela.dart';
import 'package:controle_estoque/shared/widgets/tabela/celula_tabela.dart';
import 'package:controle_estoque/shared/widgets/tabela/paginacao_tabela.dart';

class TabelaPersonalizavel extends StatefulWidget {
  final List<ConfiguracaoColuna> colunas;
  final List<Map<String, dynamic>> dados;
  final bool paginacaoHabilitada;
  final int itensPorPaginaInicial;
  final List<int> opcoesTamanhoPagina;
  final double? alturaTabela;
  final bool mostrarZebra;
  final Widget? widgetVazio;
  final String? mensagemVazia;
  final Function(Map<String, dynamic>)? aoEditar;
  final Function(Map<String, dynamic>)? aoExcluir;

  const TabelaPersonalizavel({
    super.key,
    required this.colunas,
    required this.dados,
    this.paginacaoHabilitada = true,
    this.itensPorPaginaInicial = 10,
    this.opcoesTamanhoPagina = const [5, 10, 25, 50],
    this.alturaTabela,
    this.mostrarZebra = true,
    this.widgetVazio,
    this.mensagemVazia = 'Nenhum dado encontrado',
    this.aoEditar,
    this.aoExcluir,
  });

  @override
  State<TabelaPersonalizavel> createState() => _TabelaPersonalizavelState();
}

class _TabelaPersonalizavelState extends State<TabelaPersonalizavel> {
  late int _paginaAtual;
  late int _itensPorPagina;
  List<Map<String, dynamic>> _dadosPaginados = [];

  @override
  void initState() {
    super.initState();
    _paginaAtual = 1;
    _itensPorPagina = widget.itensPorPaginaInicial;
    _atualizarDadosPaginados();
  }

  @override
  void didUpdateWidget(TabelaPersonalizavel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dados != widget.dados) {
      _atualizarDadosPaginados();
    }
  }

  void _atualizarDadosPaginados() {
    if (!widget.paginacaoHabilitada) {
      _dadosPaginados = widget.dados;
      return;
    }

    final inicio = (_paginaAtual - 1) * _itensPorPagina;
    final fim = inicio + _itensPorPagina;

    _dadosPaginados = widget.dados.sublist(
      inicio,
      fim > widget.dados.length ? widget.dados.length : fim,
    );
  }

  void _mudarPagina(int novaPagina) {
    setState(() {
      _paginaAtual = novaPagina;
      _atualizarDadosPaginados();
    });
  }

  void _mudarTamanhoPagina(int? novoTamanho) {
    if (novoTamanho == null) return;
    setState(() {
      _itensPorPagina = novoTamanho;
      _paginaAtual = 1;
      _atualizarDadosPaginados();
    });
  }

  int get _totalPaginas {
    if (!widget.paginacaoHabilitada || widget.dados.isEmpty) return 1;
    return (widget.dados.length / _itensPorPagina).ceil();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final ehMobile = constraints.maxWidth < 768;

        if (ehMobile) {
          return _TabelaMobile(
            dados: widget.dados,
            dadosPaginados: _dadosPaginados,
            colunas: widget.colunas,
            paginacaoHabilitada: widget.paginacaoHabilitada,
            paginaAtual: _paginaAtual,
            totalPaginas: _totalPaginas,
            itensPorPagina: _itensPorPagina,
            opcoesTamanhoPagina: widget.opcoesTamanhoPagina,
            aoMudarPagina: _mudarPagina,
            aoMudarTamanhoPagina: _mudarTamanhoPagina,
            aoEditar: widget.aoEditar,
            aoExcluir: widget.aoExcluir,
            widgetVazio: widget.widgetVazio,
            mensagemVazia: widget.mensagemVazia,
          );
        }

        return _TabelaDesktop(
          dados: widget.dados,
          dadosPaginados: _dadosPaginados,
          colunas: widget.colunas,
          mostrarZebra: widget.mostrarZebra,
          paginacaoHabilitada: widget.paginacaoHabilitada,
          paginaAtual: _paginaAtual,
          totalPaginas: _totalPaginas,
          itensPorPagina: _itensPorPagina,
          opcoesTamanhoPagina: widget.opcoesTamanhoPagina,
          aoMudarPagina: _mudarPagina,
          aoMudarTamanhoPagina: _mudarTamanhoPagina,
          aoEditar: widget.aoEditar,
          aoExcluir: widget.aoExcluir,
          widgetVazio: widget.widgetVazio,
          mensagemVazia: widget.mensagemVazia,
        );
      },
    );
  }
}

class _TabelaDesktop extends StatelessWidget {
  final List<Map<String, dynamic>> dados;
  final List<Map<String, dynamic>> dadosPaginados;
  final List<ConfiguracaoColuna> colunas;
  final bool mostrarZebra;
  final bool paginacaoHabilitada;
  final int paginaAtual;
  final int totalPaginas;
  final int itensPorPagina;
  final List<int> opcoesTamanhoPagina;
  final Function(int) aoMudarPagina;
  final Function(int?) aoMudarTamanhoPagina;
  final Function(Map<String, dynamic>)? aoEditar;
  final Function(Map<String, dynamic>)? aoExcluir;
  final Widget? widgetVazio;
  final String? mensagemVazia;

  const _TabelaDesktop({
    required this.dados,
    required this.dadosPaginados,
    required this.colunas,
    required this.mostrarZebra,
    required this.paginacaoHabilitada,
    required this.paginaAtual,
    required this.totalPaginas,
    required this.itensPorPagina,
    required this.opcoesTamanhoPagina,
    required this.aoMudarPagina,
    required this.aoMudarTamanhoPagina,
    this.aoEditar,
    this.aoExcluir,
    this.widgetVazio,
    this.mensagemVazia,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CabecalhoTabela(colunas: colunas),
          dados.isEmpty
              ? _EstadoVazio(
                  widgetPersonalizado: widgetVazio,
                  mensagem: mensagemVazia,
                )
              : _CorpoTabela(
                  dadosPaginados: dadosPaginados,
                  colunas: colunas,
                  mostrarZebra: mostrarZebra,
                  aoEditar: aoEditar,
                  aoExcluir: aoExcluir,
                ),
          if (paginacaoHabilitada && dados.isNotEmpty)
            PaginacaoTabela(
              paginaAtual: paginaAtual,
              totalPaginas: totalPaginas,
              totalItens: dados.length,
              itensPorPagina: itensPorPagina,
              aoMudarPagina: aoMudarPagina,
              opcoesTamanhoPagina: opcoesTamanhoPagina,
              aoMudarTamanhoPagina: aoMudarTamanhoPagina,
            ),
        ],
      ),
    );
  }
}

class _TabelaMobile extends StatelessWidget {
  final List<Map<String, dynamic>> dados;
  final List<Map<String, dynamic>> dadosPaginados;
  final List<ConfiguracaoColuna> colunas;
  final bool paginacaoHabilitada;
  final int paginaAtual;
  final int totalPaginas;
  final int itensPorPagina;
  final List<int> opcoesTamanhoPagina;
  final Function(int) aoMudarPagina;
  final Function(int?) aoMudarTamanhoPagina;
  final Function(Map<String, dynamic>)? aoEditar;
  final Function(Map<String, dynamic>)? aoExcluir;
  final Widget? widgetVazio;
  final String? mensagemVazia;

  const _TabelaMobile({
    required this.dados,
    required this.dadosPaginados,
    required this.colunas,
    required this.paginacaoHabilitada,
    required this.paginaAtual,
    required this.totalPaginas,
    required this.itensPorPagina,
    required this.opcoesTamanhoPagina,
    required this.aoMudarPagina,
    required this.aoMudarTamanhoPagina,
    this.aoEditar,
    this.aoExcluir,
    this.widgetVazio,
    this.mensagemVazia,
  });

  @override
  Widget build(BuildContext context) {
    if (dados.isEmpty) {
      return _EstadoVazio(
        widgetPersonalizado: widgetVazio,
        mensagem: mensagemVazia,
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: dadosPaginados.length,
            itemBuilder: (context, index) {
              final linha = dadosPaginados[index];
              return _CartaoMobile(
                linha: linha,
                colunas: colunas,
                aoEditar: aoEditar,
                aoExcluir: aoExcluir,
              );
            },
          ),
        ),
        if (paginacaoHabilitada && dados.isNotEmpty)
          PaginacaoTabela(
            paginaAtual: paginaAtual,
            totalPaginas: totalPaginas,
            totalItens: dados.length,
            itensPorPagina: itensPorPagina,
            aoMudarPagina: aoMudarPagina,
            opcoesTamanhoPagina: opcoesTamanhoPagina,
            aoMudarTamanhoPagina: aoMudarTamanhoPagina,
          ),
      ],
    );
  }
}

class _CorpoTabela extends StatelessWidget {
  final List<Map<String, dynamic>> dadosPaginados;
  final List<ConfiguracaoColuna> colunas;
  final bool mostrarZebra;
  final Function(Map<String, dynamic>)? aoEditar;
  final Function(Map<String, dynamic>)? aoExcluir;

  const _CorpoTabela({
    required this.dadosPaginados,
    required this.colunas,
    required this.mostrarZebra,
    this.aoEditar,
    this.aoExcluir,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: dadosPaginados.asMap().entries.map((entry) {
        final index = entry.key;
        final linha = entry.value;
        final ehImpar = index % 2 == 1;

        return _LinhaTabela(
          linha: linha,
          colunas: colunas,
          corFundo: mostrarZebra && ehImpar ? Colors.grey.shade50 : Colors.white,
          aoEditar: aoEditar,
          aoExcluir: aoExcluir,
        );
      }).toList(),
    );
  }
}

class _LinhaTabela extends StatelessWidget {
  final Map<String, dynamic> linha;
  final List<ConfiguracaoColuna> colunas;
  final Color corFundo;
  final Function(Map<String, dynamic>)? aoEditar;
  final Function(Map<String, dynamic>)? aoExcluir;

  const _LinhaTabela({
    required this.linha,
    required this.colunas,
    required this.corFundo,
    this.aoEditar,
    this.aoExcluir,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: corFundo,
        border: const Border(
          bottom: BorderSide(color: Color(0xFFF0F0F0), width: 0.5),
        ),
      ),
      child: Row(
        children: colunas.where((coluna) => coluna.visivel).map((coluna) {
          return Expanded(
            flex: coluna.largura?.round() ?? 1,
            child: CelulaTabela(
              coluna: coluna,
              valor: linha[coluna.chave],
              linha: linha,
              ehParImpar: false,
              aoEditar: aoEditar,
              aoExcluir: aoExcluir,
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _CartaoMobile extends StatelessWidget {
  final Map<String, dynamic> linha;
  final List<ConfiguracaoColuna> colunas;
  final Function(Map<String, dynamic>)? aoEditar;
  final Function(Map<String, dynamic>)? aoExcluir;

  const _CartaoMobile({
    required this.linha,
    required this.colunas,
    this.aoEditar,
    this.aoExcluir,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: colunas.where((coluna) => coluna.visivel).map((coluna) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    '${coluna.titulo}:',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: CelulaTabela(
                    coluna: coluna,
                    valor: linha[coluna.chave],
                    linha: linha,
                    aoEditar: aoEditar,
                    aoExcluir: aoExcluir,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _EstadoVazio extends StatelessWidget {
  final Widget? widgetPersonalizado;
  final String? mensagem;

  const _EstadoVazio({
    this.widgetPersonalizado,
    this.mensagem,
  });

  @override
  Widget build(BuildContext context) {
    if (widgetPersonalizado != null) {
      return widgetPersonalizado!;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              mensagem ?? 'Nenhum dado encontrado',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}