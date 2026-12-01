import 'package:flutter/foundation.dart';

import '../../../core/errores/fallo.dart';
import '../../../core/estado/estado_carga.dart';
import '../../cuidados/domain/cuidado.dart';
import '../../cuidados/domain/cuidado_repository.dart';
import '../../mascotas/domain/mascota_repository.dart';

class InicioViewModel extends ChangeNotifier {
  InicioViewModel(this._repositorio, this._cuidados);

  final MascotaRepository _repositorio;
  final CuidadoRepository _cuidados;
  EstadoCarga<int> _estado = const Cargando();
  int _solicitud = 0;

  /// Cuidados registrados y los más recientes. Quedan en `null` si no se
  /// pudieron cargar: son información extra y no bloquean el resumen.
  int? _totalCuidados;
  List<Cuidado>? _recientes;

  EstadoCarga<int> get estado => _estado;
  int? get totalCuidados => _totalCuidados;
  List<Cuidado>? get recientes => _recientes;

  /// Con [silencioso], el resumen actual se mantiene mientras llega la
  /// respuesta (al volver a Inicio desde otra pantalla).
  Future<void> cargar({bool silencioso = false}) async {
    final solicitud = ++_solicitud;
    if (!silencioso || _estado is! Datos<int>) _actualizar(const Cargando());
    EstadoCarga<int> resultado;

    // Las dos consultas van en paralelo.
    final cuidados = _cargarCuidados();
    try {
      final mascotas = await _repositorio.obtenerMascotas();
      resultado = mascotas.isEmpty ? const Vacio() : Datos(mascotas.length);
    } on Fallo catch (fallo) {
      resultado = ErrorCarga(fallo.mensaje);
    }
    final (total, recientes) = await cuidados;

    if (solicitud != _solicitud) return;
    _totalCuidados = total;
    _recientes = recientes;
    _estado = resultado;
    notifyListeners();
  }

  Future<(int?, List<Cuidado>?)> _cargarCuidados() async {
    try {
      return await (_cuidados.contar(), _cuidados.obtenerRecientes()).wait;
    } catch (_) {
      return (null, null);
    }
  }

  void _actualizar(EstadoCarga<int> estado) {
    if (_estado == estado) return;
    _estado = estado;
    notifyListeners();
  }

  @override
  void dispose() {
    _solicitud++;
    super.dispose();
  }
}
