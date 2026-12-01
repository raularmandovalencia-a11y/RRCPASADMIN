import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/lista_gorras_screen.dart';
import 'screens/login_screen.dart'; // NUEVO

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://keakovhpnyowzwefmugg.supabase.co',
    anonKey: 'sb_publishable_0y7Yorc1-h88lQDzAXxocA_t4XWFpP0',
  );

  runApp(const ProviderScope(child: RRCapsApp()));
}

class RRCapsApp extends StatelessWidget {
  const RRCapsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RR Caps',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1F3A5F)),
      ),
      home: const PuertaAdmin(), // NUEVO: antes decía ListaGorrasScreen()
    );
  }
}

// NUEVO: decide si muestra el login o la lista, según si hay sesión
class PuertaAdmin extends StatelessWidget {
  const PuertaAdmin({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (BuildContext context, AsyncSnapshot<AuthState> snapshot) {
        final Session? sesion = Supabase.instance.client.auth.currentSession;

        if (sesion == null) {
          return const LoginScreen();
        }
        return const ListaGorrasScreen();
      },
    );
  }
}