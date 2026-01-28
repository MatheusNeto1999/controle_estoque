import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:controle_estoque/features/estoque/model/produto.dart';

class ProdutoService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const String _colecao = 'produtos';

  Future<List<Produto>> buscarTodos() async {
    final snapshot = await _firestore
        .collection(_colecao)
        .where('ativo', isEqualTo: true)
        .orderBy('nome')
        .get();

    return snapshot.docs.map((doc) => Produto.fromFirestore(doc)).toList();
  }

  Future<Produto?> buscarPorId(String id) async {
    final doc = await _firestore.collection(_colecao).doc(id).get();

    if (!doc.exists) return null;

    return Produto.fromFirestore(doc);
  }

  Future<Produto?> buscarPorCodigo(String codigo) async {
    final snapshot = await _firestore
        .collection(_colecao)
        .where('codigo', isEqualTo: codigo)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;

    return Produto.fromFirestore(snapshot.docs.first);
  }

  Stream<List<Produto>> observarProdutos() {
    return _firestore
        .collection(_colecao)
        .where('ativo', isEqualTo: true)
        .orderBy('nome')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Produto.fromFirestore(doc)).toList());
  }
}