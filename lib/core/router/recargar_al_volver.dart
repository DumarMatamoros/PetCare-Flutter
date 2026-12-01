import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Llama a [alVolver] cada vez que [ruta] vuelve a ser la pantalla visible.
///
/// Las pestañas se mantienen montadas (`StatefulShellRoute.indexedStack`), así
/// que una lista no se entera de los cambios hechos en otra pantalla. Pasa,
/// por ejemplo, al registrar una mascota desde Inicio o al volver de un
/// formulario.
class RecargarAlVolver extends StatefulWidget {
  const RecargarAlVolver({
    super.key,
    required this.ruta,
    required this.alVolver,
    required this.child,
  });

  final String ruta;
  final VoidCallback alVolver;
  final Widget child;

  @override
  State<RecargarAlVolver> createState() => _RecargarAlVolverState();
}

class _RecargarAlVolverState extends State<RecargarAlVolver> {
  GoRouterDelegate? _delegado;
  bool _visible = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final delegado = GoRouter.of(context).routerDelegate;
    if (identical(delegado, _delegado)) return;
    _delegado?.removeListener(_alNavegar);
    _delegado = delegado;
    _visible = _esVisible(delegado);
    delegado.addListener(_alNavegar);
  }

  bool _esVisible(GoRouterDelegate delegado) {
    final rutas = delegado.currentConfiguration;
    return rutas.isNotEmpty && rutas.last.matchedLocation == widget.ruta;
  }

  void _alNavegar() {
    final visible = _esVisible(_delegado!);
    final regresa = visible && !_visible;
    _visible = visible;
    if (!regresa) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _visible) widget.alVolver();
    });
  }

  @override
  void dispose() {
    _delegado?.removeListener(_alNavegar);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
