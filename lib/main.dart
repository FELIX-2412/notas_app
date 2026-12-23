import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'data/preferencias.dart';
import 'screens/lista_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // En el navegador SQLite necesita esta versión, en Android usa la normal
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  final modoOscuro = await Preferencias.leerModoOscuro();
  runApp(NotasApp(modoOscuroInicial: modoOscuro));
}

class NotasApp extends StatefulWidget {
  final bool modoOscuroInicial;

  const NotasApp({super.key, required this.modoOscuroInicial});

  @override
  State<NotasApp> createState() => _NotasAppState();
}

class _NotasAppState extends State<NotasApp> {
  late bool _modoOscuro = widget.modoOscuroInicial;

  void _cambiarModo(bool activo) {
    setState(() => _modoOscuro = activo);
    Preferencias.guardarModoOscuro(activo);
  }

  ThemeData _tema(Brightness brillo) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.teal,
        brightness: brillo,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mis notas',
      debugShowCheckedModeBanner: false,
      theme: _tema(Brightness.light),
      darkTheme: _tema(Brightness.dark),
      themeMode: _modoOscuro ? ThemeMode.dark : ThemeMode.light,
      home: ListaScreen(modoOscuro: _modoOscuro, alCambiarModo: _cambiarModo),
    );
  }
}
