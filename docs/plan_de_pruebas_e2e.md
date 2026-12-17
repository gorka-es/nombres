# Plan de Pruebas E2E (End-to-End) — Proyecto `nombres`

Documento técnico de especificación de casos de prueba E2E automatizables (`integration_test`) para el equipo de desarrollo.

> **Nota sobre alcance y visibilidad de código:** Este plan se ha diseñado a partir de los flujos, contratos y fragmentos de código visibles en el repositorio de análisis (`AccesoScreen`, `InicioScreen`, `NombresGuardadosScreen`, `ComparacionCoincidenciasScreen`, `InvitacionPartidaDialog`, `SeleccionNombresScreen`, `EleccionesSupabaseRepository`, `PartidasSupabaseRepository`, etc.). Antes de ejecutar la suite completa, el equipo de desarrollo deberá verificar los selectores (`Key` / textos exactos) y firmas de inyección sobre el código fuente completo.

## Checklist de Progreso de Implementación

### Bloque A — Acceso, Perfil y Ciclo de Vida de Sesión

* [ ] `E2E-01` — `E2E_acceso_muestra_pantalla_acceso_sin_sesion`
* [ ] `E2E-02` — `E2E_acceso_bloquea_doble_envio_y_muestra_error_oauth`
* [ ] `E2E-03` — `E2E_perfil_redirige_si_nombre_nulo_o_espacios`
* [ ] `E2E-04` — `E2E_perfil_valida_vacio_y_avanza_tras_guardar`
* [ ] `E2E-05` — `E2E_sesion_error_obtener_perfil_permite_reintentar`
* [ ] `E2E-06` — `E2E_sesion_error_cargar_partidas_o_elecciones_reintenta`
* [ ] `E2E-07` — `E2E_sesion_limpia_cache_al_cambiar_usuario_o_salir`
* [ ] `E2E-08` — `E2E_cerrar_sesion_cancela_o_recupera_si_falla`

### Bloque B — Gestión de Partidas

* [ ] `E2E-09` — `E2E_inicio_muestra_estado_vacio_sin_partidas`
* [ ] `E2E-10` — `E2E_inicio_lista_partidas_y_reintenta_ante_fallo`
* [ ] `E2E-11` — `E2E_nueva_partida_cancela_en_genero_o_unisex`
* [ ] `E2E-12` — `E2E_nueva_partida_crea_con_nombre_manual_o_automatico`
* [ ] `E2E-13` — `E2E_eliminar_partida_requiere_confirmacion_y_actualiza`
* [ ] `E2E-14` — `E2E_partida_compartida_oculta_acciones_de_propietario`

### Bloque C — Selección de Nombres, Elecciones y Nombres Guardados

* [ ] `E2E-15` — `E2E_seleccion_carga_catalogo_y_excluye_descartados`
* [ ] `E2E-16` — `E2E_elecciones_registra_me_gusta_favorito_y_no_degrada`
* [ ] `E2E-17` — `E2E_seleccion_pasa_a_segunda_vuelta_con_seleccionados`
* [ ] `E2E-18` — `E2E_seleccion_maneja_catalogo_vacio_o_error_de_carga`
* [ ] `E2E-19` — `E2E_guardados_muestra_secciones_coincidencias_y_estados`
* [ ] `E2E-20` — `E2E_guardados_permite_cambiar_o_eliminar_eleccion_por_gesto`

### Bloque D — Invitaciones, Unirse a Partida y Sincronización

* [ ] `E2E-21` — `E2E_invitacion_carga_copia_y_regenera_codigo`
* [ ] `E2E-22` — `E2E_invitacion_revoca_tras_confirmacion_y_maneja_error`
* [ ] `E2E-23` — `E2E_unirse_partida_valida_codigo_y_reporta_falta_deps`
* [ ] `E2E-24` — `E2E_realtime_actualiza_guardados_y_coincidencias_sin_colision`

---

## 1. Riesgos Técnicos y Puntos Frágiles a Cubrir en E2E

1. **Dependencia de `Supabase.instance` y sesión OAuth externa (Bloqueante):**
   * `MiAplicacion` y los repositorios de producción acceden a `Supabase.instance` / `Supabase.instance.client`. Si no se inicializa Supabase o no se inyectan dependencias controladas mediante `AppDependencies`, los tests lanzan `AssertionError: You must initialize the supabase instance before calling Supabase.instance`.
   * El flujo real de Google OAuth abre ventanas externas del navegador/SO; la suite E2E debe ejecutarse contra un entorno de pruebas controlado o con repositorios/sesión inyectados para evitar bloqueos y contaminar datos reales.
