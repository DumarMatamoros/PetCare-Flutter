import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/vista_vacia.dart';

/// Se muestra cuando la ruta no existe o su id no es válido.
class PantallaNoEncontrada extends StatelessWidget {
  const PantallaNoEncontrada({
    super.key,
    required this.titulo,
    required this.mensaje,
    required this.textoAccion,
    required this.rutaAccion,
  });

  final String titulo;
  final String mensaje;
  final String textoAccion;
  final String rutaAccion;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: VistaVacia(
        mensaje: mensaje,
        icono: Icons.search_off,
        textoAccion: textoAccion,
        alAccionar: () => context.go(rutaAccion),
      ),
    );
  }
}
