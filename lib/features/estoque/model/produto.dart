import 'package:cloud_firestore/cloud_firestore.dart';

class Produto {
  final String id;
  final bool ativo;
  final DateTime atualizadoEm;
  final String atualizadoPor;
  final String categoria;
  final String codigo;
  final DateTime criadoEm;
  final String criadoPor;
  final String descricao;
  final int estoqueAtual;
  final int estoqueMaximo;
  final int estoqueMinimo;
  final String imagemUrl;
  final String nome;
  final double precoCusto;
  final double precoVenda;
  final String unidade;

  const Produto({
    required this.id,
    required this.ativo,
    required this.atualizadoEm,
    required this.atualizadoPor,
    required this.categoria,
    required this.codigo,
    required this.criadoEm,
    required this.criadoPor,
    required this.descricao,
    required this.estoqueAtual,
    required this.estoqueMaximo,
    required this.estoqueMinimo,
    required this.imagemUrl,
    required this.nome,
    required this.precoCusto,
    required this.precoVenda,
    required this.unidade,
  });

  factory Produto.fromFirestore(DocumentSnapshot doc) {
    final dados = doc.data() as Map<String, dynamic>;

    return Produto(
      id: doc.id,
      ativo: dados['ativo'] ?? false,
      atualizadoEm: (dados['atualizadoEm'] as Timestamp?)?.toDate() ?? DateTime.now(),
      atualizadoPor: dados['atualizadoPor'] ?? '',
      categoria: dados['categoria'] ?? '',
      codigo: dados['codigo'] ?? '',
      criadoEm: (dados['criadoEm'] as Timestamp?)?.toDate() ?? DateTime.now(),
      criadoPor: dados['criadoPor'] ?? '',
      descricao: dados['descricao'] ?? '',
      estoqueAtual: dados['estoqueAtual'] ?? 0,
      estoqueMaximo: dados['estoqueMaximo'] ?? 0,
      estoqueMinimo: dados['estoqueMinimo'] ?? 0,
      imagemUrl: dados['imagemUrl'] ?? '',
      nome: dados['nome'] ?? '',
      precoCusto: (dados['precoCusto'] ?? 0).toDouble(),
      precoVenda: (dados['precoVenda'] ?? 0).toDouble(),
      unidade: dados['unidade'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'ativo': ativo,
      'atualizadoEm': Timestamp.fromDate(atualizadoEm),
      'atualizadoPor': atualizadoPor,
      'categoria': categoria,
      'codigo': codigo,
      'criadoEm': Timestamp.fromDate(criadoEm),
      'criadoPor': criadoPor,
      'descricao': descricao,
      'estoqueAtual': estoqueAtual,
      'estoqueMaximo': estoqueMaximo,
      'estoqueMinimo': estoqueMinimo,
      'imagemUrl': imagemUrl,
      'nome': nome,
      'precoCusto': precoCusto,
      'precoVenda': precoVenda,
      'unidade': unidade,
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'codigo': codigo,
      'nome': nome,
      'categoria': categoria,
      'estoqueAtual': estoqueAtual,
      'precoVenda': precoVenda,
      'ativo': ativo,
      'unidade': unidade,
      'precoCusto': precoCusto,
      'estoqueMinimo': estoqueMinimo,
      'estoqueMaximo': estoqueMaximo,
    };
  }
}