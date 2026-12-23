import 'package:flutter/material.dart';

import '../data/notas_db.dart';
import '../models/nota.dart';
import 'editor_screen.dart';

class ListaScreen extends StatefulWidget {
  final bool modoOscuro;
  final ValueChanged<bool> alCambiarModo;

  const ListaScreen({
    super.key,
    required this.modoOscuro,
    required this.alCambiarModo,
  });

  @override
  State<ListaScreen> createState() => _ListaScreenState();
}

class _ListaScreenState extends State<ListaScreen> {
  List<Nota> _notas = [];
  bool _cargando = true;
  String? _error;
  String _busqueda = '';

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final busqueda = _busqueda;
    try {
      final notas = await NotasDb.instancia.listar(busqueda: busqueda);
      if (!mounted || busqueda != _busqueda) return;
      setState(() {
        _notas = notas;
        _cargando = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _cargando = false;
        _error = '$e';
      });
    }
  }

  Future<void> _abrirEditor([Nota? nota]) async {
    final guardada = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => EditorScreen(nota: nota)),
    );
    if (guardada != true) return;
    await _cargar();
    _avisar(nota == null ? 'Nota creada' : 'Nota actualizada');
  }

  void _avisar(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(texto),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _borrar(Nota nota) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('¿Borrar nota?'),
        content: Text('Se va a borrar "${nota.titulo}"'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(contexto, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(contexto, true),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
    if (confirmado != true) return;

    await NotasDb.instancia.borrar(nota.id!);
    await _cargar();
    _avisar('Nota borrada');
  }

  String _textoFecha(DateTime f) {
    String dos(int n) => n.toString().padLeft(2, '0');
    return '${dos(f.day)}/${dos(f.month)}/${f.year} ${dos(f.hour)}:${dos(f.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis notas'),
        actions: [
          Icon(widget.modoOscuro ? Icons.dark_mode : Icons.light_mode),
          Switch(value: widget.modoOscuro, onChanged: widget.alCambiarModo),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Buscar notas',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: (texto) {
                  _busqueda = texto;
                  _cargar();
                },
              ),
            ),
            Expanded(child: _contenido()),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirEditor(),
        icon: const Icon(Icons.add),
        label: const Text('Nueva nota'),
      ),
    );
  }

  Widget _contenido() {
    if (_cargando) return const Center(child: CircularProgressIndicator());
    if (_error != null) return _mensaje('No se pudieron cargar las notas\n$_error');
    if (_notas.isEmpty) {
      return _mensaje(
        _busqueda.trim().isEmpty
            ? 'Todavía no tienes notas\nToca "Nueva nota" para crear la primera'
            : 'No hay notas que coincidan con la búsqueda',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 88),
      itemCount: _notas.length,
      itemBuilder: (context, i) => _tarjeta(_notas[i]),
    );
  }

  Widget _mensaje(String texto) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(texto, textAlign: TextAlign.center),
      ),
    );
  }

  Widget _tarjeta(Nota nota) {
    final fecha = _textoFecha(nota.fecha);
    return Card(
      child: ListTile(
        leading: Icon(
          nota.importante ? Icons.star : Icons.sticky_note_2_outlined,
        ),
        title: Text(nota.titulo, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          nota.contenido.isEmpty ? fecha : '${nota.contenido}\n$fecha',
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: IconButton(
          tooltip: 'Borrar',
          icon: const Icon(Icons.delete_outline),
          onPressed: () => _borrar(nota),
        ),
        onTap: () => _abrirEditor(nota),
      ),
    );
  }
}
