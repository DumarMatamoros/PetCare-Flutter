import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petcare_flutter/core/errores/fallo.dart';
import 'package:petcare_flutter/core/estado/estado_carga.dart';
import 'package:petcare_flutter/features/cuidados/domain/cuidado.dart';
import 'package:petcare_flutter/features/cuidados/domain/cuidado_repository.dart';
import 'package:petcare_flutter/features/inicio/presentation/inicio_view_model.dart';
import 'package:petcare_flutter/features/mascotas/domain/mascota.dart';
import 'package:petcare_flutter/features/mascotas/domain/mascota_repository.dart';

class _MascotaRepository extends Mock implements MascotaRepository {}

class _CuidadoRepository extends Mock implements CuidadoRepository {}

void main() {
  late _MascotaRepository repositorio;
  late _CuidadoRepository cuidados;
  late InicioViewModel inicio;

  final vacuna = Cuidado(
    mascotaId: 1,
    tipoCuidadoId: 1,
    tipoNombre: 'Vacunación',
    mascotaNombre: 'Luna',
    fecha: DateTime(2026, 12, 1),
  );

  setUp(() {
    repositorio = _MascotaRepository();
    cuidados = _CuidadoRepository();
    when(cuidados.contar).thenAnswer((_) async => 1);
    when(() => cuidados.obtenerRecientes()).thenAnswer((_) async => [vacuna]);
    inicio = InicioViewModel(repositorio, cuidados);
    addTearDown(inicio.dispose);
  });

  test('muestra carga hasta disponer del conteo de mascotas', () async {
    final respuesta = Completer<List<Mascota>>();
    when(repositorio.obtenerMascotas).thenAnswer((_) => respuesta.future);

    final carga = inicio.cargar();
    expect(inicio.estado, isA<Cargando<int>>());
    respuesta.complete(const [Mascota(nombre: 'Luna', especie: 'Gato')]);
    await carga;

    expect(
      inicio.estado,
      isA<Datos<int>>().having((estado) => estado.valor, 'total', 1),
    );
  });

  test('emite el estado vacío si el usuario no tiene mascotas', () async {
    when(repositorio.obtenerMascotas).thenAnswer((_) async => []);
    await inicio.cargar();

    expect(inicio.estado, isA<Vacio<int>>());
  });

  test('muestra un fallo de red y recupera los datos al reintentar', () async {
    when(repositorio.obtenerMascotas).thenThrow(const FalloRed());
    await inicio.cargar();
    expect(
      inicio.estado,
      isA<ErrorCarga<int>>().having(
        (estado) => estado.mensaje,
        'mensaje',
        const FalloRed().mensaje,
      ),
    );

    when(repositorio.obtenerMascotas).thenAnswer((_) async => []);
    await inicio.cargar();
    expect(inicio.estado, isA<Vacio<int>>());
  });

  test('carga el total y los cuidados recientes junto al resumen', () async {
    when(repositorio.obtenerMascotas).thenAnswer(
      (_) async => const [Mascota(nombre: 'Luna', especie: 'Gato')],
    );

    await inicio.cargar();

    expect(inicio.totalCuidados, 1);
    expect(inicio.recientes, [vacuna]);
  });

  test('si fallan los cuidados, el resumen de mascotas se muestra igual', () async {
    when(repositorio.obtenerMascotas).thenAnswer(
      (_) async => const [Mascota(nombre: 'Luna', especie: 'Gato')],
    );
    when(cuidados.contar).thenThrow(const FalloRed());

    await inicio.cargar();

    expect(inicio.estado, isA<Datos<int>>());
    expect(inicio.totalCuidados, isNull);
    expect(inicio.recientes, isNull);
  });

  test('la recarga silenciosa no vuelve a mostrar la carga', () async {
    when(repositorio.obtenerMascotas).thenAnswer(
      (_) async => const [Mascota(nombre: 'Luna', especie: 'Gato')],
    );
    await inicio.cargar();
    final estados = <EstadoCarga<int>>[];
    inicio.addListener(() => estados.add(inicio.estado));

    await inicio.cargar(silencioso: true);

    expect(estados.whereType<Cargando<int>>(), isEmpty);
  });
}
