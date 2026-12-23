import 'package:flutter/material.dart';

import '../data/notas_db.dart';
import '../models/nota.dart';

class EditorScreen extends StatefulWidget {
  // Si llega null se crea una nota nueva, si llega una nota se edita
  final Nota? nota;

  const EditorScreen({super.key, this.nota});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titulo;
  late final TextEditingController _contenido;
  late bool _importante;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _titulo = TextEditingController(text: widget.nota?.titulo ?? '');
    _contenido = TextEditingController(text: widget.nota?.contenido ?? '');
    _importante = widget.nota?.importante ?? false;
  }

  @override
  void dispose() {
    _titulo.dispose();
    _contenido.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (_guardando || !_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);

    final nota = Nota(
      id: widget.nota?.id,
      titulo: _titulo.text.trim(),
      contenido: _contenido.text.trim(),
      fecha: DateTime.now(),
      importante: _importante,
    );

    try {
      if (nota.id == null) {
        await NotasDb.instancia.crear(nota);
      } else {
        await NotasDb.instancia.editar(nota);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo guardar: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.nota == null ? 'Nueva nota' : 'Editar nota'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _titulo,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  border: OutlineInputBorder(),
                ),
                validator: (texto) => (texto ?? '').trim().isEmpty
                    ? 'Escribe un título'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contenido,
                textCapitalization: TextCapitalization.sentences,
                minLines: 6,
                maxLines: 12,
                decoration: const InputDecoration(
                  labelText: 'Contenido',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Importante'),
                value: _importante,
                onChanged: (valor) => setState(() => _importante = valor),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _guardando ? null : _guardar,
                icon: const Icon(Icons.save),
                label: const Text('Guardar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
