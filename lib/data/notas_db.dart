import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/nota.dart';

class NotasDb {
  NotasDb._();
  static final NotasDb instancia = NotasDb._();

  static const _tabla = 'notas';
  Future<Database>? _db;

  // La base se abre una sola vez y se reutiliza
  Future<Database> get _base => _db ??= _abrir();

  Future<Database> _abrir() async {
    final ruta = join(await getDatabasesPath(), 'notas.db');
    return openDatabase(ruta, version: 1, onCreate: _crearTabla);
  }

  Future<void> _crearTabla(Database db, int version) async {
    await db.execute('''
      CREATE TABLE notas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo TEXT NOT NULL,
        contenido TEXT NOT NULL,
        fecha INTEGER NOT NULL,
        importante INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  Future<int> crear(Nota nota) async {
    final db = await _base;
    return db.insert(_tabla, nota.toMap());
  }

  Future<List<Nota>> listar({String busqueda = ''}) async {
    final db = await _base;
    final texto = busqueda.trim();
    final filas = await db.query(
      _tabla,
      where: texto.isEmpty ? null : 'titulo LIKE ? OR contenido LIKE ?',
      whereArgs: texto.isEmpty ? null : ['%$texto%', '%$texto%'],
      orderBy: 'importante DESC, fecha DESC',
    );
    return filas.map(Nota.fromMap).toList();
  }

  Future<int> editar(Nota nota) async {
    final db = await _base;
    return db.update(
      _tabla,
      nota.toMap(),
      where: 'id = ?',
      whereArgs: [nota.id],
    );
  }

  Future<int> borrar(int id) async {
    final db = await _base;
    return db.delete(_tabla, where: 'id = ?', whereArgs: [id]);
  }
}
