import 'package:go_router/go_router.dart';
import 'package:controle_estoque/features/estoque/view/tela_estoque.dart';
import 'package:controle_estoque/features/pedidos/view/tela_pedidos.dart';
import 'package:controle_estoque/shared/widgets/layout_principal.dart';

class AppRoutes {
  static const String estoque = '/estoque';
  static const String pedidos = '/pedidos';
}

final GoRouter roteador = GoRouter(
  initialLocation: AppRoutes.estoque,
  routes: [
    ShellRoute(
      builder: (context, state, child) => LayoutPrincipal(filho: child),
      routes: [
        GoRoute(
          path: AppRoutes.estoque,
          pageBuilder: (context, state) => NoTransitionPage(
            key: state.pageKey,
            child: const TelaEstoque(),
          ),
        ),
        GoRoute(
          path: AppRoutes.pedidos,
          pageBuilder: (context, state) => NoTransitionPage(
            key: state.pageKey,
            child: const TelaPedidos(),
          ),
        ),
      ],
    ),
  ],
);