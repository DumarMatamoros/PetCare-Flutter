## 7. Pruebas

### Automatizadas

Se utilizan repositorios simulados con `mocktail`.

Pruebas de `DetalleMascotaViewModel`:

1. La carga pasa de `Cargando` a `Datos` y devuelve la mascota y sus cuidados.
2. Un fallo de red produce `ErrorCarga`; al reintentar correctamente, pasa de `Cargando` a `Datos`.
3. Eliminar un cuidado llama al repositorio y actualiza el historial.
4. Eliminar la mascota utiliza su identificador.

Pruebas de `CuidadoFormViewModel`:

1. Sin tipo seleccionado, muestra el error y no registra.
2. Con datos válidos, registra una vez con los identificadores, fecha y notas correctos.
3. Si registrar falla, conserva el mensaje de error y termina el estado de guardado.

Resultado después de modificar la foto del detalle y completar la prueba de recuperación:

- `flutter analyze`: `No issues found!`.
- `flutter test`: 92 pruebas aprobadas.

Las 92 pruebas corresponden al conjunto del proyecto.

### Manuales realizadas en un teléfono Android

1. El catálogo muestra los cuatro tipos de cuidado.
2. Registrar un cuidado vuelve al detalle y actualiza el historial.
3. El historial respeta el orden por fecha seleccionado en Ajustes.
4. Cancelar la eliminación de un cuidado lo conserva.
5. Confirmar la eliminación retira el cuidado; al salir y volver a entrar, continúa eliminado y los demás permanecen.
6. Sin conexión, el detalle muestra un error; al recuperar internet y pulsar “Reintentar”, carga los datos.
7. Cancelar la eliminación de una mascota la conserva.
8. Confirmar la eliminación de una mascota con cuidados vuelve a la lista y la mascota desaparece.
9. Una segunda cuenta no muestra la mascota de la primera. Al regresar a la primera cuenta, su mascota y su cuidado siguen disponibles.
10. Una mascota sin cuidados muestra sus datos y el mensaje “Aún no hay cuidados registrados”.
11. La foto del detalle aparece circular. “Ver foto completa” permite verla sin recortes y cerrar la ventana.
12. Sin conexión, el catálogo muestra un error; al recuperar internet y reintentar, aparecen los cuatro tipos.
13. Si se abre el formulario de cuidado sin conexión, falla la carga de tipos. Al recuperar internet y reintentar, aparece el formulario con los tipos disponibles.

La separación entre cuentas se comprobó desde la app y, además, con peticiones HTTP directas (ver la sección siguiente).

### Comprobaciones en Supabase (hechas por Dumar)

Yimmi no dispone de acceso al panel administrativo del proyecto, así que Dumar las hizo con peticiones HTTP a la API de Supabase, usando dos cuentas de prueba:

- **Cuidado registrado:** un cuidado creado con la sesión de la cuenta A aparece en la tabla `cuidados` con su `usuario_id`, `mascota_id`, tipo y fecha.
- **Borrado en cascada:** al eliminar la mascota, la consulta de sus cuidados devuelve una lista vacía.
- **Sin sesión:** las tres tablas responden, pero devuelven listas vacías: RLS no muestra datos sin token.
- **Con otra cuenta:** la cuenta A no puede registrar un cuidado en una mascota de la cuenta B; Supabase responde 403 (`new row violates row-level security policy`). Esta prueba encontró que la política `cuidados propios` original lo permitía; se corrigió en Supabase y en `supabase/esquema.sql` (PR #5).

Los datos de prueba se borraron después de cada comprobación.

## 8. Estado de verificación

| Verificación | Estado |
|---|---|
| `flutter analyze` sin errores | Hecho: `No issues found!` |
| `flutter test` en verde | Hecho: 92 pruebas del proyecto aprobadas |
| Catálogo muestra los cuatro tipos | Hecho: comprobado en teléfono Android |
| Detalle muestra los datos y la foto de la mascota | Hecho |
| Foto circular y apertura de la imagen completa | Hecho: comprobado en el teléfono |
| Registrar un cuidado y verlo en el historial | Hecho: actualización al regresar comprobada |
| Ver el cuidado registrado en Supabase | Hecho por Dumar: comprobado con la API |
| Eliminar un cuidado | Hecho: cancelación, confirmación y comprobación al volver a entrar |
| Eliminar mascota con confirmación | Hecho: cancelación, eliminación y regreso a la lista |
| Borrado en cascada de los cuidados de la mascota eliminada | Hecho por Dumar: tras eliminar la mascota, sus cuidados ya no existen |
| Orden del historial según Ajustes | Hecho: comprobado con fechas diferentes |
| Transición de carga a datos en el detalle | Hecho: cubierta por prueba automatizada |
| Historial vacío conserva los datos de la mascota | Hecho: muestra “Aún no hay cuidados registrados” |
| Error de red y reintento en el detalle | Hecho: comprobación manual y prueba automatizada de recuperación |
| Error de red y reintento en el catálogo | Hecho: comprobado en el teléfono |
| Error de red y reintento al cargar los tipos del formulario | Hecho: comprobado en el teléfono |
| Separación de datos entre cuentas desde la app | Hecho: comprobado con dos cuentas |
| Autorización mediante peticiones HTTP con y sin token | Hecho por Dumar: sin token no se ve nada; con otra cuenta, 403 |