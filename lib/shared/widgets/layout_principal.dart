import 'package:flutter/material.dart';
import 'package:controle_estoque/shared/widgets/barra_lateral.dart';

class LayoutPrincipal extends StatelessWidget {
  final Widget filho;
  
  const LayoutPrincipal({
    super.key,
    required this.filho,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          const BarraLateral(),
          Expanded(
            child: Container(
              color: const Color(0xFFF8F9FA),
              child: filho,
            ),
          ),
        ],
      ),
    );
  }
}