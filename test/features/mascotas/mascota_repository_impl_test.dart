import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petcare_flutter/core/errores/fallo.dart';
import 'package:petcare_flutter/features/mascotas/data/mascota_repository_impl.dart';
import 'package:petcare_flutter/features/mascotas/data/mascota_service.dart';

class _MascotaServiceFalso extends Mock implements MascotaService {}

void main() {
  late _MascotaServiceFalso servicio;
  late MascotaRepositoryImpl repositorio;

  const fila = {
    'id': 7,
    'nombre': 'Luna',
    'especie': 'Perro',
    'raza': '',
    'fecha_nacimiento': null,
    'sexo': '',
    'peso_kg': null,
    'foto_path': 'usuario/foto.jpg',
  };

  setUp(() {
    servicio = _MascotaServiceFalso();
    repositorio = MascotaRepositoryImpl(servicio);
    when(() => servicio.obtener(7)).thenAnswer((_) async => fila);
    when(() => servicio.eliminar(7)).thenAnswer((_) async {});
  });

  test('eliminar borra la mascota y su foto', () async {
    when(() => servicio.eliminarFoto(any())).thenAnswer((_) async {});

    await repositorio.eliminar(7);

    verify(() => servicio.eliminar(7)).called(1);
    verify(() => servicio.eliminarFoto('usuario/foto.jpg')).called(1);
  });

  test('si falla el borrado de la foto, eliminar no lanza error', () async {
    when(
      () => servicio.eliminarFoto(any()),
    ).thenThrow(Exception('Storage no disponible'));

    await expectLater(repositorio.eliminar(7), completes);
    verify(() => servicio.eliminar(7)).called(1);
  });

  test('si falla el borrado de la fila, lanza un Fallo', () async {
    when(() => servicio.eliminar(7)).thenThrow(Exception('error'));

    await expectLater(repositorio.eliminar(7), throwsA(isA<Fallo>()));
    verifyNever(() => servicio.eliminarFoto(any()));
  });
}