2. **Invalidación de futuros cacheados y cambio de usuario (Bloqueante):**
   * `MiAplicacion` mantiene futuros en memoria (`_perfilFuture`, `_partidasFuture`) y escucha `cambiosAutenticacion`. Un cambio de `usuarioId` o cierre de sesión debe invalidar por completo el estado previo.
3. **Reglas de negocio en elecciones y protección de favoritos (Bloqueante):**
   * `EleccionesSupabaseRepository.guardarEleccion` impide degradar un estado `favorito` a `meGusta`, mientras que `actualizarEleccion` sí permite modificarlo.
   * `obtenerEleccionesCompartidas` solo debe devolver nombres con al menos un voto positivo (`meGusta` o `favorito`) y exigir una lista no vacía de participantes desde la RPC `obtener_participantes_partida`.
4. **Concurrencia entre actualizaciones Realtime y acciones de usuario (Funcional):**
   * `NombresGuardadosScreen` y `ComparacionCoincidenciasScreen` escuchan cambios de elecciones y posponen recargas mediante `_recargaPendiente` si `_cargandoDatos` o `_procesandoAccion` están activos. Debe verificarse que no se pierdan actualizaciones ni se produzcan bucles o bloqueos.
5. **Gestos de deslizamiento y umbrales en `TarjetaDeslizable` (Funcional / Borde):**
   * Las acciones requieren superar el 45 % del ancho o alto de pantalla (`umbralAccion`), ignorando velocidad insuficiente. Un arrastre cancelado o por debajo del umbral debe devolver la tarjeta al centro y limpiar la captura de fractura sin disparar `onSwipe`.
6. **Permisos de propietario vs. participante y confirmaciones destructivas (Funcional):**
   * En partidas compartidas (`creadorId != usuarioId`) deben ocultarse acciones exclusivas del creador (y en `PartidasSupabaseRepository.eliminarPartida` se valida `creadorId == usuarioId`).
   * Tanto eliminar partida como revocar invitación exigen confirmación explícita en diálogo modal antes de ejecutar la acción.

---

## 2. Especificación Detallada de Casos de Prueba E2E

### Bloque A — Acceso, Perfil y Ciclo de Vida de Sesión

#### `E2E-01` — `E2E_acceso_muestra_pantalla_acceso_sin_sesion`
* **Severidad:** Bloqueante
* **Módulos involucrados:** `MiAplicacion`, `AccesoScreen`, `AuthRepository`
* **Precondición:** La aplicación inicia con `estaAutenticado == false` y `usuarioId == null`.
* **Acción / Entrada:** Arrancar la aplicación y esperar el primer renderizado estable.
* **Resultado esperado:**
  * Se muestra `AccesoScreen` con el texto `'Bienvenido'` y el botón `'Continuar con Google'`.
  * No se realizan llamadas a `obtenerNombrePerfil()` ni se cargan partidas.

#### `E2E-02` — `E2E_acceso_bloquea_doble_envio_y_muestra_error_oauth`
* **Severidad:** Bloqueante
* **Módulos involucrados:** `AccesoScreen`, `AuthRepository`
* **Precondición:** Usuario en `AccesoScreen`. `iniciarSesionConGoogle()` configurado primero con latencia y luego lanzando excepción.
* **Acción / Entrada:** Pulsar `'Continuar con Google'` dos veces seguidas durante la carga; posteriormente simular fallo de OAuth.
* **Resultado esperado:**
  * Durante la espera, el botón queda deshabilitado (`onPressed == null`), muestra `CircularProgressIndicator` y el texto `'Conectando...'`, ejecutando una única llamada de inicio de sesión.
  * Al fallar, se restaura el botón `'Continuar con Google'` y se muestra el mensaje de error en pantalla.

