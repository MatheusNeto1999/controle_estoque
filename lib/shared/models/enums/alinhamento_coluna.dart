import 'package:flutter/material.dart';

enum AlinhamentoColuna {
  esquerda,
  centro,
  direita,
}

extension AlinhamentoColunaExtension on AlinhamentoColuna {
  MainAxisAlignment get mainAxisAlignment {
    switch (this) {
      case AlinhamentoColuna.esquerda:
        return MainAxisAlignment.start;
      case AlinhamentoColuna.centro:
        return MainAxisAlignment.center;
      case AlinhamentoColuna.direita:
        return MainAxisAlignment.end;
    }
  }

  TextAlign get textAlign {
    switch (this) {
      case AlinhamentoColuna.esquerda:
        return TextAlign.left;
      case AlinhamentoColuna.centro:
        return TextAlign.center;
      case AlinhamentoColuna.direita:
        return TextAlign.right;
    }
  }
}