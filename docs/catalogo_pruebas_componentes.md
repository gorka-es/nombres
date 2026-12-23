
# Catálogo de pruebas de componentes

**Proyecto:** Aplicación elección nombre  
**Rama de trabajo:** `tests-componentes`  
**Última actualización:** 23/12/2026
**Estado:** Actualizado

---

## 1. Objetivo

Este documento recoge el inventario detallado de las pruebas de componentes de la aplicación.

Su finalidad es:

- Documentar cada prueba que se planifica e implementa.
- Definir qué comportamiento debe comprobarse.
- Establecer el resultado esperado.
- Conocer qué pruebas están implementadas y cuáles están pendientes.
- Facilitar el mantenimiento de las pruebas.
- Servir como referencia para seleccionar posteriormente las pruebas de regresión.

Este catálogo complementa los documentos:

- `estrategia_pruebas_y_criterios_calidad_nombres.md`
- `plan_de_pruebas_e2e.md`
- `estado_proyecto_nombres_y_hoja_de_ruta.md`

No sustituye a los planes E2E ni a la estrategia general de calidad.

---

## 2. Criterios de estado

Cada prueba tendrá uno de estos estados:

| Estado | Significado |
|---|---|
| Pendiente | Definida, pero todavía no implementada. |
| Implementada | Código de la prueba creado, pendiente de ejecución satisfactoria. |
| Superada | Ejecutada y validada correctamente. |
| Fallida | Ejecutada y no supera el resultado esperado. |
| Bloqueada | No puede implementarse o ejecutarse por una dependencia pendiente. |
| Descartada | Se ha decidido que no debe implementarse, indicando el motivo. |

Una prueba solo se considerará superada cuando se haya ejecutado y comprobado su resultado.

---

## 3. Inventario de pruebas

### 3.1. AccesoScreen

**Archivo:** `test/components/auth/acceso_screen_test.dart`

**Objetivo:** comprobar el comportamiento de la pantalla de acceso y el inicio de sesión con Google mediante un repositorio simulado.

| ID | Escenario | Acción | Resultado esperado | Estado |
|---|---|---|---|---|
| ACC-001 | Contenido inicial | Abrir la pantalla de acceso. | Se muestran el título, textos informativos y botón de acceso. | Superada |
| ACC-002 | Inicio de sesión | Pulsar «Continuar con Google». | Se invoca el método de inicio de sesión del repositorio. | Superada |
| ACC-003 | Estado de carga | Mantener pendiente el inicio de sesión. | Se muestra «Conectando...» y el botón queda deshabilitado. | Superada |
| ACC-004 | Evitar llamadas duplicadas | Pulsar varias veces durante la carga. | Solo se realiza una llamada al repositorio. | Superada |
| ACC-005 | Error de autenticación | Provocar un error en el inicio de sesión. | Se muestra el mensaje de error y se recupera el botón. | Superada |
| ACC-006 | Reintento | Volver a pulsar después de un error. | Se permite un nuevo intento de autenticación. | Superada |

**Resultado actual:** 6 pruebas superadas de 6.

---

### 3.2. PerfilScreen

**Archivo:** `test/components/auth/perfil_screen_test.dart`

**Objetivo:** comprobar la introducción y el guardado del nombre del perfil.

| ID | Escenario | Acción | Resultado esperado | Estado |
|---|---|---|---|---|
| PER-001 | Contenido inicial | Abrir la pantalla con un nombre inicial. | Se muestra el nombre y los elementos de la pantalla. | Superada |
| PER-002 | Nombre vacío | Intentar guardar sin introducir nombre. | Se muestra un aviso y no se llama al repositorio. | Superada |
| PER-003 | Nombre con espacios | Introducir únicamente espacios. | Se rechaza el nombre y no se llama al repositorio. | Superada |
| PER-004 | Guardado correcto | Introducir un nombre con espacios exteriores y guardar. | Se guarda el nombre recortado y se ejecuta el callback de éxito. | Superada |
| PER-005 | Estado de carga | Mantener pendiente el guardado. | Se muestra el indicador de carga y se bloquea el botón. | Superada |
| PER-006 | Error de guardado | Provocar un error al guardar. | Se muestra el error y se permite reintentar. | Superada |

**Resultado actual:** 6 pruebas superadas de 6.

---


### 3.3. InicioScreen

**Archivo:** `test/components/inicio/inicio_screen_test.dart`

**Objetivo:** comprobar la carga y gestión de partidas, navegación, creación, acciones de sesión, invitaciones y unión a partidas desde la pantalla principal.

