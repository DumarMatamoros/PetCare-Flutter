import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/estado/estado_carga.dart';
import '../../../core/router/recargar_al_volver.dart';
import 'inicio_view.dart';
import 'inicio_view_model.dart';

class InicioScreen extends StatelessWidget {
  const InicioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final modelo = context.watch<InicioViewModel>();
    final estado = modelo.estado;
    return RecargarAlVolver(
      ruta: '/inicio',
      alVolver: modelo.cargar,
      child: InicioView(
        cargando: estado is Cargando<int>,
        error: estado is ErrorCarga<int> ? estado.mensaje : null,
        totalMascotas: estado is Datos<int> ? estado.valor : 0,
        onVerMascotas: () => context.go('/mascotas'),
        onRegistrarMascota: () => context.go('/mascotas/nueva'),
        onVerCatalogo: () => context.push('/tipos-cuidado'),
        onReintentar: modelo.cargar,
      ),
    );
  }
}
