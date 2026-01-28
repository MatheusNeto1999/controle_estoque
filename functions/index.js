const functions = require("firebase-functions");
const admin = require("firebase-admin");

// Inicializar Firebase Admin
admin.initializeApp();

const db = admin.firestore();

// ========================================
// FUNÇÃO 1: CRIAR PEDIDO
// ========================================
exports.criarPedido = functions.https.onCall(async (data, context) => {
  // Verificar autenticação
  if (!context.auth) {
    throw new functions.https.HttpsError(
        "unauthenticated",
        "Usuário precisa estar autenticado",
    );
  }

  const {produtos, cliente, observacoes} = data;

  // Validações básicas
  if (!produtos || produtos.length === 0) {
    throw new functions.https.HttpsError(
        "invalid-argument",
        "Pedido precisa ter pelo menos 1 produto",
    );
  }

  try {
    // Buscar dados do usuário
    const userDoc = await db.collection("usuarios")
        .doc(context.auth.uid).get();
    const userName = userDoc.exists ? userDoc.data().nome : "Usuário";

    // Gerar número do pedido
    const timestamp = Date.now();
    const numeroPedido = `PED-2026-${timestamp.toString().slice(-6)}`;

    // Validar produtos e calcular totais
    let totalItens = 0;
    let valorTotal = 0;
    const produtosValidados = [];

    for (const item of produtos) {
      // Buscar produto no Firestore
      const produtoDoc = await db.collection("produtos")
          .doc(item.produtoId).get();

      if (!produtoDoc.exists) {
        throw new functions.https.HttpsError(
            "not-found",
            `Produto ${item.produtoId} não encontrado`,
        );
      }

      const produto = produtoDoc.data();

      // Validar se produto está ativo
      if (!produto.ativo) {
        throw new functions.https.HttpsError(
            "failed-precondition",
            `Produto ${produto.nome} não está ativo`,
        );
      }

      // Validar estoque disponível
      if (produto.estoqueAtual < item.quantidade) {
        throw new functions.https.HttpsError(
            "failed-precondition",
            `Estoque insuficiente para ${produto.nome}. ` +
            `Disponível: ${produto.estoqueAtual}`,
        );
      }

      // Criar item do pedido (snapshot)
      const subtotal = produto.precoVenda * item.quantidade;
      produtosValidados.push({
        produtoId: item.produtoId,
        produtoNome: produto.nome,
        produtoCodigo: produto.codigo,
        quantidade: item.quantidade,
        precoUnitario: produto.precoVenda,
        subtotal: subtotal,
      });

      totalItens += item.quantidade;
      valorTotal += subtotal;
    }

    // Criar pedido
    const novoPedido = {
      numeroPedido: numeroPedido,
      status: "PENDENTE",
      produtos: produtosValidados,
      totalItens: totalItens,
      totalProdutos: produtosValidados.length,
      valorTotal: valorTotal,
      cliente: cliente || "",
      observacoes: observacoes || "",
      criadoPor: context.auth.uid,
      criadoPorNome: userName,
      criadoEm: admin.firestore.FieldValue.serverTimestamp(),
      processadoEm: null,
      concluidoEm: null,
      canceladoEm: null,
      motivoCancelamento: "",
    };

    // Salvar no Firestore
    const pedidoRef = await db.collection("pedidos").add(novoPedido);

    return {
      success: true,
      pedidoId: pedidoRef.id,
      numeroPedido: numeroPedido,
      message: "Pedido criado com sucesso",
    };
  } catch (error) {
    console.error("Erro ao criar pedido:", error);
    throw new functions.https.HttpsError("internal", error.message);
  }
});

// ========================================
// FUNÇÃO 2: PROCESSAR PEDIDO
// ========================================
exports.processarPedido = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
        "unauthenticated",
        "Não autenticado",
    );
  }

  const {pedidoId} = data;

  try {
    const pedidoRef = db.collection("pedidos").doc(pedidoId);
    const pedidoDoc = await pedidoRef.get();

    if (!pedidoDoc.exists) {
      throw new functions.https.HttpsError(
          "not-found",
          "Pedido não encontrado",
      );
    }

    const pedido = pedidoDoc.data();

    // Validar status
    if (pedido.status !== "PENDENTE") {
      throw new functions.https.HttpsError(
          "failed-precondition",
          `Pedido não pode ser processado. Status atual: ${pedido.status}`,
      );
    }

    // Atualizar status
    await pedidoRef.update({
      status: "PROCESSANDO",
      processadoEm: admin.firestore.FieldValue.serverTimestamp(),
    });

    return {
      success: true,
      message: "Pedido em processamento",
    };
  } catch (error) {
    console.error("Erro ao processar pedido:", error);
    throw new functions.https.HttpsError("internal", error.message);
  }
});