| ID | Escenario | Acción | Resultado esperado | Estado |
|---|---|---|---|---|
| INI-001 | Lista vacía | Abrir InicioScreen sin partidas. | Se muestra el mensaje de bienvenida y el contador indica 0 partidas. | Superada |
| INI-002 | Una partida | Cargar una partida. | Se muestra la partida y el contador indica 1 partida. | Superada |
| INI-003 | Varias partidas | Cargar varias partidas. | Se muestran todas y el contador indica el número correcto. | Superada |
| INI-004 | Partidas propias y compartidas | Cargar partidas con distintos creadores. | Se identifica correctamente cada partida como propia o compartida. | Superada |
| INI-005 | Acciones de partidas compartidas | Mostrar una partida cuyo creador es otro usuario. | No se ofrecen las acciones de eliminar ni compartir. | Superada |
| INI-006 | Abrir partida | Pulsar una tarjeta de partida. | Se navega a la pantalla de selección correspondiente. | Superada |
| INI-007 | Cancelar eliminación | Iniciar la eliminación y pulsar «Cancelar». | La partida permanece y no se llama al repositorio para eliminarla. | Superada |
| INI-008 | Confirmar eliminación | Iniciar la eliminación y confirmar. | Se llama al repositorio y se actualiza la lista. | Superada |
| INI-009 | Cancelar cierre de sesión | Pulsar cerrar sesión y cancelar. | No se llama al repositorio de autenticación. | Superada |
| INI-010 | Confirmar cierre de sesión | Confirmar el cierre. | Se llama al método de cierre de sesión del repositorio. | Superada |
| INI-011 | Error al cerrar sesión | Provocar un error en el repositorio. | Se muestra el aviso de error y se recupera el botón. | Superada |
| INI-012 | Crear partida personalizada | Elegir género, opción Unisex y nombre. | Se crea la partida con los argumentos correctos y se abre su pantalla de selección. | Superada |
| INI-013 | Cancelar selección de género | Abrir nueva partida y volver atrás desde la selección de género. | No se crea ninguna partida. | Superada |
| INI-014 | Cancelar diálogo Unisex | Seleccionar género y cerrar el diálogo Unisex sin elegir opción. | No se crea ninguna partida. | Superada |
| INI-015 | Crear sin Unisex | Elegir «No, gracias» y proporcionar un nombre. | Se crea la partida con `incluirUnisex == false`. | Superada |
| INI-016 | Nombre automático | Elegir la opción de nombre automático. | Se crea la partida enviando el nombre vacío al repositorio. | Superada |
| INI-017 | Compartir partida propia | Pulsar compartir en una partida propia. | Se abre el diálogo y se carga la invitación correspondiente a esa partida. | Superada |
| INI-018 | Sin repositorio de invitaciones | Abrir InicioScreen sin `InvitacionesRepository`. | El botón «Unirme a una partida» aparece deshabilitado. | Superada |
| INI-019 | Usuario no autenticado | Intentar unirse con repositorio disponible pero sin `usuarioId`. | Se muestra el mensaje de error y no se abre el diálogo ni se acepta ninguna invitación. | Superada |
| INI-020 | Aceptación correcta de invitación | Introducir un código válido y aceptar desde InicioScreen. | Se normaliza el código, se recargan partidas y elecciones, se actualiza la lista y se muestra el nombre de la partida. | Superada |
| INI-021 | Límite del nombre de partida | Introducir más de 40 caracteres en el campo del nombre. | El campo impide introducir más de 40 caracteres. | Superada |
| INI-022 | Iconos de género de las partidas | Cargar partidas masculinas, femeninas y unisex. | Cada tarjeta muestra el icono y color correspondientes al género de su partida. | Superada |

**Resultado actual:** 22 pruebas superadas de 22.

---

### 3.4. InvitacionPartidaDialog

**Archivo:** `test/components/invitaciones/invitacion_partida_dialog_test.dart`

**Objetivo:** comprobar la consulta, visualización, regeneración, revocación y copia de códigos de invitación.

| ID | Escenario | Acción | Resultado esperado | Estado |
|---|---|---|---|---|
| INV-001 | Invitación activa | Abrir el diálogo con una invitación activa. | Se muestra el código, la caducidad y las opciones de copiar y revocar. | Superada |
| INV-002 | Error al cargar | Provocar un error al consultar la invitación. | Se muestra el mensaje de error y la opción de generar un nuevo código. | Superada |
| INV-003 | Regenerar invitación caducada | Abrir una invitación caducada y pulsar «Nuevo código». | Se genera y muestra una nueva invitación activa. | Superada |
| INV-004 | Error al regenerar | Provocar un error durante la regeneración. | Se muestra el mensaje de error y no se presenta una invitación activa inexistente. | Superada |
| INV-005 | Revocar invitación | Confirmar la revocación de una invitación activa. | Se revoca la invitación y aparece la opción de generar un nuevo código. | Superada |
| INV-006 | Cancelar revocación | Abrir la confirmación y cancelarla. | No se llama al repositorio y la invitación continúa activa. | Superada |
| INV-007 | Error al revocar | Provocar un error durante la revocación y confirmar. | Se muestra el error y la invitación permanece activa. | Superada |
| INV-008 | Copiar código | Pulsar «Copiar». | Se envía el código al portapapeles mediante el canal de plataforma y se muestra «Código copiado». | Superada |

**Resultado actual:** 8 pruebas superadas de 8.

---

### 3.5. UnirsePartidaDialog

**Archivo:** `test/components/invitaciones/unirse_partida_dialog_test.dart`

**Objetivo:** comprobar la validación del código, aceptación de invitaciones, estados de carga, errores, reintentos y cancelación.