#### `E2E-03` — `E2E_perfil_redirige_si_nombre_nulo_o_espacios`
* **Severidad:** Bloqueante
* **Módulos involucrados:** `MiAplicacion`, `PerfilScreen`, `AuthRepository`
* **Precondición:** Usuario autenticado (`estaAutenticado == true`), pero `obtenerNombrePerfil()` devuelve `null`, `""` o `"   "`.
* **Acción / Entrada:** Arrancar la aplicación con la sesión activa.
* **Resultado esperado:**
  * La aplicación bloquea el acceso a `InicioScreen` y redirige obligatoriamente a `PerfilScreen` (`'¡Bienvenido!'` / `'¿Cómo te llamas?'`).

#### `E2E-04` — `E2E_perfil_valida_vacio_y_avanza_tras_guardar`
* **Severidad:** Funcional
* **Módulos involucrados:** `PerfilScreen`, `MiAplicacion`, `AuthRepository`
* **Precondición:** Usuario autenticado en `PerfilScreen`.
* **Acción / Entrada:** Intentar guardar con el campo vacío o solo con espacios (`"   "`); después introducir `"  Laura  "` y confirmar.
* **Resultado esperado:**
  * Con entrada vacía/espacios, se muestra `'Escribe tu nombre para continuar.'` y no se invoca `guardarNombrePerfil`.
  * Con nombre válido, se recorta el texto (`"Laura"`), se persiste el perfil y la app transiciona hacia `InicioScreen`.

#### `E2E-05` — `E2E_sesion_error_obtener_perfil_permite_reintentar`
* **Severidad:** Bloqueante
* **Módulos involucrados:** `MiAplicacion`, `AuthRepository`
* **Precondición:** Usuario autenticado; `obtenerNombrePerfil()` lanza excepción en el primer intento y devuelve `"Laura"` en el segundo.
* **Acción / Entrada:** Arrancar la app, esperar el estado de error y pulsar `'Volver a intentar'`.
* **Resultado esperado:**
  * No queda un `CircularProgressIndicator` infinito; se muestra el mensaje de error de perfil y el botón `'Volver a intentar'`.
  * Al reintentar, se invalida el futuro cacheado, vuelve a consultarse el perfil y la app avanza con normalidad.

#### `E2E-06` — `E2E_sesion_error_cargar_partidas_o_elecciones_reintenta`
* **Severidad:** Bloqueante
* **Módulos involucrados:** `MiAplicacion`, `PartidasRepository`, `EleccionesRepository`
* **Precondición:** Usuario autenticado con perfil válido (`"Laura"`), pero falla la carga inicial de partidas o elecciones.
* **Acción / Entrada:** Arrancar la app, verificar el estado de error y pulsar `'Volver a intentar'` tras restablecer el repositorio.
* **Resultado esperado:**
- Si falla la carga inicial de partidas o elecciones, se muestra un mensaje de error.
- El usuario puede volver a intentar la carga.
- Si el reintento funciona, se muestran las partidas y los datos correspondientes.
- El mensaje de error es genérico y actualmente no distingue qué operación ha fallado.

#### `E2E-07` — `E2E_sesion_limpia_cache_al_cambiar_usuario_o_salir`
* **Severidad:** Bloqueante
* **Módulos involucrados:** `MiAplicacion`, `AuthRepository`
* **Precondición:** Usuario `user-1` autenticado con perfil y partidas cargadas.
* **Acción / Entrada:** Emitir cambio de autenticación hacia `user-2` (con otro perfil/partidas) y posteriormente emitir cierre de sesión.
* **Resultado esperado:**
  * Al cambiar a `user-2`, se vuelven a consultar perfil y datos sin mostrar datos residuales de `user-1`.
  * Al cerrar sesión, la app vuelve inmediatamente a `AccesoScreen`.

#### `E2E-08` — `E2E_cerrar_sesion_cancela_o_recupera_si_falla`
* **Severidad:** Funcional
* **Módulos involucrados:** `InicioScreen`, `AuthRepository`
* **Precondición:** Usuario autenticado en `InicioScreen`.
* **Acción / Entrada:** Pulsar cerrar sesión y elegir `'Cancelar'`; volver a pulsar, confirmar `'Cerrar sesión'` con fallo del repositorio; finalmente confirmar con éxito.
* **Resultado esperado:**
  * Al cancelar, permanece en `InicioScreen` sin llamar a `cerrarSesion()`.
  * Si `cerrarSesion()` falla, se desbloquea el estado de carga y se muestra un `SnackBar` de error.
  * Si tiene éxito, cierra sesión y navega a `AccesoScreen`.

