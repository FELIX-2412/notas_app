import 'package:shared_preferences/shared_preferences.dart';

class Preferencias {
  static const _claveModoOscuro = 'modo_oscuro';

  static Future<bool> leerModoOscuro() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_claveModoOscuro) ?? false;
  }

  static Future<void> guardarModoOscuro(bool activo) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_claveModoOscuro, activo);
  }
}
