import 'package:flutter/material.dart';

/// Pregunta si se descartan los cambios de un formulario. Devuelve `true` si
/// el usuario elige descartarlos.
Future<bool> confirmarDescartar(BuildContext context) async {
  final descartar = await showDialog<bool>(
    context: context,
    builder: (dialogo) => AlertDialog(
      title: const Text('¿Descartar cambios?'),
      content: const Text('Los datos que escribiste no se guardarán.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogo).pop(false),
          child: const Text('Seguir editando'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogo).pop(true),
          child: const Text('Descartar'),
        ),
      ],
    ),
  );
  return descartar ?? false;
}