---

### Bloque B — Gestión de Partidas

#### `E2E-09` — `E2E_inicio_muestra_estado_vacio_sin_partidas`
* **Severidad:** Funcional
* **Módulos involucrados:** `InicioScreen`, `PartidasRepository`
* **Precondición:** Usuario autenticado con `obtenerPartidas()` devolviendo lista vacía (`[]`).
* **Acción / Entrada:** Cargar `InicioScreen`.
* **Resultado esperado:**
  * Se renderiza la vista vacía con los textos `'Todo empieza con una elección'` y `'Todavía no tienes partidas.\nCrea la primera y empieza a descubrir nombres.'`.

#### `E2E-10` — `E2E_inicio_lista_partidas_y_reintenta_ante_fallo`
* **Severidad:** Funcional
* **Módulos involucrados:** `InicioScreen`, `PartidasRepository`
* **Precondición:** Usuario autenticado con una o más partidas registradas (y escenario alternativo de error en carga).
* **Acción / Entrada:** Abrir `InicioScreen` y verificar listado; probar recuperación si la carga inicial falla.
* **Resultado esperado:**
- Actualmente, la carga de partidas no dispone de un estado de error controlado ni de una opción para reintentar.
- Si se produce un error durante la carga, el comportamiento no está gestionado adecuadamente.
- Este caso queda pendiente de implementación antes de considerarse superado.

#### `E2E-11` — `E2E_nueva_partida_cancela_en_genero_o_unisex`
* **Severidad:** Funcional
* **Módulos involucrados:** `InicioScreen`, `NuevaPartidaScreen`, `PartidasRepository`
* **Precondición:** Usuario en `InicioScreen` con 0 partidas.
* **Acción / Entrada:**
  1. Abrir el flujo de nueva partida y volver atrás desde la selección de género.
  2. Repetir el flujo, seleccionar un género y cerrar el diálogo de inclusión de nombres Unisex sin elegir ninguna opción.
  3. Comprobar también que elegir «No, gracias» no cancela la creación, sino que continúa con `incluirUnisex == false`.

* **Resultado esperado:**
  * Si se abandona la selección de género, no se crea ninguna partida.
  * Si se cierra el diálogo de Unisex sin elegir opción, no se crea ninguna partida.
  * Elegir «No, gracias» permite continuar con la creación sin nombres Unisex.
  * El diálogo final de nombre no dispone de botón de cancelación y no permite cerrarlo pulsando fuera.
  * Las opciones de nombre automático y creación personalizada se comprueban en E2E-12.

#### `E2E-12` — `E2E_nueva_partida_crea_con_nombre_manual_o_automatico`
* **Severidad:** Bloqueante
* **Módulos involucrados:** `InicioScreen`, `NuevaPartidaScreen`, `PartidasRepository`
* **Precondición:** Usuario autenticado en `InicioScreen`.
* **Acción / Entrada:**
  1. Iniciar nueva partida -> elegir `'Masculino'` -> responder opción unisex -> crear con nombre automático.
  2. Iniciar nueva partida -> elegir `'Femenino'` -> responder opción unisex -> introducir nombre personalizado y crear.
* **Resultado esperado:**
  * Ambas partidas se persisten y aparecen listadas en `InicioScreen` con sus parámetros correspondientes (`genero`, `incluirUnisex`, `nombre`).

#### `E2E-13` — `E2E_eliminar_partida_requiere_confirmacion_y_actualiza`
* **Severidad:** Bloqueante
* **Módulos involucrados:** `InicioScreen`, `PartidasRepository`
* **Precondición:** Usuario autenticado en `InicioScreen` con una partida propia (`creadorId == usuarioId`).
* **Acción / Entrada:** Disparar eliminación de la partida; pulsar `'Cancelar'` en el diálogo `'Eliminar partida'`; repetir y pulsar `'Eliminar'`.
* **Resultado esperado:**
  * Al pulsar `'Cancelar'`, no se llama a `eliminarPartida` y la partida sigue en lista.
  * Al pulsar `'Eliminar'`, se invoca `eliminarPartida(partida)` y la partida desaparece de `InicioScreen`.

