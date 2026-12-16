
# Catálogo de pruebas de componentes

**Proyecto:** Aplicación elección nombre  
**Rama de trabajo:** `tests-componentes`  
**Última actualización:** 16/12/2026  
**Estado:** En elaboración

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

**Objetivo:** comprobar la carga y gestión de partidas, la navegación y las acciones de sesión desde la pantalla principal.

| ID | Escenario | Acción | Resultado esperado | Estado |
|---|---|---|---|---|
| INI-001 | Lista vacía | Abrir InicioScreen sin partidas. | Se muestra el mensaje de bienvenida a la primera partida y el contador indica 0 partidas. | Superada |
| INI-002 | Una partida | Cargar una partida. | Se muestra la partida y el contador indica 1 partida. | Superada |
| INI-003 | Varias partidas | Cargar varias partidas. | Se muestran todas y el contador indica el número correcto de partidas. | Superada |
| INI-004 | Partidas propias y compartidas | Cargar partidas con distintos creadores. | Se identifica correctamente cada partida como propia o compartida. | Superada |
| INI-005 | Acciones de partidas compartidas | Mostrar una partida cuyo creador es otro usuario. | No se ofrecen las acciones de eliminar ni compartir. | Superada |
| INI-006 | Abrir partida | Pulsar una tarjeta de partida. | Se navega a la pantalla de selección correspondiente a esa partida. | Superada |
| INI-007 | Cancelar eliminación | Iniciar la eliminación y pulsar «Cancelar». | La partida permanece y no se llama al repositorio para eliminarla. | Superada |
| INI-008 | Confirmar eliminación | Iniciar la eliminación y confirmar. | Se llama al repositorio y se actualiza la lista de partidas. | Superada |
| INI-009 | Cancelar cierre de sesión | Pulsar cerrar sesión y cancelar. | No se llama al repositorio de autenticación. | Superada |
| INI-010 | Confirmar cierre de sesión | Confirmar el cierre. | Se llama al método de cierre de sesión del repositorio. | Superada |
| INI-011 | Error al cerrar sesión | Provocar un error en el repositorio. | Se muestra el aviso de error y se recupera el botón de cierre de sesión. | Superada |
| INI-012 | Crear partida | Elegir género, opción Unisex y nombre. | Se crea la partida con los argumentos correctos, se actualiza la lista y se abre su pantalla de selección. | Superada |

**Resultado actual:** 12 pruebas superadas de 12.


## 4. Resumen de cobertura

| Componente | Pruebas definidas | Superadas | Pendientes de ejecución |
|---|---:|---:|---:|
| AccesoScreen | 6 | 6 | 0 |
| PerfilScreen | 6 | 6 | 0 |
| InicioScreen | 12 | 12 | 0 |
| **Total** | **24** | **24** | **0** |

Este resumen se actualizará conforme se implementen y ejecuten nuevas pruebas.

---

## 5. Componentes pendientes de documentar

Los siguientes componentes forman parte del alcance previsto en la estrategia de pruebas. Sus casos individuales se incorporarán a este catálogo antes de implementar sus correspondientes archivos de test.

| Área | Componente | Archivo de test previsto | Estado |
|---|---|---|---|
| Inicio | InicioScreen | `test/components/inicio/inicio_screen_test.dart` | Superado |
| Inicio | NuevaPartidaScreen | `test/components/inicio/nueva_partida_screen_test.dart` | Pendiente |
| Selección | SeleccionNombresScreen | `test/components/seleccion/seleccion_nombres_screen_test.dart` | Pendiente |
| Selección | TarjetaDeslizable | `test/components/seleccion/tarjeta_deslizable_test.dart` | Pendiente |
| Guardados | NombresGuardadosScreen | `test/components/guardados/nombres_guardados_screen_test.dart` | Pendiente |
| Guardados | ComparacionCoincidenciasScreen | `test/components/guardados/comparacion_coincidencias_screen_test.dart` | Pendiente |
| Invitaciones | InvitacionPartidaDialog | `test/components/invitaciones/invitacion_partida_dialog_test.dart` | Pendiente |
| Invitaciones | UnirsePartidaDialog | `test/components/invitaciones/unirse_partida_dialog_test.dart` | Pendiente |
| Widgets | TarjetaNombre | `test/components/widgets/tarjeta_nombre_test.dart` | Pendiente |
| Widgets | TarjetaNombreReverso | `test/components/widgets/tarjeta_nombre_reverso_test.dart` | Pendiente |
| Widgets | TarjetaFragmentada | `test/components/widgets/tarjeta_fragmentada_test.dart` | Pendiente |
| Aplicación | MiAplicacion | `test/components/app/mi_aplicacion_test.dart` | Pendiente |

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
| 16/12/2026 | Se validan las 12 pruebas de InicioScreen (INI-001 a INI-012). Las 24 pruebas de componentes definidas están superadas. La suite global alcanza 66/66 pruebas superadas y `flutter analyze` finaliza sin avisos. |
| 16/12/2026 | Se validan las 6 pruebas de PerfilScreen. Las 12 pruebas de AccesoScreen y PerfilScreen están superadas. |
| 16/12/2026 | Creación del catálogo. Incorporación de los casos de AccesoScreen y PerfilScreen. |

