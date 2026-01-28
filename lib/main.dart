import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:controle_estoque/core/routes/app_routes.dart';
import 'package:controle_estoque/features/estoque/viewmodel/estoque_viewmodel.dart';
import 'package:controle_estoque/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MeuApp());
}

class MeuApp extends StatelessWidget {
  const MeuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => EstoqueViewModel()),
      ],
      child: MaterialApp.router(
        title: 'Controle de Estoque',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3498DB)),
          useMaterial3: true,
        ),
        routerConfig: roteador,
      ),
    );
  }
}
