import 'package:flutter_test/flutter_test.dart';
import 'package:petcare_flutter/core/utilidades/formato.dart';

void main() {
  test('fechaLegible muestra día, mes abreviado y año', () {
    expect(fechaLegible(DateTime(2026, 12, 1)), '1 dic 2026');
    expect(fechaLegible(DateTime(2025, 1, 15)), '15 ene 2025');
  });

  test('pesoLegible usa coma y quita los ceros sobrantes', () {
    expect(pesoLegible(27), '27 kg');
    expect(pesoLegible(25.5), '25,5 kg');
    expect(pesoLegible(3.25), '3,25 kg');
  });

  test('edadLegible cuenta meses y años cumplidos', () {
    final hoy = DateTime(2026, 12, 1);
    expect(edadLegible(DateTime(2026, 11, 20), hoy: hoy), 'Menos de un mes');
    expect(edadLegible(DateTime(2026, 11, 1), hoy: hoy), '1 mes');
    expect(edadLegible(DateTime(2026, 6, 15), hoy: hoy), '5 meses');
    expect(edadLegible(DateTime(2025, 12, 1), hoy: hoy), '1 año');
    expect(edadLegible(DateTime(2023, 12, 2), hoy: hoy), '2 años');
  });
}