#### `E2E-14` — `E2E_partida_compartida_oculta_acciones_de_propietario`
* **Severidad:** Funcional
* **Módulos involucrados:** `InicioScreen`, `Partida`
* **Precondición:** Usuario autenticado con una partida propia (`creadorId == usuarioId`) y una compartida (`creadorId != usuarioId`).
* **Acción / Entrada:** Inspeccionar ambos elementos en `InicioScreen`.
* **Resultado esperado:**
  * La partida propia muestra el botón `'Compartir partida'` y permite eliminación.
  * La partida compartida oculta las acciones exclusivas del creador/propietario.

---

### Bloque C — Selección de Nombres, Elecciones y Nombres Guardados

#### `E2E-15` — `E2E_seleccion_carga_catalogo_y_excluye_descartados`
* **Severidad:** Bloqueante
* **Módulos involucrados:** `SeleccionNombresScreen`, `NombresRepository`, `EleccionesRepository`
* **Precondición:** Partida activa con nombres del género configurado y al menos un nombre previamente marcado como `EstadoEleccion.descartado`.
* **Acción / Entrada:** Entrar en la partida desde `InicioScreen`.
* **Resultado esperado:**
  * Se carga el catálogo correspondiente (incluyendo unisex solo si `partida.incluirUnisex == true`) en `'PRIMERA VUELTA'`.
  * Los nombres ya descartados no se muestran en la baraja inicial.

#### `E2E-16` — `E2E_elecciones_registra_me_gusta_favorito_y_no_degrada`
* **Severidad:** Bloqueante
* **Módulos involucrados:** `SeleccionNombresScreen`, `TarjetaDeslizable`, `EleccionesRepository`
* **Precondición:** Usuario dentro de `SeleccionNombresScreen` con nombres disponibles.
* **Acción / Entrada:**
  * Deslizar por debajo del 45 % de pantalla y soltar (gesto cancelado).
  * Deslizar a la izquierda (`descartado`), derecha (`meGusta`) y arriba (`favorito`) superando el 45 % del umbral.
  * Intentar guardar `meGusta` sobre un nombre que ya tiene estado `favorito`.
* **Resultado esperado:**
  * El arrastre por debajo del umbral devuelve la tarjeta al centro sin registrar elección.
  * Los deslizamientos válidos persisten `descartado`, `meGusta` y `favorito`.
  * Un nombre en `favorito` no se degrada a `meGusta` mediante `guardarEleccion`.

#### `E2E-17` — `E2E_seleccion_pasa_a_segunda_vuelta_con_seleccionados`
* **Severidad:** Funcional
* **Módulos involucrados:** `SeleccionNombresScreen`, `EleccionesRepository`
* **Precondición:** Baraja de primera vuelta con 3 nombres: uno se descarta, uno recibe `meGusta` y uno `favorito`.
* **Acción / Entrada:** Completar el deslizamiento de todas las tarjetas de la primera vuelta.
* **Resultado esperado:**
  * Al agotarse la primera vuelta, se inicia `'SEGUNDA VUELTA'` (`'Repasando tus elecciones'`) incluyendo únicamente los nombres positivos (`meGusta` y `favorito`) y excluyendo los descartados.

#### `E2E-18` — `E2E_seleccion_maneja_catalogo_vacio_o_error_de_carga`
* **Severidad:** Funcional
* **Módulos involucrados:** `SeleccionNombresScreen`, `NombresRepository`
* **Precondición:** Partida abierta cuando `NombresRepository` devuelve lista vacía o lanza error al obtener nombres.
* **Acción / Entrada:** Navegar a `SeleccionNombresScreen`.
* **Resultado esperado:**
  * Se muestra un estado vacío o mensaje de error controlado sin bloquear la pantalla ni impedir volver a `InicioScreen`.

#### `E2E-19` — `E2E_guardados_muestra_secciones_coincidencias_y_estados`
* **Severidad:** Funcional
* **Módulos involucrados:** `NombresGuardadosScreen`, `ComparacionCoincidenciasScreen`, `EleccionesRepository`
* **Precondición:**
  * Escenario principal: partida compartida con al menos dos participantes y elecciones positivas que generan coincidencias.
  * Escenario vacío: partida sin favoritos propios o sin coincidencias.
  * Escenario de error: repositorio configurado para provocar un error durante la carga.
