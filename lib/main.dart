import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'Modelo/gasto.dart';
import 'Modelo/usuario.dart';
import 'Pantallas/login_pantalla.dart';
import 'tema/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  Hive.registerAdapter(GastoAdapter());
  Hive.registerAdapter(UsuarioAdapter());

  await Hive.openBox<Gasto>('gastosBox');
  await Hive.openBox<Usuario>('usuariosBox');

  final usuariosBox = Hive.box<Usuario>('usuariosBox');

  if (usuariosBox.isEmpty) {
    usuariosBox.add(
      Usuario(
        nombre: 'Jeanpier',
        username: 'admin',
        password: 'admin123',
        esAdmin: true,
      ),
    );
  }

  runApp(const MiGestorGastos());
}

class MiGestorGastos extends StatelessWidget {
  const MiGestorGastos({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GastosPro - Control de Finanzas',
      theme: AppTheme.darkTheme,
      home: const LoginPantalla(),
    );
  }
}