| ID | Escenario | Acción | Resultado esperado | Estado |
|---|---|---|---|---|
| UNR-001 | Aceptación correcta | Introducir un código válido y confirmar. | Se normaliza el código, se invoca el repositorio y se devuelve el UUID de la partida. | Superada |
| UNR-002 | Código de longitud incorrecta | Introducir un código que no tenga 20 caracteres. | Se muestra el error de longitud y no se llama al repositorio. | Superada |
| UNR-003 | Error de aceptación | Provocar un error en el repositorio. | Se muestra el mensaje de error y el diálogo permanece abierto. | Superada |
| UNR-004 | Reintento después de error | Provocar un primer error y después aceptar correctamente. | Se permite reintentar y el diálogo se cierra tras el éxito. | Superada |
| UNR-005 | Estado de procesamiento | Mantener pendiente la aceptación. | Se muestra el indicador de carga y se deshabilita el campo y el botón. | Superada |
| UNR-006 | Cancelar unión | Pulsar «Cancelar». | Se cierra el diálogo sin llamar al repositorio. | Superada |
| UNR-007 | Código vacío | Confirmar sin introducir código. | Se muestra el error de longitud y no se llama al repositorio. | Superada |
| UNR-008 | Envío mediante teclado | Confirmar mediante la acción de teclado «done». | Se ejecuta la aceptación y se normaliza el código. | Superada |
| UNR-009 | Cancelación durante procesamiento | Intentar cancelar mientras la aceptación está pendiente. | El botón Cancelar permanece deshabilitado durante el procesamiento. | Superada |
| UNR-010 | Corregir error de validación | Corregir un código que previamente no superó la validación. | Desaparece el error y se permite aceptar el nuevo código. | Superada |
| UNR-011 | Conservar código tras error | Provocar un error del repositorio. | El código introducido permanece y se permite volver a intentarlo. | Superada |
| UNR-012 | Longitud máxima | Introducir más de 20 caracteres. | El campo limita la entrada a 20 caracteres. | Superada |
| UNR-013 | Configuración del campo | Inspeccionar las propiedades del campo de código. | Longitud máxima 20, mayúsculas y autocorrección y sugerencias desactivadas. | Superada |
| UNR-014 | Espacios exteriores | Introducir un código con espacios exteriores. | Se recortan los espacios antes de validar; el código resultante debe cumplir la longitud exigida. | Superada |
| UNR-015 | Desmontaje durante aceptación | Cerrar el diálogo mientras la aceptación está pendiente. | La operación termina sin provocar errores por actualizar un widget desmontado. | Superada |

**Resultado actual:** 15 pruebas superadas de 15.

### 3.6. TarjetaNombre — modo lectura

**Archivo:** `test/components/seleccion/tarjeta_nombre_test.dart`

**Objetivo:** comprobar la interacción de lectura de la descripción y el desplazamiento del texto largo.

| ID | Escenario | Acción | Resultado esperado | Estado |
|---|---|---|---|---|
| TNO-001 | Indicador de apertura | Mostrar la tarjeta en modo decisión. | Aparece el indicador «Leer». | Superada |
| TNO-002 | Abrir lectura | Pulsar el indicador. | Se ejecuta la acción para activar el modo lectura. | Superada |
| TNO-003 | Indicador de cierre | Mostrar la tarjeta en modo lectura. | Aparece el indicador «Cerrar». | Superada |
| TNO-004 | Cerrar lectura | Pulsar el indicador de cierre. | Se ejecuta la acción para recuperar el modo decisión. | Superada |
| TNO-005 | Desplazamiento del significado | Arrastrar verticalmente el contenido en modo lectura. | El texto puede desplazarse dentro de su área de lectura. | Superada |
| TNO-006 | Mostrar nombre | Construir la tarjeta con un nombre de prueba. | Se muestra el nombre recibido en la tarjeta. | Superada |
| TNO-007 | Mostrar referencias | Construir la tarjeta con referencias disponibles. | Se muestran las referencias recibidas. | Superada |
| TNO-008 | Referencias vacías | Construir la tarjeta sin referencias. | Se muestra «Sin referencias disponibles». | Superada |
| TNO-009 | Significado vacío | Construir la tarjeta sin significado. | Se muestra «Significado no disponible». | Superada |
| TNO-010 | Estado me gusta | Construir la tarjeta con `EstadoEleccion.meGusta`. | Se muestra el icono de corazón y el texto «Te gusta». | Superada |
| TNO-011 | Estado favorito | Construir la tarjeta con `EstadoEleccion.favorito`. | Se muestra el icono de estrella y el texto «Tu favorito». | Superada |
| TNO-012 | Estado descartado | Construir la tarjeta con `EstadoEleccion.descartado`. | No se muestra ningún indicador de elección. | Superada |
| TNO-013 | Dimensiones | Construir la tarjeta y comprobar sus dimensiones. | La tarjeta conserva unas dimensiones de 320 × 520. | Superada |
| TNO-014 | Clave de captura | Construir la tarjeta pasando una `GlobalKey` mediante `captureKey`. | La clave queda asociada al `RepaintBoundary` de la tarjeta. | Superada |
| TNO-015 | Muestra el icono femenino según el género del nombre | Nombre Ane con género Femenino en una partida masculina. | Muestra `Icons.face_3_rounded` en color `#AD8C78` y no muestra el icono masculino. | Superada |
| TNO-016 | Muestra el icono unisex según el género del nombre | Nombre Alex con género Unisex en una partida femenina. | Muestra `Icons.person_rounded` en color `#858477` y no muestra el icono femenino. | Superada |
| TNO-017 | Muestra el icono masculino según el género del nombre | Nombre masculino en una partida femenina. | Muestra `Icons.face_rounded` en `AppTheme.verdeOliva` y no muestra el icono femenino. | Superada |

