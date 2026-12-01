import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Encapsula el acceso del módulo a Supabase y a Storage.
class MascotaService {
  MascotaService(this._cliente);
  final SupabaseClient _cliente;
  static const _bucket = 'fotos-mascotas';

  Future<List<Map<String, dynamic>>> listar() async =>
      await _cliente.from('mascotas').select();

  Future<Map<String, dynamic>> obtener(int id) =>
      _cliente.from('mascotas').select().eq('id', id).single();

  Future<Map<String, dynamic>> guardar(Map<String, dynamic> datos, int? id) =>
      id == null
      ? _cliente.from('mascotas').insert(datos).select().single()
      : _cliente.from('mascotas').update(datos).eq('id', id).select().single();

  Future<void> eliminar(int id) async {
    await _cliente.from('mascotas').delete().eq('id', id);
  }

  Future<String> subirFoto(XFile foto) async {
    final usuario = _cliente.auth.currentUser;
    if (usuario == null) throw StateError('No hay una sesión activa');
    final (extension, tipo) = _formato(foto);
    final ruta =
        '${usuario.id}/${DateTime.now().microsecondsSinceEpoch}.$extension';
    await _cliente.storage
        .from(_bucket)
        .uploadBinary(
          ruta,
          await foto.readAsBytes(),
          fileOptions: FileOptions(contentType: tipo),
        );
    return ruta;
  }

  /// Extensión y tipo MIME según el archivo elegido; JPEG si no se reconoce.
  static (String, String) _formato(XFile foto) {
    final nombre = foto.name.toLowerCase();
    if (nombre.endsWith('.png')) return ('png', 'image/png');
    if (nombre.endsWith('.webp')) return ('webp', 'image/webp');
    if (nombre.endsWith('.gif')) return ('gif', 'image/gif');
    return ('jpg', 'image/jpeg');
  }

  Future<void> eliminarFoto(String ruta) async {
    await _cliente.storage.from(_bucket).remove([ruta]);
  }

  Future<String> urlFoto(String ruta) =>
      _cliente.storage.from(_bucket).createSignedUrl(ruta, 3600);
}