* **Acción / Entrada:** Abrir `NombresGuardadosScreen`, alternar entre sección de favoritos propios y coincidencias, y probar estados vacío y de error.
* **Resultado esperado:**
  * En la pantalla de nombres guardados se puede alternar entre Mis favoritos y Coincidencias.
  * Se muestran correctamente los favoritos propios y las coincidencias.
  * Cuando no existen datos, se muestra el estado vacío correspondiente.
  * Si falla la carga, se muestra un error controlado y se permite reintentar.
  * El acceso a la comparación detallada solo está disponible cuando existen coincidencias.
  * La comparación permite consultar las elecciones de los participantes.
  * Los datos mostrados deben corresponder a las elecciones actuales.

#### `E2E-20` — `E2E_guardados_permite_cambiar_o_eliminar_eleccion_por_gesto`
* **Severidad:** Funcional
* **Módulos involucrados:** `NombresGuardadosScreen`, `TarjetaDeslizable`, `EleccionesRepository`
* **Precondición:** Usuario en `NombresGuardadosScreen` con al menos un nombre guardado en favoritos/me gusta.
* **Acción / Entrada:** Deslizar horizontalmente para navegar en el carrusel; deslizar hacia arriba (`'Cambiar elección'`) y hacia abajo (`'Eliminar elección'`).
* **Resultado esperado:**
  * El deslizamiento horizontal cambia el índice de tarjeta sin modificar elecciones.
  * Deslizar arriba alterna/actualiza el estado mediante `actualizarEleccion`.
  * Deslizar abajo elimina la elección mediante `eliminarEleccion` y actualiza la lista.

---

### Bloque D — Invitaciones, Unirse a Partida y Sincronización

#### `E2E-21` — `E2E_invitacion_carga_copia_y_regenera_codigo`
* **Severidad:** Funcional
* **Módulos involucrados:** `InvitacionPartidaDialog`, `InvitacionesRepository`
* **Precondición:** Partida propia con invitación activa (`fechaRevocacion == null` y `fechaCaducidad > now`).
* **Acción / Entrada:** Abrir `InvitacionPartidaDialog` desde `InicioScreen`, pulsar `'Copiar'` y probar regeneración de código cuando está inactiva/expirada.
* **Resultado esperado:**
  * Muestra el código activo y la fecha de caducidad con formato `dd/mm/aaaa`.
  * Al pulsar `'Copiar'`, copia al portapapeles y muestra `SnackBar` `'Código copiado.'`.
  * Cuando no hay invitación activa, muestra `'Nuevo código'` y al pulsarlo regenera y muestra el nuevo código.

#### `E2E-22` — `E2E_invitacion_revoca_tras_confirmacion_y_maneja_error`
* **Severidad:** Funcional
* **Módulos involucrados:** `InvitacionPartidaDialog`, `InvitacionesRepository`
* **Precondición:** `InvitacionPartidaDialog` abierto con una invitación activa.
* **Acción / Entrada:** Pulsar `'Revocar'` y cancelar en el diálogo `'Revocar invitación'`; volver a pulsar y confirmar `'Revocar'` (probando tanto éxito como fallo del repositorio).
* **Resultado esperado:**
  * Al cancelar no se revoca el código.
  * Al confirmar con éxito, la invitación pasa a estado inactivo (`'Esta invitación ya no está activa.'`) y aparece el botón `'Nuevo código'`.
  * Si falla cualquier operación (cargar, regenerar o revocar), se muestra el mensaje de error en rojo dentro del diálogo.

#### `E2E-23` — `E2E_unirse_partida_valida_codigo_y_reporta_falta_deps`
* **Severidad:** Bloqueante
* **Módulos involucrados:** `InicioScreen`, `UnirsePartidaDialog`, `InvitacionesRepository`
* **Precondición:** Usuario en `InicioScreen`.
* **Acción / Entrada:**
  1. Pulsar unirse a partida cuando `invitacionesRepository == null` o `usuarioId == null`.
  2. Con dependencias válidas, introducir código vacío o de longitud inválida y confirmar; luego introducir código válido de 20 caracteres (con espacios/minúsculas) y confirmar.