**Resultado actual:** 17 pruebas superadas de 17.

### 3.7. TarjetaDeslizable — gestos y decisiones

**Archivo:** `test/components/seleccion/tarjeta_deslizable_test.dart`

**Objetivo:** comprobar el reconocimiento de gestos, las direcciones permitidas, los umbrales de decisión, los callbacks y la recuperación o sustitución de tarjetas.

| ID | Escenario | Acción | Resultado esperado | Estado |
|---|---|---|---|---|
| TDS-001 | Bloqueo de gestos | Realizar un arrastre con `gestosHabilitados == false`. | No se ejecuta `onSwipe` ni se registra ninguna decisión. | Superada |
| TDS-002 | Arrastre insuficiente | Arrastrar la tarjeta sin alcanzar el 45 % de la dimensión correspondiente de la pantalla. | No se ejecuta `onSwipe` y la tarjeta vuelve al centro. | Superada |
| TDS-003 | Dirección no permitida | Arrastrar la tarjeta en una dirección que no esté incluida en `direccionesPermitidas`. | No se ejecuta `onSwipe` y la tarjeta vuelve al centro. | Superada |
| TDS-004 | Deslizamiento aceptado | Completar un deslizamiento válido y actualizar `itemId` desde el callback. | `onSwipe` recibe la dirección correcta y devuelve `true`; al cambiar `itemId`, se acepta la nueva tarjeta. | Superada |
| TDS-005 | Decisión rechazada | Completar un deslizamiento válido y hacer que `onSwipe` devuelva `false`. | La tarjeta vuelve al centro y se restablece su estado. | Superada |
| TDS-006 | Callbacks del arrastre y la decisión | Arrastrar y completar un deslizamiento válido. | `onDragUpdate` recibe las posiciones del arrastre y `onSwipeStart` se invoca con la dirección reconocida antes de ejecutar `onSwipe`. | Superada |
| TDS-007 | Cambio de tarjeta | Cambiar `itemId` mientras la tarjeta tiene un desplazamiento. | Se reinicia el desplazamiento y el estado interno asociado a la tarjeta anterior. | Superada |

**Resultado actual:** 7 pruebas superadas de 7.

### 3.8. SeleccionNombresScreen

**Archivo:** `test/components/seleccion/seleccion_nombres_screen_test.dart`

**Objetivo:** comprobar la carga de la baraja, la aplicación de las elecciones, la gestión de nombres descartados y favoritos, las dos vueltas de selección y la integración del modo lectura.

| ID | Escenario | Acción | Resultado esperado | Estado |
|---|---|---|---|---|
| SNS-001 | Bloqueo y recuperación de gestos | Activar lectura, intentar deslizar, cerrar lectura y volver a deslizar. | Durante la lectura no se guarda ninguna elección accidental. Al cerrar, el gesto vuelve a funcionar y guarda correctamente la elección. | Superada |
| SNS-002 | Carga inicial | Abrir una partida masculina. | Se cargan los nombres del género correspondiente y se muestra la baraja. | Superada |
| SNS-003 | Género y Unisex | Abrir una partida masculina con Unisex activado. | Se consultan los nombres masculinos y los unisex, sin consultar los femeninos. | Superada |
| SNS-004 | Nombres descartados previamente | Cargar nombres con elecciones anteriores, incluyendo alguno descartado. | Los nombres descartados no aparecen en la baraja. | Superada |
| SNS-005 | Baraja vacía | Abrir una partida sin nombres disponibles. | Se muestra la pantalla de finalización sin provocar errores. | Superada |
| SNS-006 | Error de carga | Provocar un error al cargar los nombres. | Se muestra un mensaje de error y la pantalla no intenta construir una tarjeta inexistente. | Superada |
| SNS-007 | Descartar nombre | Deslizar una tarjeta hacia la izquierda. | Se guarda la elección con estado `descartado` y se retira el nombre de la primera vuelta. | Superada |
| SNS-008 | Me gusta | Deslizar una tarjeta hacia la derecha. | Se guarda el estado `meGusta` y el nombre pasa a la segunda vuelta. | Superada |
| SNS-009 | Marcar favorito | Deslizar una tarjeta hacia arriba. | Se guarda el estado `favorito` y el nombre pasa a la segunda vuelta. | Superada |
| SNS-010 | Segunda vuelta | Terminar la primera vuelta con nombres que no han sido descartados. | Se inicia una segunda vuelta con los nombres que deben repetirse. | Superada |

**Resultado actual:** 10 pruebas superadas de 10.

Esta prueba utiliza repositorios fake y comprueba la integración entre SeleccionNombresScreen, TarjetaNombre y TarjetaDeslizable. No sustituye a la validación física de los gestos en dispositivos Android e iOS.

### 3.9. NuevaPartidaScreen

**Archivo:** `test/components/inicio/nueva_partida_screen_test.dart`

**Objetivo:** comprobar la visualización de las opciones de género y la devolución del resultado seleccionado mediante la navegación.

