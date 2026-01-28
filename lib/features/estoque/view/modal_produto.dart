import 'package:flutter/material.dart';
import 'package:controle_estoque/shared/widgets/botao_primario.dart';
import 'package:controle_estoque/features/estoque/model/produto.dart';

class ModalProduto extends StatefulWidget {
  final Produto? produto;
  final Future<void> Function(Map<String, dynamic> dados) aoSalvar;

  const ModalProduto({
    super.key,
    this.produto,
    required this.aoSalvar,
  });

  static Future<bool?> mostrar({
    required BuildContext context,
    Produto? produto,
    required Future<void> Function(Map<String, dynamic> dados) aoSalvar,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => ModalProduto(
        produto: produto,
        aoSalvar: aoSalvar,
      ),
    );
  }

  bool get editando => produto != null;

  @override
  State<ModalProduto> createState() => _ModalProdutoState();
}

class _ModalProdutoState extends State<ModalProduto> {
  final _formKey = GlobalKey<FormState>();
  final _codigoController = TextEditingController();
  final _nomeController = TextEditingController();
  final _descricaoController = TextEditingController();
  final _categoriaController = TextEditingController();
  final _unidadeController = TextEditingController();
  final _precoCustoController = TextEditingController();
  final _precoVendaController = TextEditingController();
  final _estoqueAtualController = TextEditingController();
  final _estoqueMinimoController = TextEditingController();
  final _estoqueMaximoController = TextEditingController();
  bool _ativo = true;
  bool _carregando = false;

  @override
  void initState() {
    super.initState();
    if (widget.produto != null) {
      _preencherCampos(widget.produto!);
    }
  }

  void _preencherCampos(Produto produto) {
    _codigoController.text = produto.codigo;
    _nomeController.text = produto.nome;
    _descricaoController.text = produto.descricao;
    _categoriaController.text = produto.categoria;
    _unidadeController.text = produto.unidade;
    _precoCustoController.text = produto.precoCusto.toStringAsFixed(2);
    _precoVendaController.text = produto.precoVenda.toStringAsFixed(2);
    _estoqueAtualController.text = produto.estoqueAtual.toString();
    _estoqueMinimoController.text = produto.estoqueMinimo.toString();
    _estoqueMaximoController.text = produto.estoqueMaximo.toString();
    _ativo = produto.ativo;
  }

  @override
  void dispose() {
    _codigoController.dispose();
    _nomeController.dispose();
    _descricaoController.dispose();
    _categoriaController.dispose();
    _unidadeController.dispose();
    _precoCustoController.dispose();
    _precoVendaController.dispose();
    _estoqueAtualController.dispose();
    _estoqueMinimoController.dispose();
    _estoqueMaximoController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _carregando = true);