* **Resultado esperado:**
  * Si `invitacionesRepository == null`, el botón «Unirme a una partida» aparece deshabilitado.
  * Si el repositorio está disponible pero `usuarioId == null`, el botón sigue habilitado, pero al intentar unirse se muestra un mensaje indicando que no se puede procesar la invitación.
  * Con dependencias válidas, un código vacío o cuya longitud no sea de 20 caracteres muestra un error de validación y no llama al repositorio.
  * Un código de 20 caracteres se normaliza eliminando espacios exteriores y convirtiendo las letras a mayúsculas.
  * Si el código es válido, se invoca `aceptarInvitacion`.
  * Si la aceptación tiene éxito, se cierra el diálogo, se actualizan las partidas y elecciones y se muestra la confirmación.
  * Si la aceptación falla, se muestra un mensaje de error y se permite corregir el código o reintentar.

#### `E2E-24` — `E2E_realtime_actualiza_guardados_y_coincidencias_sin_colision`
* **Severidad:** Funcional
* **Módulos involucrados:** `NombresGuardadosScreen`, `ComparacionCoincidenciasScreen`, `EleccionesRepository`
* **Precondición:** Usuario con `NombresGuardadosScreen` o `ComparacionCoincidenciasScreen` abierta y suscripción activa a cambios de elecciones.
* **Acción / Entrada:**
  1. Abrir `NombresGuardadosScreen` y emitir un evento Realtime mientras está cargando datos.
  2. Repetir mientras se está procesando una modificación o eliminación de elección.
  3. Abrir `ComparacionCoincidenciasScreen` y emitir un evento Realtime mientras está cargando datos.
  4. Comprobar que se procesan las recargas pendientes.

* **Resultado esperado:**
  * Ambas pantallas evitan iniciar una nueva carga mientras ya existe una carga en curso.
  * `NombresGuardadosScreen` también evita solapar recargas con acciones de usuario mediante `_procesandoAccion`.
  * Las dos pantallas pueden dejar una recarga pendiente y ejecutarla cuando finaliza la operación en curso.
  * Los cambios recibidos se reflejan en la interfaz sin perder actualizaciones ni provocar recargas simultáneas.

---

## 3. Clasificación técnica de los casos E2E

Los 24 casos están clasificados para una versión de ejecución controlada mediante repositorios fake y dependencias inyectadas. E2E-10 no podrá implementarse como prueba válida hasta corregir previamente la carencia detectada en producción.

Esto no significa que todos los casos necesiten validación contra el backend. Solo los casos indicados en esta clasificación requieren comprobaciones complementarias en Supabase staging.

### 3.1. Leyenda

| Marca | Significado |
|---|---|
| Sí | Necesario en la modalidad indicada. |
| No | No es necesario para ese caso. |
| Complementaria | Validación adicional, no sustituye al test controlado. |
| Bloqueado | No debe implementarse como prueba válida hasta resolver la carencia de producción. |

### 3.2. Matriz de clasificación

| Caso | Fakes | Supabase staging | Dos usuarios de prueba | Dependencia de backend |
|---|---|---|---|---|
| E2E-01 | Sí | No | No | Ninguna |
| E2E-02 | Sí | No | No | Ninguna; OAuth controlado |
| E2E-03 | Sí | No | No | Ninguna |
| E2E-04 | Sí | No | No | Ninguna |
| E2E-05 | Sí | No | No | Ninguna |
| E2E-06 | Sí | No | No | Ninguna |
| E2E-07 | Sí | No | No | Ninguna |
| E2E-08 | Sí | No | No | Ninguna |
| E2E-09 | Sí | No | No | Ninguna |
| E2E-10 | Bloqueado* | No | No | Ninguna |
| E2E-11 | Sí | No | No | Ninguna |
| E2E-12 | Sí | No | No | Ninguna |
| E2E-13 | Sí | No | No | Ninguna |
| E2E-14 | Sí | Complementaria | Sí | RLS y permisos |
| E2E-15 | Sí | No | No | Ninguna |
| E2E-16 | Sí | No | No | Ninguna |
| E2E-17 | Sí | No | No | Ninguna |
| E2E-18 | Sí | No | No | Ninguna |
| E2E-19 | Sí | Sí | Sí | RPC de participantes |
| E2E-20 | Sí | No | No | Ninguna |
| E2E-21 | Sí | Sí | No | RPC de invitaciones |
| E2E-22 | Sí | Sí | No | RPC de invitaciones |
| E2E-23 | Sí | Sí | Sí | RPC de aceptación de invitación |
| E2E-24 | Sí | Sí | Sí | Realtime |

