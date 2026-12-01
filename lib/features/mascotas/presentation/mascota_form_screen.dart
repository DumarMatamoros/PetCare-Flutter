import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/estado/estado_carga.dart';
import '../../../core/utilidades/formato.dart';
import '../../../core/widgets/confirmar_descartar.dart';
import '../../../core/widgets/vista_error.dart';
import '../domain/mascota.dart';
import '../domain/mascota_repository.dart';
import 'mascota_form_view_model.dart';

/// Especies que se ofrecen como atajo; se puede escribir cualquier otra.
const especiesSugeridas = ['Perro', 'Gato', 'Ave', 'Conejo'];

/// Opciones de sexo. La cadena vacía es "Sin especificar".
const opcionesSexo = ['Macho', 'Hembra'];

/// Convierte lo guardado antes como texto libre ("hembra", "M") a una opción.
/// Si no se reconoce, se conserva tal cual para no perder el dato.
String normalizarSexo(String valor) {
  final limpio = valor.trim().toLowerCase();
  if (limpio == 'macho' || limpio == 'm') return 'Macho';
  if (limpio == 'hembra' || limpio == 'h') return 'Hembra';
  return valor.trim();
}

class MascotaFormScreen extends StatefulWidget {
  const MascotaFormScreen({super.key});
  @override
  State<MascotaFormScreen> createState() => _MascotaFormScreenState();
}

class _MascotaFormScreenState extends State<MascotaFormScreen> {
  final nombre = TextEditingController();
  final especie = TextEditingController();
  final raza = TextEditingController();
  final peso = TextEditingController();
  String sexo = '';
  DateTime? fecha;
  XFile? foto;
  Uint8List? fotoBytes;
  Mascota? original;
  bool cargado = false;
  String? errorPeso;

  /// URL de la foto que ya tiene la mascota, para mostrarla al editar.
  Future<String?>? _urlFotoActual;

  /// Estado del formulario al abrirlo, para saber si hay cambios sin guardar.
  String? _firmaInicial;

  @override
  void initState() {
    super.initState();
    // Los chips de especie se marcan según lo escrito.
    especie.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    nombre.dispose();
    especie.dispose();
    raza.dispose();
    peso.dispose();
    super.dispose();
  }

  void _rellenar(Mascota m) {
    original = m;
    nombre.text = m.nombre;
    especie.text = m.especie;
    raza.text = m.raza;
    sexo = normalizarSexo(m.sexo);
    peso.text = m.pesoKg == null
        ? ''
        : pesoLegible(m.pesoKg!).replaceAll(' kg', '');
    fecha = m.fechaNacimiento;
    if (m.fotoPath != null) {
      // Se llama desde `build`, donde `context.read` no está permitido.
      _urlFotoActual = Provider.of<MascotaRepository>(
        context,
        listen: false,
      ).urlDeFoto(m);
    }
    cargado = true;
  }

  String _firma() => [
    nombre.text.trim(),
    especie.text.trim(),
    raza.text.trim(),
    sexo,
    peso.text.trim(),
    fecha?.toIso8601String() ?? '',
    foto?.path ?? '',
  ].join('|');

  bool get _hayCambios => _firmaInicial != null && _firma() != _firmaInicial;

  /// Pregunta si la foto sale de la cámara o de la galería.
  Future<void> _elegirFoto() async {
    final origen = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (hoja) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Tomar foto'),
              onTap: () => Navigator.of(hoja).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Elegir de la galería'),
              onTap: () => Navigator.of(hoja).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (origen != null) await _tomarFoto(origen);
  }

  Future<void> _tomarFoto(ImageSource origen) async {
    try {
      final elegida = await ImagePicker().pickImage(
        source: origen,
        maxWidth: 1024,
        imageQuality: 70,
      );
      if (elegida != null) {
        final bytes = await elegida.readAsBytes();
        if (mounted) {
          setState(() {
            foto = elegida;
            fotoBytes = bytes;
          });
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo obtener la foto')),
        );
      }
    }
  }

  Future<void> _seleccionarFecha() async {
    final ahora = DateTime.now();
    final elegida = await showDatePicker(
      context: context,
      initialDate: fecha ?? ahora,
      firstDate: DateTime(1900),
      lastDate: ahora,
    );
    if (mounted && elegida != null) setState(() => fecha = elegida);
  }