    try {
      final dados = {
        'codigo': _codigoController.text.trim(),
        'nome': _nomeController.text.trim(),
        'descricao': _descricaoController.text.trim(),
        'categoria': _categoriaController.text.trim(),
        'unidade': _unidadeController.text.trim(),
        'precoCusto': double.tryParse(_precoCustoController.text.replaceAll(',', '.')) ?? 0.0,
        'precoVenda': double.tryParse(_precoVendaController.text.replaceAll(',', '.')) ?? 0.0,
        'estoqueAtual': int.tryParse(_estoqueAtualController.text) ?? 0,
        'estoqueMinimo': int.tryParse(_estoqueMinimoController.text) ?? 0,
        'estoqueMaximo': int.tryParse(_estoqueMaximoController.text) ?? 0,
        'ativo': _ativo,
      };

      await widget.aoSalvar(dados);

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao salvar produto: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _carregando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        width: 600,
        constraints: const BoxConstraints(maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _CabecalhoModal(
              titulo: widget.editando ? 'Editar Produto' : 'Novo Produto',
              aoFechar: () => Navigator.of(context).pop(false),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _TituloSecao(titulo: 'Informações Básicas'),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            flex: 1,
                            child: _CampoTexto(
                              controller: _codigoController,
                              rotulo: 'Código',
                              obrigatorio: true,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 2,
                            child: _CampoTexto(
                              controller: _nomeController,
                              rotulo: 'Nome do Produto',
                              obrigatorio: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _CampoTexto(
                        controller: _descricaoController,
                        rotulo: 'Descrição',
                        linhas: 2,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _CampoTexto(
                              controller: _categoriaController,
                              rotulo: 'Categoria',
                              obrigatorio: true,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _CampoTexto(
                              controller: _unidadeController,
                              rotulo: 'Unidade',
                              dica: 'un, kg, L...',
                              obrigatorio: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const _TituloSecao(titulo: 'Preços'),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _CampoTexto(
                              controller: _precoCustoController,
                              rotulo: 'Preço de Custo (R\$)',
                              tipoTeclado: TextInputType.number,
                              obrigatorio: true,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _CampoTexto(
                              controller: _precoVendaController,
                              rotulo: 'Preço de Venda (R\$)',
                              tipoTeclado: TextInputType.number,
                              obrigatorio: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const _TituloSecao(titulo: 'Estoque'),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _CampoTexto(
                              controller: _estoqueAtualController,
                              rotulo: 'Estoque Atual',
                              tipoTeclado: TextInputType.number,
                              obrigatorio: true,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _CampoTexto(
                              controller: _estoqueMinimoController,
                              rotulo: 'Estoque Mínimo',
                              tipoTeclado: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _CampoTexto(
                              controller: _estoqueMaximoController,
                              rotulo: 'Estoque Máximo',
                              tipoTeclado: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _SwitchAtivo(
                        valor: _ativo,
                        aoMudar: (valor) => setState(() => _ativo = valor),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            _RodapeModal(
              textoBotao: widget.editando ? 'Salvar' : 'Cadastrar',
              iconeBotao: widget.editando ? Icons.save : Icons.add,
              carregando: _carregando,
              aoSalvar: _salvar,
              aoCancelar: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}

class _CabecalhoModal extends StatelessWidget {
  final String titulo;
  final VoidCallback aoFechar;

  const _CabecalhoModal({
    required this.titulo,
    required this.aoFechar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFE0E0E0)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C3E50),
            ),
          ),
          IconButton(
            onPressed: aoFechar,
            icon: const Icon(Icons.close),
            tooltip: 'Fechar',
          ),
        ],
      ),
    );
  }
}

class _RodapeModal extends StatelessWidget {
  final String textoBotao;
  final IconData iconeBotao;
  final bool carregando;
  final VoidCallback aoSalvar;
  final VoidCallback aoCancelar;

  const _RodapeModal({
    required this.textoBotao,
    required this.iconeBotao,
    required this.carregando,
    required this.aoSalvar,
    required this.aoCancelar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Color(0xFFE0E0E0)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: carregando ? null : aoCancelar,
            child: const Text(
              'Cancelar',
              style: TextStyle(color: Color(0xFF7F8C8D)),
            ),
          ),
          const SizedBox(width: 12),
          BotaoPrimario(
            rotulo: textoBotao,
            icone: iconeBotao,
            aoClicar: aoSalvar,
            carregando: carregando,
          ),
        ],
      ),
    );
  }
}

class _TituloSecao extends StatelessWidget {
  final String titulo;

  const _TituloSecao({required this.titulo});

  @override
  Widget build(BuildContext context) {
    return Text(
      titulo,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Color(0xFF2C3E50),
      ),
    );
  }
}

class _CampoTexto extends StatelessWidget {
  final TextEditingController controller;
  final String rotulo;
  final String? dica;
  final bool obrigatorio;
  final int linhas;
  final TextInputType? tipoTeclado;

  const _CampoTexto({
    required this.controller,
    required this.rotulo,
    this.dica,
    this.obrigatorio = false,
    this.linhas = 1,
    this.tipoTeclado,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: linhas,
      keyboardType: tipoTeclado,
      decoration: InputDecoration(
        labelText: obrigatorio ? '$rotulo *' : rotulo,
        hintText: dica,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      validator: obrigatorio
          ? (valor) {
              if (valor == null || valor.trim().isEmpty) {
                return 'Campo obrigatório';
              }
              return null;
            }
          : null,
    );
  }
}

class _SwitchAtivo extends StatelessWidget {
  final bool valor;
  final Function(bool) aoMudar;

  const _SwitchAtivo({
    required this.valor,
    required this.aoMudar,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Switch(
          value: valor,
          onChanged: aoMudar,
          activeColor: const Color(0xFF3498DB),
        ),
        const SizedBox(width: 8),
        const Text(
          'Produto ativo',
          style: TextStyle(
            fontSize: 14,
            color: Color(0xFF2C3E50),
          ),
        ),
      ],
    );
  }
}