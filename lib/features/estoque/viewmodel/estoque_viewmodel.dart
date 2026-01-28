import 'package:flutter/material.dart';
import 'package:controle_estoque/features/estoque/model/produto.dart';
import 'package:controle_estoque/shared/services/produto_servico.dart';

class EstoqueViewModel extends ChangeNotifier {
  final ProdutoServico _produtoServico = ProdutoServico();

  List<Produto> _produtos = [];
  bool _carregando = false;
  String? _erro;

  List<Produto> get produtos => _produtos;
  bool get carregando => _carregando;
  String? get erro => _erro;
  bool get temErro => _erro != null;

  List<Map<String, dynamic>> get produtosParaTabela {
    return _produtos.map((produto) => produto.toMap()).toList();
  }

  Future<void> carregarProdutos() async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    try {
      _produtos = await _produtoServico.buscarTodos();
    } catch (e) {
      _erro = 'Erro ao carregar produtos: $e';
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  void observarProdutos() {
    _carregando = true;
    notifyListeners();

    _produtoServico.observarProdutos().listen(
      (produtos) {
        _produtos = produtos;
        _carregando = false;
        _erro = null;
        notifyListeners();
      },
      onError: (e) {
        _erro = 'Erro ao observar produtos: $e';
        _carregando = false;
        notifyListeners();
      },
    );
  }

  Produto? buscarPorId(String id) {
    try {
      return _produtos.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> criarProduto(Map<String, dynamic> dados) async {
    final agora = DateTime.now();

    final produto = Produto(
      id: '',
      codigo: dados['codigo'] ?? '',
      nome: dados['nome'] ?? '',
      descricao: dados['descricao'] ?? '',
      categoria: dados['categoria'] ?? '',
      unidade: dados['unidade'] ?? '',
      precoCusto: dados['precoCusto'] ?? 0.0,
      precoVenda: dados['precoVenda'] ?? 0.0,
      estoqueAtual: dados['estoqueAtual'] ?? 0,
      estoqueMinimo: dados['estoqueMinimo'] ?? 0,
      estoqueMaximo: dados['estoqueMaximo'] ?? 0,
      ativo: dados['ativo'] ?? true,
      imagemUrl: dados['imagemUrl'] ?? '',
      criadoEm: agora,
      criadoPor: 'usuario',
      atualizadoEm: agora,
      atualizadoPor: 'usuario',
    );

    await _produtoServico.criar(produto);
    await carregarProdutos();
  }

  Future<void> atualizarProduto(String id, Map<String, dynamic> dados) async {
    final produtoExistente = buscarPorId(id);
    if (produtoExistente == null) return;

    final produtoAtualizado = Produto(
      id: id,
      codigo: dados['codigo'] ?? produtoExistente.codigo,
      nome: dados['nome'] ?? produtoExistente.nome,
      descricao: dados['descricao'] ?? produtoExistente.descricao,
      categoria: dados['categoria'] ?? produtoExistente.categoria,
      unidade: dados['unidade'] ?? produtoExistente.unidade,
      precoCusto: dados['precoCusto'] ?? produtoExistente.precoCusto,
      precoVenda: dados['precoVenda'] ?? produtoExistente.precoVenda,
      estoqueAtual: dados['estoqueAtual'] ?? produtoExistente.estoqueAtual,
      estoqueMinimo: dados['estoqueMinimo'] ?? produtoExistente.estoqueMinimo,
      estoqueMaximo: dados['estoqueMaximo'] ?? produtoExistente.estoqueMaximo,
      ativo: dados['ativo'] ?? produtoExistente.ativo,
      imagemUrl: dados['imagemUrl'] ?? produtoExistente.imagemUrl,
      criadoEm: produtoExistente.criadoEm,
      criadoPor: produtoExistente.criadoPor,
      atualizadoEm: DateTime.now(),
      atualizadoPor: 'usuario',
    );

    await _produtoServico.atualizar(produtoAtualizado);
    await carregarProdutos();
  }

  Future<void> excluirProduto(String id) async {
    await _produtoServico.excluir(id);
    await carregarProdutos();
  }

  void limparErro() {
    _erro = null;
    notifyListeners();
  }
}