| ID | Escenario | Acción | Resultado esperado | Estado |
|---|---|---|---|---|
| NPA-001 | Contenido inicial | Abrir la pantalla. | Se muestran el título, las instrucciones y las dos opciones de género. | Superada |
| NPA-002 | Selección masculina | Pulsar «Nombres masculinos». | La pantalla devuelve `Masculino` y se cierra. | Superada |
| NPA-003 | Selección femenina | Pulsar «Nombres femeninos». | La pantalla devuelve `Femenino` y se cierra. | Superada |
| NPA-004 | Navegación | Abrir la pantalla y seleccionar una opción. | Se regresa a la pantalla anterior con el resultado seleccionado. | Superada |
| NPA-005 | Muestra los iconos y colores de género correctos | Comprobar las opciones masculina y femenina. | Los iconos y colores coinciden con los valores centralizados en `GeneroVisual`. | Superada |

**Resultado actual:** 5 pruebas superadas de 5.

### 3.10. NombresGuardadosScreen

**Archivo:** `test/components/guardados/nombres_guardados_screen_test.dart`

**Objetivo:** comprobar la carga de nombres guardados, la clasificación de favoritos y coincidencias, los estados vacíos, la recuperación ante errores y la actualización de datos.

| ID | Escenario | Acción | Resultado esperado | Estado |
|---|---|---|---|---|
| NGU-001 | Carga inicial | Abrir la pantalla manteniendo pendiente la carga de datos. | Se muestra el indicador de carga y, al finalizar, aparece el contenido. | Superada |
| NGU-002 | Carga por género | Abrir una partida masculina y otra femenina. | Se consultan los nombres correspondientes al género de cada partida. | Superada |
| NGU-003 | Inclusión Unisex | Abrir partidas con `incluirUnisex` activado y desactivado. | Los nombres unisex solo se consultan cuando la opción está activada. | Superada |
| NGU-004 | Mis favoritos | Cargar elecciones propias positivas. | Se muestran los nombres con estado `meGusta` o `favorito`, ordenados alfabéticamente. | Superada |
| NGU-005 | Coincidencias | Cargar elecciones de varios participantes. | Se muestran los nombres con al menos dos elecciones positivas, ordenados alfabéticamente. | Superada |
| NGU-006 | Listas vacías | Abrir las secciones sin resultados. | Se muestra el mensaje vacío correspondiente a favoritos o coincidencias. | Superada |
| NGU-007 | Error y reintento | Provocar un error durante la carga y después recuperar el repositorio. | Se muestra el error y se permite reintentar correctamente. | Superada |
| NGU-008 | Actualización manual | Pulsar «Actualizar». | Se vuelven a consultar los nombres y las elecciones guardadas. | Superada |
| NGU-009 | Cambios en tiempo real | Emitir un cambio desde el stream de elecciones. | Se recargan los datos y se actualizan las listas. | Superada |
| NGU-010 | Comparar participantes | Abrir la sección de coincidencias y pulsar «Comparar participantes». | Se abre `ComparacionCoincidenciasScreen` con la partida y los repositorios correspondientes. | Superada |

**Resultado actual:** 10 pruebas superadas de 10.

### 3.11. ComparacionCoincidenciasScreen

**Archivo:** `test/components/guardados/comparacion_coincidencias_screen_test.dart`

**Objetivo:** comprobar la carga y clasificación de coincidencias, el resumen de resultados, el detalle de las elecciones de cada participante y la actualización de datos.

| ID | Escenario | Acción | Resultado esperado | Estado |
|---|---|---|---|---|
| COC-001 | Carga inicial | Abrir la pantalla manteniendo pendiente la consulta de elecciones. | Se muestra el indicador de carga y, al finalizar, aparecen los resultados. | Superada |
| COC-002 | Carga por género | Abrir una partida masculina y otra femenina. | Se consultan los nombres correspondientes al género de cada partida. | Superada |
| COC-003 | Inclusión Unisex | Abrir partidas con `incluirUnisex` activado y desactivado. | Los nombres unisex solo se consultan cuando la opción está activada. | Superada |
| COC-004 | Umbral de coincidencias | Cargar nombres con cero, una y dos o más elecciones positivas, incluyendo un identificador ajeno al catálogo. | Solo aparecen nombres del catálogo con al menos dos elecciones positivas. | Superada |
| COC-005 | Orden alfabético | Cargar varias coincidencias en orden desordenado. | Las coincidencias aparecen ordenadas alfabéticamente. | Superada |
| COC-006 | Resumen | Cargar coincidencias con varios participantes. | Se muestra el número correcto de coincidencias y participantes. | Superada |
| COC-007 | Detalle de participantes | Cargar participantes con estados positivos, descartados y sin elegir. | Se muestran los nombres, la identificación del usuario actual y el texto correspondiente a cada estado. | Superada |
| COC-008 | Estado vacío | Cargar elecciones sin coincidencias válidas. | Se muestra el mensaje de que todavía no hay coincidencias. | Superada |
| COC-009 | Error y reintento | Provocar un error durante la carga y después recuperar el repositorio. | Se muestra el error y se permite reintentar correctamente. | Superada |
| COC-010 | Actualización de datos | Actualizar mediante el botón de la barra y emitir después un cambio en el stream. | Se vuelven a consultar las elecciones y se actualizan las coincidencias. | Superada |