// ========================================
// FUNÇÃO 3: CONCLUIR PEDIDO (Baixar Estoque)
// ========================================
exports.concluirPedido = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
        "unauthenticated",
        "Não autenticado",
    );
  }

  const {pedidoId} = data;

  try {
    // Usar transaction para garantir atomicidade
    return await db.runTransaction(async (transaction) => {
      // Buscar pedido
      const pedidoRef = db.collection("pedidos").doc(pedidoId);
      const pedidoDoc = await transaction.get(pedidoRef);

      if (!pedidoDoc.exists) {
        throw new functions.https.HttpsError(
            "not-found",
            "Pedido não encontrado",
        );
      }

      const pedido = pedidoDoc.data();

      // Validar status
      if (pedido.status !== "PROCESSANDO") {
        throw new functions.https.HttpsError(
            "failed-precondition",
            "Pedido precisa estar em processamento. " +
            `Status atual: ${pedido.status}`,
        );
      }

      // Para cada produto, baixar estoque e criar movimentação
      for (const item of pedido.produtos) {
        const produtoRef = db.collection("produtos").doc(item.produtoId);
        const produtoDoc = await transaction.get(produtoRef);

        if (!produtoDoc.exists) {
          throw new functions.https.HttpsError(
              "not-found",
              `Produto ${item.produtoId} não encontrado`,
          );
        }

        const produto = produtoDoc.data();
        const estoqueAnterior = produto.estoqueAtual;
        const estoqueNovo = estoqueAnterior - item.quantidade;

        // Validar estoque
        if (estoqueNovo < 0) {
          throw new functions.https.HttpsError(
              "failed-precondition",
              `Estoque insuficiente para ${produto.nome}. ` +
              `Disponível: ${estoqueAnterior}, ` +
              `Necessário: ${item.quantidade}`,
          );
        }

        // Atualizar estoque do produto
        transaction.update(produtoRef, {
          estoqueAtual: estoqueNovo,
          atualizadoEm: admin.firestore.FieldValue.serverTimestamp(),
          atualizadoPor: context.auth.uid,
        });

        // Criar movimentação de estoque
        const movimentacaoRef = db.collection("movimentos_estoque").doc();
        transaction.set(movimentacaoRef, {
          produtoId: item.produtoId,
          produtoNome: item.produtoNome,
          produtoCodigo: item.produtoCodigo,
          tipo: "saida",
          motivo: "venda",
          quantidade: -item.quantidade,
          estoqueAnterior: estoqueAnterior,
          estoqueNovo: estoqueNovo,
          pedidoRelacionadoId: pedidoId,
          observacoes: `Venda - Pedido ${pedido.numeroPedido}`,
          criadoPor: context.auth.uid,
          criadoEm: admin.firestore.FieldValue.serverTimestamp(),
        });
      }

      // Atualizar status do pedido
      transaction.update(pedidoRef, {
        status: "CONCLUIDO",
        concluidoEm: admin.firestore.FieldValue.serverTimestamp(),
      });

      return {
        success: true,
        message: "Pedido concluído e estoque atualizado com sucesso",
      };
    });
  } catch (error) {
    console.error("Erro ao concluir pedido:", error);
    throw new functions.https.HttpsError("internal", error.message);
  }
});

// ========================================
// FUNÇÃO 4: CANCELAR PEDIDO
// ========================================
exports.cancelarPedido = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
        "unauthenticated",
        "Não autenticado",
    );
  }

  const {pedidoId, motivo} = data;

  try {
    const pedidoRef = db.collection("pedidos").doc(pedidoId);
    const pedidoDoc = await pedidoRef.get();

    if (!pedidoDoc.exists) {
      throw new functions.https.HttpsError(
          "not-found",
          "Pedido não encontrado",
      );
    }

    const pedido = pedidoDoc.data();

    // Validar status - só pode cancelar se não foi concluído
    if (pedido.status === "CONCLUIDO") {
      throw new functions.https.HttpsError(
          "failed-precondition",
          "Pedido já foi concluído e não pode ser cancelado",
      );
    }

    if (pedido.status === "CANCELADO") {
      throw new functions.https.HttpsError(
          "failed-precondition",
          "Pedido já está cancelado",
      );
    }

    // Cancelar pedido
    await pedidoRef.update({
      status: "CANCELADO",
      canceladoEm: admin.firestore.FieldValue.serverTimestamp(),
      motivoCancelamento: motivo || "Sem motivo informado",
    });

    return {
      success: true,
      message: "Pedido cancelado com sucesso",
    };
  } catch (error) {
    console.error("Erro ao cancelar pedido:", error);
    throw new functions.https.HttpsError("internal", error.message);
  }
});
