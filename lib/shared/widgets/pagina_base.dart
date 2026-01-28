import 'package:flutter/material.dart';

class PaginaBase extends StatelessWidget {
  final String titulo;
  final Widget conteudo;
  final EdgeInsets? padding;

  const PaginaBase({
    super.key,
    required this.titulo,
    required this.conteudo,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Padding(
        padding: padding ?? const EdgeInsets.symmetric(vertical: 24.0, horizontal: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50),
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: conteudo,
            ),
          ],
        ),
      ),
    );
  }
}