**Resultado actual:** 10 pruebas superadas de 10.

### 3.12. TarjetaNombreReverso

**Archivo:** `test/components/seleccion/tarjeta_nombre_reverso_test.dart`

**Objetivo:** comprobar el renderizado del reverso de la tarjeta, sus dimensiones, el recorte visual, el comportamiento de sus interacciones y la estabilidad del pintor.

| ID | Escenario | Acción | Resultado esperado | Estado |
|---|---|---|---|---|
| TNR-001 | Renderizado | Mostrar TarjetaNombreReverso. | Se construye correctamente el componente y su CustomPaint. | Superada |
| TNR-002 | Dimensiones | Inspeccionar el tamaño del componente. | Mantiene 320 × 520. | Superada |
| TNR-003 | Bordes | Inspeccionar el ClipRRect. | Se utiliza un radio de 28. | Superada |
| TNR-004 | Interacciones | Pulsar sobre el reverso con un detector de gestos debajo. | El reverso no intercepta el toque y el detector inferior lo recibe. | Superada |
| TNR-005 | Pintor estático | Comprobar si el pintor necesita repintarse sin cambios. | El pintor devuelve false para shouldRepaint cuando no cambian sus propiedades. | Superada |

**Resultado actual:** 5 pruebas superadas de 5.

### 3.13. TarjetaFragmentada

**Archivo:** `test/components/widgets/tarjeta_fragmentada_test.dart`

**Objetivo:** comprobar el dibujo de los fragmentos de la tarjeta durante la animación y la detección de cambios que requieren repintado.

| ID | Escenario | Acción | Resultado esperado | Estado |
|---|---|---|---|---|
| TFR-001 | Pintado inicial | Ejecutar el pintor con progreso 0. | Se dibuja la imagen sin provocar errores. | Superada |
| TFR-002 | Fragmentación intermedia | Ejecutar el pintor con progreso 0.5. | Se dibujan los fragmentos desplazados y rotados sin provocar errores. | Superada |
| TFR-003 | Fragmentación completa | Ejecutar el pintor con progreso 1. | Se completa el dibujo de la fragmentación sin provocar errores. | Superada |
| TFR-004 | Cambio de progreso | Comparar dos pintores con la misma imagen y distinto progreso. | `shouldRepaint` devuelve `true`. Si el progreso no cambia, devuelve `false`. | Superada |
| TFR-005 | Cambio de imagen | Comparar dos pintores con imágenes distintas y el mismo progreso. | `shouldRepaint` devuelve `true`. Si la imagen no cambia, devuelve `false`. | Superada |

**Resultado actual:** 5 pruebas superadas de 5.

### 3.14. MiAplicacion

**Archivo:** `test/components/app/mi_aplicacion_test.dart`

**Objetivo:** comprobar el enrutamiento inicial según el estado de autenticación, la gestión del perfil y la carga y reutilización de datos durante el ciclo de vida de la aplicación.

| ID | Escenario | Acción | Resultado esperado | Estado |
|---|---|---|---|---|
| APP-001 | Sin sesión | Abrir la aplicación sin sesión activa. | Se muestra AccesoScreen y no se realizan cargas de perfil, partidas ni elecciones. | Superada |
| APP-002 | Sesión sin identificador | Establecer una sesión autenticada sin identificador de usuario. | Se muestra el indicador de carga y no se intenta obtener el perfil. | Superada |
| APP-003 | Perfil vacío | Autenticar un usuario cuyo perfil está vacío. | Se muestra PerfilScreen y no se cargan partidas ni elecciones. | Superada |
| APP-004 | Perfil válido | Autenticar un usuario con perfil válido. | Se cargan partidas y elecciones una vez y se muestra InicioScreen. | Superada |
| APP-005 | Reutilización de cargas | Reconstruir la aplicación manteniendo el mismo usuario. | No se repiten las consultas de perfil, partidas ni elecciones. | Superada |
| APP-006 | Cambio de sesión | Cambiar de usuario, cerrar sesión y volver a iniciar sesión. | Se actualizan los datos del usuario y se limpian los futuros cacheados al cerrar sesión. | Superada |

**Resultado actual:** 6 pruebas superadas de 6.

### 3.15. GeneroVisual

**Archivo:** `test/theme/genero_visual_test.dart`
**Objetivo:** comprobar la correspondencia centralizada entre género, icono, color y fondo, incluidos los valores desconocidos.

| ID | Prueba | Descripción | Resultado |
|---|---|---|---|
| GV-001 | Devuelve el icono y colores masculinos | Comprueba los valores visuales del género masculino. | Superada |
| GV-002 | Devuelve el icono y colores femeninos | Comprueba los valores visuales del género femenino. | Superada |
| GV-003 | Devuelve el icono y colores unisex | Comprueba los valores visuales del género unisex. | Superada |
| GV-004 | Utiliza valores neutros para género desconocido | Comprueba el comportamiento de reserva ante un género no reconocido. | Superada |

**Resultado actual:** 4 pruebas superadas de 4.

## 4. Resumen de cobertura

