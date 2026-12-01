import 'cuidado.dart';

/// Cuidados de las mascotas del usuario. Los métodos lanzan un `Fallo`.
abstract class CuidadoRepository {
  Future<List<Cuidado>> obtenerCuidadosDeMascota(int mascotaId);

  /// Los cuidados más recientes de todas las mascotas, del más nuevo al más
  /// antiguo, con `tipoNombre` y `mascotaNombre`.
  Future<List<Cuidado>> obtenerRecientes({int limite = 3});

  /// Cuántos cuidados tiene registrados el usuario.
  Future<int> contar();

  /// Inserta el cuidado y lo devuelve con su `id` y `tipoNombre`.
  Future<Cuidado> registrar(Cuidado cuidado);

  Future<void> eliminar(int id);
}
