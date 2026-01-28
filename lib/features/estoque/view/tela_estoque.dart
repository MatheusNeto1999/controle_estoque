import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:controle_estoque/shared/widgets/pagina_base.dart';
import 'package:controle_estoque/shared/widgets/tabela/tabela_personalizavel.dart';
import 'package:controle_estoque/shared/widgets/botao_primario.dart';
import 'package:controle_estoque/shared/widgets/modal_confirmacao.dart';
import 'package:controle_estoque/shared/models/configuracao_coluna_tabela.dart';
import 'package:controle_estoque/shared/models/enums/tipo_coluna.dart';
import 'package:controle_estoque/shared/models/enums/alinhamento_coluna.dart';
import 'package:controle_estoque/features/estoque/viewmodel/estoque_viewmodel.dart';
import 'package:controle_estoque/features/estoque/view/modal_produto.dart';

class TelaEstoque extends StatefulWidget {
  const TelaEstoque({super.key});

  @override
  State<TelaEstoque> createState() => _TelaEstoqueState();
}

class _TelaEstoqueState extends State<TelaEstoque> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EstoqueViewModel>().carregarProdutos();
    });
  }

  List<ConfiguracaoColuna> get _colunas => [
    const ConfiguracaoColuna(
      chave: 'codigo',
      titulo: 'Código',
      largura: 100,
      tipo: TipoColuna.texto,
    ),
    const ConfiguracaoColuna(
      chave: 'nome',
      titulo: 'Nome do Produto',
      largura: 200,
      tipo: TipoColuna.texto,
    ),
    const ConfiguracaoColuna(
      chave: 'categoria',
      titulo: 'Categoria',
      largura: 150,
      tipo: TipoColuna.texto,
    ),
    const ConfiguracaoColuna(
      chave: 'estoqueAtual',
      titulo: 'Quantidade',
      largura: 100,
      tipo: TipoColuna.numero,
      alinhamento: AlinhamentoColuna.centro,
    ),
    ConfiguracaoColuna(
      chave: 'precoVenda',
      titulo: 'Preço (R\$)',
      largura: 120,
      tipo: TipoColuna.numero,
      alinhamento: AlinhamentoColuna.direita,
      formatarTexto: _formatarPreco,
    ),
    const ConfiguracaoColuna(
      chave: 'acoes',
      titulo: 'Ações',
      largura: 120,
      tipo: TipoColuna.acoes,
      alinhamento: AlinhamentoColuna.centro,
    ),
  ];

  static String _formatarPreco(dynamic valor) {
    if (valor == null) return 'R\$ 0,00';
    final preco = double.tryParse(valor.toString()) ?? 0.0;
    return 'R\$ ${preco.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  void _abrirModalNovoProduto() {
    final viewModel = context.read<EstoqueViewModel>();

    ModalProduto.mostrar(
      context: context,
      aoSalvar: (dados) async {
        await viewModel.criarProduto(dados);
      },
    );
  }

  void _abrirModalEditarProduto(Map<String, dynamic> linha) {
    final viewModel = context.read<EstoqueViewModel>();
    final produto = viewModel.buscarPorId(linha['id']);

    if (produto == null) return;

    ModalProduto.mostrar(
      context: context,
      produto: produto,
      aoSalvar: (dados) async {
        await viewModel.atualizarProduto(produto.id, dados);
      },
    );
  }

  void _confirmarExclusao(Map<String, dynamic> linha) async {
    final viewModel = context.read<EstoqueViewModel>();
    final nome = linha['nome'] ?? 'este produto';

    final confirmado = await ModalConfirmacao.mostrar(
      context: context,
      titulo: 'Excluir Produto',
      mensagem: 'Tem certeza que deseja excluir "$nome"? Esta ação não pode ser desfeita.',
      textoBotaoConfirmar: 'Excluir',
      textoBotaoCancelar: 'Cancelar',
    );

    if (confirmado == true) {
      await viewModel.excluirProduto(linha['id']);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PaginaBase(
      titulo: 'Estoque',
      conteudo: Consumer<EstoqueViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.carregando) {
            return const _EstadoCarregando();
          }

          if (viewModel.temErro) {
            return _EstadoErro(
              mensagem: viewModel.erro!,
              aoTentarNovamente: viewModel.carregarProdutos,
            );
          }

          return _ConteudoEstoque(
            colunas: _colunas,
            dados: viewModel.produtosParaTabela,
            aoAdicionarProduto: _abrirModalNovoProduto,
            aoEditarProduto: _abrirModalEditarProduto,
            aoExcluirProduto: _confirmarExclusao,
          );
        },
      ),
    );
  }
}

class _EstadoCarregando extends StatelessWidget {
  const _EstadoCarregando();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }
}

class _EstadoErro extends StatelessWidget {
  final String mensagem;
  final VoidCallback aoTentarNovamente;

  const _EstadoErro({
    required this.mensagem,
    required this.aoTentarNovamente,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            mensagem,
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF7F8C8D),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: aoTentarNovamente,
            child: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }
}

class _ConteudoEstoque extends StatelessWidget {
  final List<ConfiguracaoColuna> colunas;
  final List<Map<String, dynamic>> dados;
  final VoidCallback aoAdicionarProduto;
  final Function(Map<String, dynamic>) aoEditarProduto;
  final Function(Map<String, dynamic>) aoExcluirProduto;

  const _ConteudoEstoque({
    required this.colunas,
    required this.dados,
    required this.aoAdicionarProduto,
    required this.aoEditarProduto,
    required this.aoExcluirProduto,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _BarraAcoes(aoAdicionarProduto: aoAdicionarProduto),
        const SizedBox(height: 16),
        TabelaPersonalizavel(
          colunas: colunas,
          dados: dados,
          paginacaoHabilitada: true,
          itensPorPaginaInicial: 10,
          opcoesTamanhoPagina: const [10, 25, 50],
          mostrarZebra: true,
          mensagemVazia: 'Nenhum produto cadastrado',
          aoEditar: aoEditarProduto,
          aoExcluir: aoExcluirProduto,
        ),
      ],
    );
  }
}

class _BarraAcoes extends StatelessWidget {
  final VoidCallback aoAdicionarProduto;

  const _BarraAcoes({required this.aoAdicionarProduto});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        BotaoPrimario(
          rotulo: 'Produto',
          icone: Icons.add,
          aoClicar: aoAdicionarProduto,
        ),
      ],
    );
  }
}