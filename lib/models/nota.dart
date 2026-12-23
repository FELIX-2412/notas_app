class Nota {
  final int? id;
  final String titulo;
  final String contenido;
  final DateTime fecha;
  final bool importante;

  const Nota({
    this.id,
    required this.titulo,
    required this.contenido,
    required this.fecha,
    this.importante = false,
  });

  // SQLite no tiene tipo fecha ni booleano, por eso se guardan como números
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'contenido': contenido,
      'fecha': fecha.millisecondsSinceEpoch,
      'importante': importante ? 1 : 0,
    };
  }

  factory Nota.fromMap(Map<String, Object?> map) {
    return Nota(
      id: map['id'] as int?,
      titulo: map['titulo'] as String,
      contenido: map['contenido'] as String,
      fecha: DateTime.fromMillisecondsSinceEpoch(map['fecha'] as int),
      importante: map['importante'] == 1,
    );
  }
}
