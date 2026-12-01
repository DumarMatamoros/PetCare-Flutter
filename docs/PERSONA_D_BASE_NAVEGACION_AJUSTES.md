# PetCare Flutter — Proyecto base, navegación, sesión y Ajustes (Persona D)

## 1. Información general

- **Responsable:** Dumar Abdul Matamoros Pluas (Persona D)
- **Ramas:** el Paso 0 fue directo a `main`; Ajustes, en `feature/persona-d-ajustes` (PR #1); la revisión de la app integrada, en `fix/persona-d-pendientes` (PR #5) y `feature/persona-d-mejoras-medianas` (PR #6)
- **Módulo:** todo `core/`, contratos y modelos de `domain/`, `features/auth` (datos y sesión), router, Provider y `features/ajustes`

Este documento detalla la parte de Persona D del [plan técnico](plan-tecnico-implementacion.md). Lo que no aparece aquí (modelo de datos, reglas de arquitectura, forma de trabajo) está en el plan y no se repite.

**Estado:** todo fusionado en `main`: Paso 0, Ajustes (PR #1), las partes de Persona A, B y C (PR #2, #3 y #4) y la revisión de la app integrada (PR #5 y #6, sección 9). El flujo completo del Paso 2 del plan está comprobado en el emulador y las políticas de Supabase, con peticiones HTTP (sección 8). Solo falta confirmar el acceso del equipo al proyecto Supabase.

## 2. Qué hay que construir

### Paso 0 — Base compartida (bloquea a los demás)

- Dependencias en `pubspec.yaml`: `supabase_flutter`, `go_router`, `provider`, `flutter_secure_storage`, `shared_preferences`, `image_picker` y, para pruebas, `mocktail`.
- Proyecto Supabase: ejecutar el esquema SQL del plan, crear el bucket `fotos-mascotas`, desactivar "Confirm email" e invitar a los otros tres.
- `env.ejemplo.json` en el repo y `env.json` en `.gitignore`.
- Todo `core/`: configuración, fallos, `EstadoCarga`, router, almacén de sesión, tema y los widgets de error y vacío.
- Los cinco contratos de repositorio y los modelos `Usuario`, `Mascota`, `TipoCuidado`, `Cuidado` y `Preferencias`.
- `features/auth`: `AuthService`, `AuthRepositoryImpl` y `SesionViewModel`.
- `app_router.dart` con las diez rutas y una pantalla provisional en cada una.
- `app.dart` con el `MultiProvider`.
- Aviso al grupo cuando `main` compile y se pueda iniciar sesión contra Supabase.

### Paso 1 — Ajustes

- `PreferenciasRepositoryImpl` sobre `shared_preferences`.
- `AjustesViewModel` global y `AjustesScreen`: tema, orden de mascotas, orden del historial y botón "Cerrar sesión".
- Pruebas de `SesionViewModel` y del `redirect`.
- Apoyo a la integración de las otras tres ramas.

## 3. Archivos

### Raíz y configuración

- `lib/main.dart`: `Supabase.initialize(...)` con `AlmacenSesionSeguro` y `runApp`.
- `lib/app.dart`: `MultiProvider` + `MaterialApp.router`.
- `env.ejemplo.json`: `{"SUPABASE_URL": "", "SUPABASE_ANON_KEY": ""}`.
- `supabase/esquema.sql`: copia del SQL del plan.

### `lib/core/`

- `config/entorno.dart`: lee `SUPABASE_URL` y `SUPABASE_ANON_KEY` con `String.fromEnvironment`.
- `errores/fallo.dart`: `Fallo` con `mensaje`, y sus subclases `FalloRed`, `FalloSesion` y `FalloServidor`.
- `estado/estado_carga.dart`: `Cargando`, `Datos`, `Vacio`, `ErrorCarga`.
- `router/app_router.dart`: `GoRouter`, `redirect` y el `StatefulShellRoute` de las tres pestañas.
- `router/pantalla_no_encontrada.dart`: pantalla para rutas que no existen o con un id inválido. Reemplazó a las pantallas provisionales del Paso 0.
- `router/recargar_al_volver.dart`: vuelve a cargar una pestaña cuando se regresa a ella (las pestañas se mantienen montadas).
- `sesion/almacen_sesion_seguro.dart`: implementa `LocalStorage` del SDK con `flutter_secure_storage`.
- `tema/`: colores y tipografía, claro y oscuro.
- `utilidades/fecha_sql.dart` y `utilidades/formato.dart`: fecha para Postgres y textos para mostrar (`1 dic 2026`, `25,5 kg`, `3 años`).
- `widgets/vista_error.dart` y `widgets/vista_vacia.dart`: mensaje + botón "Reintentar", y mensaje + acción opcional.
- `widgets/confirmar_descartar.dart`: diálogo "¿Descartar cambios?" de los formularios.

### `lib/features/`

- `auth/domain/`: `auth_repository.dart`, `usuario.dart`.
- `auth/data/`: `auth_service.dart`, `auth_repository_impl.dart`.
- `auth/presentation/sesion_view_model.dart`.
- `mascotas/domain/`: `mascota.dart`, `mascota_repository.dart`.
- `tipos_cuidado/domain/`: `tipo_cuidado.dart`, `tipo_cuidado_repository.dart`.
- `cuidados/domain/`: `cuidado.dart`, `cuidado_repository.dart`.
- `ajustes/domain/`: `preferencias.dart`, `preferencias_repository.dart`.
- `ajustes/data/preferencias_repository_impl.dart`.
- `ajustes/presentation/`: `ajustes_view_model.dart`, `ajustes_screen.dart`.

### Pruebas

- `test/features/auth/sesion_view_model_test.dart`
- `test/core/router/redirect_test.dart`
- `test/features/ajustes/ajustes_view_model_test.dart`
- `test/features/ajustes/preferencias_repository_impl_test.dart`
- `test/core/utilidades/formato_test.dart`

## 4. Modelos que usan todos

| Modelo | Campos |
|---|---|
| `Usuario` | `id: String`, `correo: String` |
| `Mascota` | `id: int?`, `nombre`, `especie`, `raza`, `fechaNacimiento: DateTime?`, `sexo`, `pesoKg: double?`, `fotoPath: String?` |
| `TipoCuidado` | `id: int`, `nombre: String` |
| `Cuidado` | `id: int?`, `mascotaId: int`, `tipoCuidadoId: int`, `tipoNombre: String`, `mascotaNombre: String`, `fecha: DateTime`, `notas: String?` |
| `Preferencias` | `tema: Tema`, `ordenMascotas: OrdenMascotas`, `ordenHistorial: OrdenHistorial` |

- `id` es `null` mientras el registro no se ha guardado; Supabase lo genera.
- `usuario_id` no aparece en los modelos: la base lo rellena sola con `auth.uid()`.
- Cada modelo lleva `fromMap` y `toMap` para convertir entre los nombres de Dart (`pesoKg`) y los de la tabla (`peso_kg`).
- Los enums son los de la app nativa: `Tema { claro, oscuro }`, `OrdenMascotas { nombre, masReciente }`, `OrdenHistorial { masReciente, masAntiguo }`.

## 5. Puntos clave

- **Sesión.** `SesionViewModel` se suscribe a `cambiosDeSesion` y llama a `notifyListeners()` en cada cambio. El router lo usa como `refreshListenable`, así que nadie navega a mano después de iniciar o cerrar sesión.
- **`redirect` en una función aparte.** Una función `String? redirigir({required bool haySesion, required String ruta})` se puede probar sin montar widgets.
- **Orden de las rutas.** `/mascotas/nueva` se declara antes que `/mascotas/:id`; si no, `nueva` se interpreta como un id.
- **Parámetros.** El router convierte `:id` a `int` y lo entrega al ViewModel al crearlo. Las pantallas no leen parámetros de la ruta.
- **Fallos.** `AuthRepositoryImpl` convierte `AuthException` en `FalloSesion` y los errores de red en `FalloRed`, con mensajes en español ("Correo o contraseña incorrectos", "Sin conexión a internet"). Sirve de ejemplo para los `RepositorioImpl` de B y C.
- **Ajustes.** `AjustesViewModel` es global porque `MaterialApp` lee el tema, y las listas de B y C leen el orden. Si un valor guardado no coincide con ninguna opción, se usa el valor por defecto.
- **Cerrar sesión** no borra las preferencias: tema y orden son del teléfono, no de la cuenta.

## 6. Integración con el equipo

- **Persona A (Josue):** usa `AuthRepository` para registrar e iniciar sesión. La barra lateral para pantallas anchas se hace en el widget de pestañas de `app_router.dart`; avisar antes de tocarlo.
- **Persona B (Marcelo):** implementa `MascotaRepository` y lo registra en `app.dart` en lugar del provisional. Lee `ordenMascotas` de `AjustesViewModel`.
- **Persona C (Yimmi):** implementa `TipoCuidadoRepository` y `CuidadoRepository`. Lee `ordenHistorial` de `AjustesViewModel`.
- Hasta que B y C fusionaron sus implementaciones, `app.dart` registraba repositorios provisionales que lanzaban `FalloServidor('Pendiente')`. Ya se eliminaron.

## 7. Pruebas

Con `mocktail`:

1. `SesionViewModel`: sin usuario, `haySesion` es falso; cuando el stream emite un usuario pasa a verdadero y notifica; cuando emite `null` vuelve a falso.
2. `redirigir`: sin sesión, `/mascotas` devuelve `/sign-in`; con sesión, `/sign-in` y `/sign-up` devuelven `/inicio`; con sesión, `/mascotas` devuelve `null`.

Manual, antes de avisar al grupo: registrar una cuenta desde una pantalla provisional o desde el panel de Supabase, iniciar sesión, cerrar la app y comprobar que al reabrirla sigue la sesión.

## 8. Estado de verificación

| Verificación | Estado |
|---|---|
| `flutter analyze` sin errores | Hecho |
| `flutter test` en verde | Hecho: 108 pruebas en todo el proyecto; 22 de ellas son de esta parte (`SesionViewModel`, `redirigir`, `AjustesViewModel`, `PreferenciasRepositoryImpl`) |
| Verificación automática en cada PR | Hecho: GitHub Actions corre `flutter analyze` y `flutter test` (`.github/workflows/verificar.yml`); pasó en los PR #5 y #6 y en `main` |
| Esquema SQL ejecutado y bucket creado | Hecho: las tres tablas responden, RLS oculta los datos sin sesión y la política `cuidados propios` corregida está aplicada |
| Un usuario no puede registrar cuidados en mascotas ajenas | Hecho: probado por la API con dos cuentas; Supabase responde 403 (`42501`) |
| Registrar un cuidado y borrarlo en cascada con su mascota | Hecho: el cuidado se registra y, al borrar la mascota, su historial queda vacío (pendiente que dejó el PR #4) |
| Sin token, la API no devuelve datos | Hecho: las tres tablas responden con listas vacías |
| Equipo invitado al proyecto Supabase y al repositorio | Repositorio: hecho (Josue, Marcelo y Yimmi son colaboradores). Supabase: por confirmar |
| La app arranca con `env.json` y conecta con Supabase | Hecho: en el emulador, Sign up crea la cuenta y entra a Inicio; con contraseña incorrecta muestra "Correo o contraseña incorrectos" |
| Las diez rutas abren su pantalla | Hecho: con las pantallas reales de todos; `/tipos-cuidado` se abre sin pestañas, como está previsto |
| Sin sesión, las rutas protegidas llevan a `/sign-in` | Hecho: sin sesión la app abre en Sign in; también cubierto por las pruebas de `redirigir` |
| La sesión se restaura al reabrir la app | Hecho: tras forzar el cierre del proceso, la app vuelve a abrir en Inicio sin pedir sesión |
| Ajustes: tema y órdenes se guardan y se aplican | Hecho: el tema oscuro y los dos órdenes se mantienen al reabrir la app y al volver a iniciar sesión |
| Cerrar sesión vuelve a `/sign-in` | Hecho: "Cancelar" no cierra la sesión; confirmar lleva a Sign in |
| Registrar una mascota con foto y verla en la lista y en Supabase | Hecho: foto tomada con la cámara; queda en `fotos-mascotas/<usuario>/` y se ve en el detalle |
| Catálogo de tipos y registrar un cuidado que aparece al volver | Hecho: también se actualiza la actividad reciente de Inicio |
| Modo avión en la lista de mascotas | Hecho: muestra "Sin conexión a internet"; reintentar sin red mantiene el aviso; al volver la red, "Reintentar" carga la lista |
| Una segunda cuenta no ve las mascotas de la primera | Hecho: en el emulador, la segunda cuenta ve "Aún no tienes mascotas" en Inicio y en la lista; al volver a la primera, su mascota sigue ahí |
| Girar el teléfono sin desbordes | Hecho: Inicio y detalle en horizontal en el emulador, con la barra lateral; lista y formulario cubiertos por la prueba automática de Persona A (horizontal con letra al 200 %) |

## 9. Revisión de la app integrada (PR #5 y #6)

Después de integrar las cuatro partes se revisó todo el código y se recorrió la app en el emulador. Se corrigió:

- **Seguridad:** la política `cuidados propios` permitía registrar cuidados en mascotas ajenas. Se corrigió en Supabase, en `supabase/esquema.sql` y en el plan técnico.
- **Errores:** la lista de mascotas no se actualizaba al registrar desde Inicio; el catálogo salía al revés (`order()` es descendente por defecto); los textos del sistema estaban en inglés; eliminar una mascota mostraba error si fallaba solo el borrado de su foto; el formulario de cuidado lanzaba una excepción si se cerraba antes de cargar los tipos; las fotos PNG se subían como `.jpg`; al editar no se veía la foto actual.
- **Mejoras:** mensajes de confirmación, aviso al descartar cambios, selector de sexo, atajos de especie, edad, deslizar para actualizar, foto con la cámara, actividad reciente en Inicio y verificación automática de cada PR.

El detalle de cada cambio, y lo que tocó del código de cada integrante, está en la descripción de los PR #5 y #6.