  Future<void> _guardar() async {
    final textoPeso = peso.text.trim().replaceAll(',', '.');
    final pesoNumero = textoPeso.isEmpty ? null : double.tryParse(textoPeso);
    setState(
      () => errorPeso = textoPeso.isNotEmpty && pesoNumero == null
          ? 'Ingresa un peso válido'
          : null,
    );
    if (errorPeso != null) return;
    final mascota = Mascota(
      id: original?.id,
      nombre: nombre.text.trim(),
      especie: especie.text.trim(),
      raza: raza.text.trim(),
      sexo: sexo,
      pesoKg: pesoNumero,
      fechaNacimiento: fecha,
      fotoPath: original?.fotoPath,
    );
    final vm = context.read<MascotaFormViewModel>();
    final exito = await vm.guardar(mascota, fotoNueva: foto);
    if (!mounted || !exito) return;
    // El mensaje sale en la pantalla a la que se vuelve.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          vm.id == null ? 'Mascota registrada' : 'Cambios guardados',
        ),
      ),
    );
    context.pop();
  }

  Future<void> _alSalir(bool salio, Object? _) async {
    if (salio) return;
    if (await confirmarDescartar(context) && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MascotaFormViewModel>();
    if (vm.id != null && !cargado) {
      final estado = vm.estado;
      if (estado is Datos<Mascota>) {
        _rellenar(estado.valor);
      } else {
        return Scaffold(
          appBar: AppBar(title: const Text('Editar mascota')),
          body: estado is ErrorCarga<Mascota>
              ? VistaError(mensaje: estado.mensaje, alReintentar: vm.cargar)
              : const Center(child: CircularProgressIndicator()),
        );
      }
    }
    _firmaInicial ??= _firma();

    return PopScope(
      // Si hay cambios, "Atrás" pregunta antes de descartarlos.
      canPop: !_hayCambios || vm.guardando,
      onPopInvokedWithResult: _alSalir,
      child: Scaffold(
        appBar: AppBar(
          title: Text(vm.id == null ? 'Registrar mascota' : 'Editar mascota'),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Center(
                  child: FutureBuilder<String?>(
                    future: _urlFotoActual,
                    builder: (context, url) {
                      final ImageProvider? imagen = fotoBytes != null
                          ? MemoryImage(fotoBytes!)
                          : url.data != null
                          ? NetworkImage(url.data!)
                          : null;
                      return CircleAvatar(
                        radius: 45,
                        foregroundImage: imagen,
                        child: const Icon(Icons.pets, size: 40),
                      );
                    },
                  ),
                ),
                TextButton.icon(
                  onPressed: vm.guardando ? null : _elegirFoto,
                  icon: const Icon(Icons.add_a_photo_outlined),
                  label: Text(
                    foto != null || original?.fotoPath != null
                        ? 'Cambiar foto'
                        : 'Agregar foto',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: nombre,
                  onChanged: (_) => setState(() {}),
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'Nombre *',
                    errorText: vm.errores['nombre'],
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: especie,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'Especie *',
                    errorText: vm.errores['especie'],
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final opcion in especiesSugeridas)
                      ChoiceChip(
                        label: Text(opcion),
                        selected:
                            especie.text.trim().toLowerCase() ==
                            opcion.toLowerCase(),
                        onSelected: (_) => especie.text = opcion,
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: raza,
                  onChanged: (_) => setState(() {}),
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Raza'),
                ),
                const SizedBox(height: 16),
                Text('Sexo', style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final opcion in [
                      ...opcionesSexo,
                      // Un valor antiguo que no coincide se sigue mostrando.
                      if (sexo.isNotEmpty && !opcionesSexo.contains(sexo)) sexo,
                    ])
                      ChoiceChip(
                        label: Text(opcion),
                        selected: sexo == opcion,
                        onSelected: (_) => setState(() => sexo = opcion),
                      ),
                    ChoiceChip(
                      label: const Text('Sin especificar'),
                      selected: sexo.isEmpty,
                      onSelected: (_) => setState(() => sexo = ''),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: peso,
                  onChanged: (_) => setState(() {}),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Peso (kg)',
                    errorText: errorPeso ?? vm.errores['pesoKg'],
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  onTap: _seleccionarFecha,
                  title: const Text('Fecha de nacimiento'),
                  subtitle: Text(
                    fecha == null
                        ? 'Sin fecha'
                        : '${fechaLegible(fecha!)} · ${edadLegible(fecha!)}',
                  ),
                  trailing: IconButton(
                    tooltip: 'Elegir fecha de nacimiento',
                    onPressed: _seleccionarFecha,
                    icon: const Icon(Icons.calendar_today),
                  ),
                ),
                if (fecha != null)
                  TextButton(
                    onPressed: () => setState(() => fecha = null),
                    child: const Text('Quitar fecha'),
                  ),
                if (vm.error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      vm.error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: vm.guardando ? null : _guardar,
                  child: Text(vm.guardando ? 'Guardando…' : 'Guardar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
