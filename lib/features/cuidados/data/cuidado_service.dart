import 'package:supabase_flutter/supabase_flutter.dart';

/// Ejecuta en Supabase las consultas de cuidados.
class CuidadoService {
  CuidadoService(this._cliente);

  final SupabaseClient _cliente;

  Future<List<Map<String, dynamic>>> obtenerPorMascota(int mascotaId) async {
    return await _cliente
        .from('cuidados')
        .select('*, tipos_cuidado(nombre)')
        .eq('mascota_id', mascotaId)
        .order('fecha', ascending: false);
  }

  Future<List<Map<String, dynamic>>> obtenerRecientes(int limite) async {
    return await _cliente
        .from('cuidados')
        .select('*, tipos_cuidado(nombre), mascotas(nombre)')
        .order('fecha', ascending: false)
        .order('id', ascending: false)
        .limit(limite);
  }

  /// RLS deja ver solo los cuidados del usuario, así que cuenta los suyos.
  Future<int> contar() => _cliente.from('cuidados').count();

  Future<Map<String, dynamic>> registrar(Map<String, dynamic> datos) async {
    return await _cliente
        .from('cuidados')
        .insert(datos)
        .select('*, tipos_cuidado(nombre)')
        .single();
  }

  Future<void> eliminar(int id) async {
    await _cliente.from('cuidados').delete().eq('id', id);
  }
}
