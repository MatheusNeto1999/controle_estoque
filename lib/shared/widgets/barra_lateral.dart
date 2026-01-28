import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:controle_estoque/core/routes/app_routes.dart';

class BarraLateral extends StatelessWidget {
  const BarraLateral({super.key});

  @override
  Widget build(BuildContext context) {
    final rotaAtual = GoRouterState.of(context).fullPath;
    
    return Container(
      width: 250,
      color: const Color(0xFF2C3E50),
      child: Column(
        children: [
          Container(
            height: 80,
            padding: const EdgeInsets.all(16),
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFF34495E),
              border: Border(
                bottom: BorderSide(color: Color(0xFF1A252F), width: 1),
              ),
            ),
            child: const Text(
              'Controle de Estoque',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _ItemBarraLateral(
                  icone: Icons.inventory_2,
                  titulo: 'Estoque',
                  rota: AppRoutes.estoque,
                  estaAtivo: rotaAtual == AppRoutes.estoque,
                ),
                _ItemBarraLateral(
                  icone: Icons.shopping_cart,
                  titulo: 'Pedidos',
                  rota: AppRoutes.pedidos,
                  estaAtivo: rotaAtual == AppRoutes.pedidos,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemBarraLateral extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String rota;
  final bool estaAtivo;

  const _ItemBarraLateral({
    required this.icone,
    required this.titulo,
    required this.rota,
    required this.estaAtivo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: estaAtivo ? const Color(0xFF3498DB) : Colors.transparent,
      ),
      child: ListTile(
        leading: Icon(
          icone,
          color: Colors.white,
          size: 20,
        ),
        title: Text(
          titulo,
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: estaAtivo ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        onTap: () => context.go(rota),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        dense: true,
      ),
    );
  }
}