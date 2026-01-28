import 'package:flutter/material.dart';

class PaginacaoTabela extends StatelessWidget {
  final int paginaAtual;
  final int totalPaginas;
  final int totalItens;
  final int itensPorPagina;
  final Function(int) aoMudarPagina;
  final List<int> opcoesTamanhoPagina;
  final Function(int?)? aoMudarTamanhoPagina;

  const PaginacaoTabela({
    super.key,
    required this.paginaAtual,
    required this.totalPaginas,
    required this.totalItens,
    required this.itensPorPagina,
    required this.aoMudarPagina,
    this.opcoesTamanhoPagina = const [5, 10, 25, 50],
    this.aoMudarTamanhoPagina,
  });

  @override
  Widget build(BuildContext context) {
    final inicioItem = (paginaAtual - 1) * itensPorPagina + 1;
    final fimItem = (paginaAtual * itensPorPagina).clamp(0, totalItens);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Color(0xFFE0E0E0)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _InfoPaginacao(
            inicio: inicioItem,
            fim: fimItem,
            total: totalItens,
          ),
          Row(
            children: [
              if (aoMudarTamanhoPagina != null) ...[
                _SeletorTamanhoPagina(
                  itensPorPagina: itensPorPagina,
                  opcoes: opcoesTamanhoPagina,
                  aoMudar: aoMudarTamanhoPagina!,
                ),
                const SizedBox(width: 24),
              ],
              _ControlesPaginacao(
                paginaAtual: paginaAtual,
                totalPaginas: totalPaginas,
                aoMudarPagina: aoMudarPagina,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoPaginacao extends StatelessWidget {
  final int inicio;
  final int fim;
  final int total;

  const _InfoPaginacao({
    required this.inicio,
    required this.fim,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      'Mostrando $inicio-$fim de $total itens',
      style: const TextStyle(
        fontSize: 14,
        color: Color(0xFF7F8C8D),
      ),
    );
  }
}

class _SeletorTamanhoPagina extends StatelessWidget {
  final int itensPorPagina;
  final List<int> opcoes;
  final Function(int?) aoMudar;

  const _SeletorTamanhoPagina({
    required this.itensPorPagina,
    required this.opcoes,
    required this.aoMudar,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text(
          'Itens por página:',
          style: TextStyle(
            fontSize: 14,
            color: Color(0xFF7F8C8D),
          ),
        ),
        const SizedBox(width: 8),
        DropdownButton<int>(
          value: itensPorPagina,
          onChanged: (valor) => aoMudar(valor),
          underline: const SizedBox.shrink(),
          items: opcoes.map((tamanho) {
            return DropdownMenuItem<int>(
              value: tamanho,
              child: Text(
                '$tamanho',
                style: const TextStyle(fontSize: 14),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _ControlesPaginacao extends StatelessWidget {
  final int paginaAtual;
  final int totalPaginas;
  final Function(int) aoMudarPagina;

  const _ControlesPaginacao({
    required this.paginaAtual,
    required this.totalPaginas,
    required this.aoMudarPagina,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _BotaoNavegacao(
          icone: Icons.first_page,
          tooltip: 'Primeira página',
          habilitado: paginaAtual > 1,
          aoClicar: () => aoMudarPagina(1),
        ),
        _BotaoNavegacao(
          icone: Icons.chevron_left,
          tooltip: 'Página anterior',
          habilitado: paginaAtual > 1,
          aoClicar: () => aoMudarPagina(paginaAtual - 1),
        ),
        _IndicadorPagina(
          paginaAtual: paginaAtual,
          totalPaginas: totalPaginas,
        ),
        _BotaoNavegacao(
          icone: Icons.chevron_right,
          tooltip: 'Próxima página',
          habilitado: paginaAtual < totalPaginas,
          aoClicar: () => aoMudarPagina(paginaAtual + 1),
        ),
        _BotaoNavegacao(
          icone: Icons.last_page,
          tooltip: 'Última página',
          habilitado: paginaAtual < totalPaginas,
          aoClicar: () => aoMudarPagina(totalPaginas),
        ),
      ],
    );
  }
}

class _BotaoNavegacao extends StatelessWidget {
  final IconData icone;
  final String tooltip;
  final bool habilitado;
  final VoidCallback aoClicar;

  const _BotaoNavegacao({
    required this.icone,
    required this.tooltip,
    required this.habilitado,
    required this.aoClicar,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: habilitado ? aoClicar : null,
      icon: Icon(icone),
      tooltip: tooltip,
    );
  }
}

class _IndicadorPagina extends StatelessWidget {
  final int paginaAtual;
  final int totalPaginas;

  const _IndicadorPagina({
    required this.paginaAtual,
    required this.totalPaginas,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Text(
        '$paginaAtual de $totalPaginas',
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}