import 'package:flutter/material.dart';
import 'package:controle_estoque/shared/widgets/pagina_base.dart';

class TelaPedidos extends StatelessWidget {
  const TelaPedidos({super.key});

  @override
  Widget build(BuildContext context) {
    return PaginaBase(
      titulo: 'Pedidos',
      conteudo: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_cart,
              size: 64,
              color: Color(0xFF3498DB),
            ),
            SizedBox(height: 16),
            Text(
              'Módulo de Pedidos',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2C3E50),
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Gerencie seus pedidos e vendas aqui',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF7F8C8D),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}