| Componente | Pruebas definidas | Superadas | Pendientes de ejecución |
|---|---:|---:|---:|
| AccesoScreen | 6 | 6 | 0 |
| PerfilScreen | 6 | 6 | 0 |
| InicioScreen | 22 | 22 | 0 |
| NuevaPartidaScreen | 5 | 5 | 0 |
| NombresGuardadosScreen | 10 | 10 | 0 |
| ComparacionCoincidenciasScreen | 10 | 10 | 0 |
| InvitacionPartidaDialog | 8 | 8 | 0 |
| TarjetaNombreReverso | 5 | 5 | 0 |
| UnirsePartidaDialog | 15 | 15 | 0 |
| TarjetaNombre | 17 | 17 | 0 |
| TarjetaDeslizable | 7 | 7 | 0 |
| SeleccionNombresScreen | 10 | 10 | 0 |
| TarjetaFragmentada | 5 | 5 | 0 |
| MiAplicacion | 6 | 6 | 0 |
| GeneroVisual | 4 | 4 | 0 |
| **Total** | **136** | **136** | **0** |

El total corresponde exclusivamente a las pruebas de componentes inventariadas en este documento. No representa el número total de tests de todos los archivos de `test/`, ya que existen también pruebas técnicas y de repositorios fake.

La suite global contiene las pruebas de componentes, las pruebas E2E, las pruebas técnicas y las de repositorios fake. El último recuento documentado era de 146 tests superados; el nuevo total global queda pendiente de confirmar con la salida de `flutter test`.

Las cifras se actualizarán cuando se incorporen nuevos casos y se compruebe su ejecución.

---

## 5. Componentes pendientes de documentar

Los siguientes componentes forman parte del alcance previsto en la estrategia de pruebas. Sus casos individuales se incorporarán a este catálogo antes de implementar sus correspondientes archivos de test.

| Área | Componente | Archivo de test | Estado |
|---|---|---|---|
| Inicio | NuevaPartidaScreen | `test/components/inicio/nueva_partida_screen_test.dart` | Superada |
| Selección | SeleccionNombresScreen | `test/components/seleccion/seleccion_nombres_screen_test.dart` | Superada |
| Selección | TarjetaDeslizable | `test/components/seleccion/tarjeta_deslizable_test.dart` | Superada |
| Selección | TarjetaNombre | `test/components/seleccion/tarjeta_nombre_test.dart` | Superada |
| Guardados | NombresGuardadosScreen | `test/components/guardados/nombres_guardados_screen_test.dart` | Superada |
| Guardados | ComparacionCoincidenciasScreen | `test/components/guardados/comparacion_coincidencias_screen_test.dart` | Superada |
| Selección | TarjetaNombreReverso | `test/components/seleccion/tarjeta_nombre_reverso_test.dart` | Superada |
| Widgets | TarjetaFragmentada | `test/components/widgets/tarjeta_fragmentada_test.dart` | Superada |
| Aplicación | MiAplicacion | `test/components/app/mi_aplicacion_test.dart` | Superada |

---

## 6. Reglas de mantenimiento

1. Cada prueba tendrá un identificador único.
2. Antes de implementar un nuevo archivo de tests, se documentarán sus escenarios.
3. Los resultados esperados describirán comportamientos observables y verificables.
4. No se marcará una prueba como superada sin haberla ejecutado.
5. Si una prueba falla, se determinará primero si el problema está en el test o en el código de producción.
6. No se modificará código de producción únicamente para conseguir que un test pase.
7. Si se modifica o elimina una prueba, se actualizará este catálogo indicando el motivo.
8. Los tests de componentes no deben depender de Supabase real, credenciales ni conexión de red.
9. Los fakes deben permitir controlar respuestas, errores y operaciones pendientes.
10. Las pruebas de regresión serán una selección de pruebas existentes; no se duplicarán innecesariamente.

---


## 7. Historial de actualizaciones

