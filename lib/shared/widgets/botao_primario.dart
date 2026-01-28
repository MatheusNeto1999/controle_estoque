import 'package:flutter/material.dart';

class BotaoPrimario extends StatelessWidget {
  final String rotulo;
  final IconData? icone;
  final VoidCallback? aoClicar;
  final bool carregando;
  final Color? corFundo;
  final Color? corTexto;
  final double? largura;
  final double altura;
  final double tamanhoFonte;
  final double tamanhoIcone;
  final EdgeInsets? padding;

  const BotaoPrimario({
    super.key,
    required this.rotulo,
    this.icone,
    this.aoClicar,
    this.carregando = false,
    this.corFundo,
    this.corTexto,
    this.largura,
    this.altura = 40,
    this.tamanhoFonte = 14,
    this.tamanhoIcone = 18,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final corPrimaria = corFundo ?? const Color(0xFF3498DB);
    final corTextoFinal = corTexto ?? Colors.white;

    return SizedBox(
      width: largura,
      height: altura,
      child: ElevatedButton(
        onPressed: carregando ? null : aoClicar,
        style: ElevatedButton.styleFrom(
          backgroundColor: corPrimaria,
          foregroundColor: corTextoFinal,
          disabledBackgroundColor: corPrimaria.withOpacity(0.6),
          padding: padding ?? const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          elevation: 0,
        ),
        child: carregando
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(corTextoFinal),
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icone != null) ...[
                    Icon(icone, size: tamanhoIcone),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    rotulo,
                    style: TextStyle(
                      fontSize: tamanhoFonte,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}