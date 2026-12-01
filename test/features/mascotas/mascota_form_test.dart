import 'package:flutter_test/flutter_test.dart';
import 'package:petcare_flutter/features/mascotas/presentation/mascota_form_screen.dart';

void main() {
  test('normalizarSexo reconoce lo escrito antes como texto libre', () {
    expect(normalizarSexo('hembra'), 'Hembra');
    expect(normalizarSexo(' M '), 'Macho');
    expect(normalizarSexo(''), '');
  });

  test('normalizarSexo conserva un valor que no reconoce', () {
    expect(normalizarSexo('Castrado'), 'Castrado');
  });
}