| Fecha | Actualización |
|---|---|
| 23/12/2026 | Se incorpora GeneroVisual para centralizar iconos y colores de género. Se añaden GV-001 a GV-004, INI-022, NPA-005 y TNO-015 a TNO-017. InicioScreen (22/22), NuevaPartidaScreen (5/5), TarjetaNombre (17/17) y GeneroVisual (4/4) quedan superadas. El catálogo alcanza 136 pruebas de componentes superadas. `flutter test` y `flutter analyze` terminan sin incidencias. |
| 22/12/2026 | Se incorpora y supera INI-021, comprobando el límite de 40 caracteres del nombre de partida. InicioScreen alcanza 21/21 pruebas superadas y el catálogo alcanza 127/127 pruebas de componentes superadas. `flutter analyze` y `flutter test` terminan sin incidencias. |
| 22/12/2026 | Se incorporan y superan las nueve pruebas adicionales de TarjetaNombre (TNO-006 a TNO-014), cubriendo contenido, estados de elección, dimensiones y clave de captura. El componente alcanza 14/14 pruebas superadas. `flutter analyze` y `flutter test` terminan sin incidencias. El catálogo alcanza 126 pruebas de componentes superadas. |
| 22/12/2026 | Se definen nueve escenarios adicionales para TarjetaNombre (TNO-006 a TNO-014), cubriendo contenido, estados de elección, dimensiones y clave de captura. Pendientes de implementación y ejecución. |
| 22/12/2026 | Se incorporan y superan las siete pruebas de TarjetaDeslizable (TDS-001 a TDS-007), cubriendo gestos deshabilitados, umbrales, direcciones permitidas, aceptación y rechazo de decisiones, callbacks y cambio de tarjeta. El catálogo alcanza 117 pruebas de componentes superadas. `flutter analyze` y `flutter test` terminan sin incidencias. |
| 22/12/2026 | Se definen seis escenarios adicionales para TarjetaDeslizable (TDS-002 a TDS-007), cubriendo umbrales, direcciones permitidas, aceptación y rechazo de decisiones, callbacks y cambio de tarjeta. Pendientes de implementación y ejecución. |
| 22/12/2026 | Se incorporan y superan diez pruebas de SeleccionNombresScreen (SNS-001 a SNS-010), cubriendo carga, filtrado, errores, elecciones, segunda vuelta e integración del modo lectura. El catálogo alcanza 111 pruebas de componentes superadas. `flutter analyze` termina sin incidencias. |
| 22/12/2026 | Se incorporan y superan seis pruebas de MiAplicacion (APP-001 a APP-006). El catálogo alcanza 102 pruebas de componentes superadas. |
| 22/12/2026 | Se incorporan y superan cinco pruebas de TarjetaFragmentada (TFR-001 a TFR-005). El catálogo alcanza 96 pruebas de componentes superadas. |
| 22/12/2026 | Se incorporan y superan cinco pruebas de TarjetaNombreReverso (TNR-001 a TNR-005), comprobando renderizado, dimensiones, bordes, propagación de interacciones y estabilidad del pintor. El catálogo alcanza 91 pruebas de componentes superadas y la suite global 135 tests superados. `flutter analyze` termina sin incidencias. |
| 22/12/2026 | Se definen cinco escenarios de prueba para TarjetaNombreReverso (TNR-001 a TNR-005), cubriendo renderizado, dimensiones, bordes, interacciones y estabilidad del pintor. Pendientes de implementación y ejecución. |
| 21/12/2026 | Se incorporan y superan diez pruebas de ComparacionCoincidenciasScreen (COC-001 a COC-010). Se comprueban carga, género, inclusión Unisex, umbral, ordenación, resumen, detalle de participantes, estado vacío, errores, reintentos y actualización de datos. El catálogo alcanza 86 pruebas de componentes superadas y la suite global 130 tests superados. `flutter analyze` termina sin incidencias. |
| 21/12/2026 | Se definen diez escenarios de prueba para ComparacionCoincidenciasScreen (COC-001 a COC-010), cubriendo carga, filtrado, ordenación, resumen, detalle de participantes, estado vacío, errores, reintentos y actualización de datos. Pendientes de implementación. |
| 21/12/2026 | Se incorporan y superan diez pruebas de NombresGuardadosScreen (NGU-001 a NGU-010). Se comprueba la carga, clasificación, errores, reintentos, actualización manual, cambios en tiempo real y navegación a comparación. El catálogo alcanza 76 pruebas de componentes superadas. |
| 21/12/2026 | Se definen diez escenarios de prueba para NombresGuardadosScreen (NGU-001 a NGU-010), cubriendo carga, clasificación de favoritos y coincidencias, estados vacíos, errores, actualización manual, cambios en tiempo real y navegación a comparación. Pendientes de implementación. |
| 21/12/2026 | Se incorporan y superan cuatro pruebas de NuevaPartidaScreen (NPA-001 a NPA-004), comprobando el contenido inicial, la selección de género y el resultado de navegación. El catálogo alcanza 66 pruebas de componentes superadas. |
| 21/12/2026 | Se incorpora y supera E2E-10 en `test/suites/inicio_carga_partidas_test.dart`, comprobando el error y el reintento de carga de partidas en InicioScreen. La suite global alcanza 106 tests superados y `flutter analyze` termina sin errores. Se mantienen las 62 pruebas de componentes documentadas. |
| 21/12/2026 | Se incorporan siete pruebas de modo lectura: cinco de TarjetaNombre, una de TarjetaDeslizable y una de SeleccionNombresScreen. El catálogo alcanza 62 pruebas de componentes superadas. La suite global alcanza 105 tests superados y `flutter analyze` termina sin incidencias. Queda pendiente la validación manual en dispositivos físicos Android e iOS. |
| 17/12/2026 | Se completa el bloque de InicioScreen con INI-013 a INI-020. Se documentan INV-001 a INV-008 y UNR-001 a UNR-015. El catálogo alcanza 55 pruebas de componentes superadas: Acceso (6), Perfil (6), Inicio (20), Invitaciones (8) y Unirse a partida (15). Tras INI-020, el usuario confirma `flutter test` y `flutter analyze` sin errores. |
| 16/12/2026 | Se validan las 12 pruebas de InicioScreen (INI-001 a INI-012). Las 24 pruebas de componentes definidas están superadas. La suite global alcanza 66/66 pruebas superadas y `flutter analyze` finaliza sin avisos. |
| 16/12/2026 | Se validan las 6 pruebas de PerfilScreen. Las 12 pruebas de AccesoScreen y PerfilScreen están superadas. |
| 16/12/2026 | Creación del catálogo. Incorporación de los casos de AccesoScreen y PerfilScreen. |

