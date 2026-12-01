import 'package:flutter_test/flutter_test.dart';
import 'package:petcare_flutter/features/cuidados/domain/cuidado.dart';

void main() {
  test('fromMap lee el nombre del tipo y de la mascota', () {
    final cuidado = Cuidado.fromMap({
      'id': 3,
      'mascota_id': 1,
      'tipo_cuidado_id': 2,
      'fecha': '2026-12-01',
      'notas': null,
      'tipos_cuidado': {'nombre': 'Baño'},
      'mascotas': {'nombre': 'Luna'},
    });

    expect(cuidado.tipoNombre, 'Baño');
    expect(cuidado.mascotaNombre, 'Luna');
  });

  test('sin la relación de mascotas, el nombre queda vacío', () {
    final cuidado = Cuidado.fromMap({
      'mascota_id': 1,
      'tipo_cuidado_id': 2,
      'fecha': '2026-12-01',
    });

    expect(cuidado.mascotaNombre, '');
  });
}