\* E2E-10 queda bloqueado hasta corregir en `InicioScreen` el tratamiento de errores y el mecanismo de reintento de la carga de partidas. Una vez corregido, podrá implementarse con fake.

### 3.3. Validaciones complementarias en Supabase staging

Los casos que necesitan backend real son:

- **E2E-14:** comprobar los permisos efectivos de propietario y miembro mediante RLS. Se necesitan dos usuarios para verificar ambos roles.
- **E2E-19:** comprobar la consulta de participantes y las elecciones compartidas mediante la RPC `obtener_participantes_partida`. Se necesitan dos usuarios con elecciones en la misma partida.
- **E2E-21:** comprobar la carga y regeneración de invitaciones mediante las RPC `obtener_invitacion_partida` y `regenerar_invitacion_partida`.
- **E2E-22:** comprobar la revocación mediante la RPC `revocar_invitacion_partida`.
- **E2E-23:** comprobar la aceptación de invitaciones mediante la RPC `aceptar_invitacion`. Se necesitan dos usuarios: propietario e invitado.
- **E2E-24:** comprobar los eventos Realtime reales de `name_choices` y su sincronización entre dos usuarios.

### 3.4. Alcance y limitaciones de los fakes

Los fakes permiten comprobar el comportamiento de la aplicación de forma determinista, pero no demuestran que el backend funcione correctamente.

En particular:

- Los fakes no validan las políticas RLS.
- Los fakes no validan las funciones RPC ni sus permisos.
- Los fakes no validan la persistencia real en Supabase.
- Los fakes no validan la recepción de eventos Realtime del servidor.
- En E2E-21, la copia al portapapeles debe controlarse mediante una simulación del canal de plataforma; no es necesario utilizar el portapapeles real.

Las pruebas controladas y las validaciones de backend staging deben mantenerse identificadas por separado.

---

## 4. Recomendaciones de Implementación para el Equipo de Desarrollo

### 4.1. Ubicación y organización

Crear los archivos de pruebas bajo `integration_test/`, agrupados por bloques funcionales:

- `auth_ciclo_vida_e2e_test.dart`
- `partidas_e2e_test.dart`
- `seleccion_guardados_e2e_test.dart`
- `invitaciones_e2e_test.dart`

La organización definitiva podrá ajustarse cuando se implemente la suite, manteniendo identificables los 24 casos.

### 4.2. Inyección de dependencias

Aprovechar `AppDependencies` y los repositorios inyectados para ejecutar los E2E controlados sin inicializar Supabase.

Los tests deben utilizar los cinco fakes existentes:

- `FakeAuthRepository`
- `FakePartidasRepository`
- `FakeEleccionesRepository`
- `FakeNombresRepository`
- `FakeInvitacionesRepository`

Los fakes deben permitir configurar resultados, errores, llamadas y operaciones asíncronas.

No ejecutar `main()` ni depender de una sesión real de Supabase en los E2E controlados.

### 4.3. Selectores estables

Antes de implementar los flujos, auditar las pantallas, tarjetas y diálogos para identificar los selectores necesarios.

Añadir claves `Key` semánticas cuando aporten estabilidad y claridad a las pruebas.

Evitar depender exclusivamente de textos visibles, posiciones dentro del árbol de widgets o detalles de diseño que puedan cambiar sin alterar el comportamiento.

### 4.4. Infraestructura de ejecución

Preparar la suite `integration_test` de Flutter y comprobar su ejecución local.

La dependencia necesaria todavía no está declarada en `pubspec.yaml` y deberá incorporarse cuando se prepare esta infraestructura.

Definir posteriormente la ejecución en CI, sin modificar ni poner en riesgo el workflow de despliegue existente.

### 4.5. Separación de modalidades

Mantener separadas estas validaciones:

1. E2E controlados con fakes.
2. Pruebas de integración de repositorios contra Supabase staging.
3. E2E con backend real contra Supabase staging.

No considerar superado un caso que requiera validación de backend únicamente porque haya pasado su versión controlada con fakes.

### 4.6. Seguridad del entorno

No utilizar el proyecto Supabase actual para pruebas destructivas.

Las pruebas que creen, modifiquen o eliminen datos reales deberán ejecutarse exclusivamente en un proyecto staging independiente, con usuarios y datos de prueba aislados.