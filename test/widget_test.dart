import 'package:flutter_test/flutter_test.dart';
import 'package:notas_app/models/nota.dart';

void main() {
  test('toMap y fromMap convierten la fecha y el booleano', () {
    final nota = Nota(
      id: 1,
      titulo: "Reunión con D'Angelo",
      contenido: 'Llevar el informe',
      fecha: DateTime(2026, 12, 22, 20, 30),
      importante: true,
    );

    final mapa = nota.toMap();
    expect(mapa['fecha'], isA<int>());
    expect(mapa['importante'], 1);

    final copia = Nota.fromMap(mapa);
    expect(copia.titulo, nota.titulo);
    expect(copia.fecha, nota.fecha);
    expect(copia.importante, isTrue);
  });
}
