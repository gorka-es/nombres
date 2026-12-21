# Aplicación Nombres — Estado del proyecto y próximos pasos

**Última actualización:** 21 de diciembre de 2026 
**Proyecto:** Aplicación elección nombre  
**Repositorio:** https://github.com/gorka-es/nombres  
**Rama de trabajo:** `tests-componentes`
**Rama protegida:** `local` (no modificar)  
**Aplicación web:** https://gorka-es.github.io/nombres/

Este documento sirve como referencia de continuidad para futuras conversaciones sobre el desarrollo de la aplicación. Debe mantenerse actualizado cuando se completen fases o se tomen decisiones nuevas.

## Checklist general del proyecto

Marca cada casilla cuando la tarea esté terminada. Las tareas ya verificadas aparecen marcadas; las pendientes permanecen sin marcar. Actualiza esta lista al cerrar cada fase.

### Base de la aplicación
- [x] Proyecto Flutter creado y funcionando.
- [x] Repositorio GitHub y ramas de trabajo configurados.
- [x] Despliegue de Flutter Web en GitHub Pages funcionando.
- [x] Supabase conectado a la aplicación.
- [x] Inicio de sesión con Google configurado.
- [x] Perfiles de usuario guardados en Supabase.
- [x] Catálogo de nombres cargado desde Supabase.

### Migración y persistencia en Supabase
- [x] Partidas migradas a Supabase (`games`).
- [x] Membresía del creador registrada (`game_members`).
- [x] Elecciones migradas a Supabase (`name_choices`).
- [x] Persistencia de partidas y elecciones comprobada al volver a entrar.
- [x] Creación, consulta y eliminación de partidas probadas.
- [x] Guardado, modificación y recuperación de elecciones probados.
- [x] `flutter analyze` sin errores tras la migración.
- [x] `flutter test` superado tras la migración.
- [x] Commit de la migración realizado.
- [x] Confirmar que el commit está subido a GitHub (`git push`).

### Pendiente — limpieza de código
- [x] Revisar referencias a `AlmacenamientoLocalRepository` y `AlmacenamientoRepository`.
- [x] Revisar servicios antiguos y usos de `SharedPreferences`.
- [x] Comprobar si `BienvenidaScreen` y otros componentes antiguos siguen teniendo referencias.
- [x] Eliminar solo el código obsoleto confirmado, sin retirar el catálogo local de nombres.
- [x] Ejecutar `dart format`, `flutter analyze` y `flutter test`.
- [x] Repetir las pruebas manuales en Chrome después de la limpieza.

### Compartir partidas
- [x] Diseñar e implementar el flujo de invitación mediante código.
- [x] Implementar aceptación de invitaciones.
- [x] Permitir que los miembros vean las partidas compartidas.
- [x] Mantener las elecciones separadas por usuario.
- [x] Implementar la visualización y comparación de coincidencias.
- [x] Incorporar pruebas de componentes para los flujos implementados.
- [ ] Completar las pruebas de integración Supabase y E2E con backend real.
- [ ] Verificar el flujo completo con dos cuentas distintas en un entorno de pruebas independiente.
- [ ] Revisar y validar las políticas RLS en el entorno de pruebas.

### Pendiente — autenticación y experiencia
- [ ] Revisar errores y casos límite de inicio y cierre de sesión.
- [ ] Revisar el cambio entre cuentas.
- [ ] Valorar la recuperación de acceso si procede.
- [ ] Valorar la incorporación de Apple Sign In.

### Pendiente — iOS y publicación
- [ ] Revisar la configuración iOS del proyecto.
- [ ] Preparar un entorno macOS con Xcode o CI con runner Mac.
- [ ] Configurar identificador de paquete, firma y capacidades necesarias.
- [ ] Preparar Apple Developer y App Store Connect.
- [ ] Compilar y probar la aplicación iOS.
- [ ] Revisar diseño y funcionamiento en distintos tamaños de móvil.
- [ ] Revisar seguridad RLS y sincronización entre dispositivos.
- [ ] Preparar la versión final para publicación.

---


## 1. Cómo trabajar en este proyecto

Estas indicaciones son importantes para continuar el desarrollo:

- Consultar el código actual del repositorio GitHub antes de proponer cambios que dependan de su implementación.
- No solicitar al usuario que pegue todos los archivos del proyecto. Consultar los archivos concretos que sean necesarios en la rama de trabajo.
- El usuario trabaja en Windows y no dispone de Mac.
- El alcance actual de pruebas automatizadas se limita a Flutter Web y `flutter_test`/`testWidgets`, ejecutados mediante `flutter test` desde Windows.
- Chrome es el navegador objetivo para validar la aplicación web.
- No se utilizará `integration_test` para automatizar pruebas en Chrome, aunque la dependencia esté declarada actualmente en `pubspec.yaml`.
- Las pruebas Android e iOS quedan fuera del alcance actual.
- Cuando haya que modificar un archivo, proporcionar la ruta exacta y el contenido completo actualizado para que el usuario lo cree o sustituya manualmente.
- El asistente no debe modificar ni subir archivos directamente a GitHub. El usuario crea los archivos, ejecuta las pruebas y realiza los commits y pushes.
- Dar instrucciones concretas, ordenadas y paso a paso.
- Si el usuario confirma que un paso está correcto, avanzar al siguiente.
- Después de cambios, ejecutar primero `dart format` cuando corresponda, después `flutter analyze` y `flutter test`.
- Si aparece un error, detenerse y determinar si procede del test o del código de producción antes de modificar nada.
- No hacer commit ni push hasta que los cambios estén probados y el usuario lo solicite o se acuerde hacerlo.
- No eliminar datos de Supabase, usuarios, partidas, elecciones ni datos locales sin una razón clara y confirmación cuando proceda.
- No repetir claves, contraseñas ni secretos. No incluirlos en documentos ni comandos compartidos.
- Evitar soluciones de pago cuando exista una alternativa gratuita razonable.
- Mantener intacta la rama `local` mientras se trabaja en la rama de pruebas `tests-componentes`.
- Para compilar y firmar iOS será necesario un Mac con Xcode o un servicio de CI que proporcione un entorno Mac.

---

## 2. Entorno técnico

- Flutter: **3.47.7 stable**
- Dart: **3.13.5**
- Sistema: Windows 10 Pro 64-bit
- Editor: Visual Studio Code
- Android Studio instalado
- Git: 2.52.0
- Ruta del proyecto local: `D:\Proyectos\Nombres\nombres`
- Rama de trabajo actual: `tests-componentes`
- Rama `local`: debe permanecer intacta.
- Repositorio GitHub: `https://github.com/gorka-es/nombres.git`
- Despliegue web GitHub Pages: `https://gorka-es.github.io/nombres/`
- Supabase: proyecto alojado en `https://pukuahfmqwhvtanvikot.supabase.co`

La URL y la clave pública de Supabase se configuran mediante `--dart-define` en desarrollo y mediante GitHub Secrets en el despliegue. **No guardar claves en este documento.**

### GitHub Pages

El workflow `.github/workflows/deploy.yml` ya funciona con Flutter 3.47.7 y despliega Flutter Web en GitHub Pages. Usa el base href `/nombres/` y los secretos de repositorio:

- `SUPABASE_URL`
- `SUPABASE_PUBLISHABLE_KEY`

No modificar el workflow si no es necesario.

---

## 3. Arquitectura y estado actual

La aplicación está desarrollada en Flutter y utiliza Supabase para autenticación, perfiles, partidas y elecciones.

### Autenticación y perfiles — completado

- Inicio de sesión con Google configurado.
- Supabase Auth mantiene la sesión hasta que el usuario cierre sesión.
- Al iniciar la aplicación, si existe sesión válida se accede al flujo autenticado.
- Los perfiles se guardan en la tabla `profiles`.
- Si `display_name` está vacío o es nulo, la aplicación debe solicitar el nombre al usuario.
- La información del perfil está asociada al identificador de usuario de Supabase.

Apple Sign In se dejó expresamente para más adelante.

### Partidas — migración a Supabase completada

- Las partidas se crean en la tabla `games`.
- Se recuperan desde Supabase al iniciar la sesión.
- Se eliminan desde Supabase.
- Se crea la pertenencia del creador en `game_members`.
- La aplicación utiliza un identificador local numérico para la UI y un UUID para relacionar los registros en Supabase.
- La creación, recuperación y eliminación se probaron manualmente.

### Elecciones de nombres — migración a Supabase completada

Los estados disponibles son:

- `meGusta`
- `favorito`
- `descartado`

Las elecciones se guardan en `name_choices`, identificadas por partida, usuario y nombre. Se comprobó que:

- Se pueden guardar elecciones.
- Se puede cambiar «Me gusta» por «Favorito».
- Un «Me gusta» no debe rebajar un favorito.
- Las elecciones se recuperan al volver a entrar en una partida.
- Se pueden eliminar elecciones.

Las elecciones son independientes por usuario, también cuando varios usuarios participan en una misma partida compartida.

### Catálogo de nombres — migrado a Supabase

El catálogo de nombres se carga desde la tabla `names` de Supabase mediante `NombresSupabaseRepository`.

El repositorio:

- Recupera los campos `id`, `name`, `gender`, `references_text` y `meaning`.
- Ordena los nombres alfabéticamente.
- Clasifica los nombres en masculinos, femeninos y unisex.
- Normaliza las variantes de género recibidas.
- Mantiene los nombres cargados en memoria para evitar repetir la consulta durante la ejecución.

`main.dart` carga el catálogo antes de iniciar la aplicación.

Los CSV que puedan permanecer en `assets/data` ya no son la fuente utilizada por este repositorio. No deben eliminarse sin comprobar antes todas sus referencias en el código y los tests.

---

## 4. Base de datos Supabase

Esquema principal conocido:

### `profiles`

- `id` UUID, clave primaria y referencia a `auth.users(id)` con `on delete cascade`.
- `display_name` texto nullable.
- `created_at` y `updated_at` timestamps.

### `games`

- `id` UUID, clave primaria.
- `name` texto.
- `gender` texto: `Masculino` o `Femenino`.
- `created_by` UUID, referencia a `auth.users(id)`.
- `created_at`, `updated_at`.
- `include_unisex` booleano, por defecto `false`.

### `game_members`

- `game_id` UUID, referencia a `games(id)` con `on delete cascade`.
- `user_id` UUID, referencia a `auth.users(id)` con `on delete cascade`.
- `role` texto: `owner` o `member`.
- `joined_at`.
- Clave primaria compuesta (`game_id`, `user_id`).

### `names`

Tabla que contiene el catálogo de nombres utilizado por la aplicación.

Campos consultados por `NombresSupabaseRepository`:

- `id`
- `name`
- `gender`
- `references_text`
- `meaning`

La aplicación obtiene el catálogo desde esta tabla de Supabase.

### `name_choices`

- `game_id` UUID.
- `user_id` UUID.
- `name_id` texto, referencia a `names(id)`.
- `state` texto: `meGusta`, `favorito` o `descartado`.
- `updated_at`.
- Clave primaria compuesta (`game_id`, `user_id`, `name_id`).
- Relación con `game_members(game_id,user_id)`.

### Seguridad RLS y acceso de miembros

La aplicación dispone de un flujo de invitaciones mediante código:

- El propietario puede generar, consultar, regenerar y revocar invitaciones.
- Otro usuario puede aceptar una invitación.
- Las partidas compartidas se recuperan mediante `PartidasSupabaseRepository`.
- El repositorio consulta las partidas accesibles al usuario y obtiene su propietario desde `created_by`.
- Las elecciones permanecen separadas por usuario.

La consulta de partidas no filtra explícitamente por `created_by` en el repositorio. La visibilidad de las partidas propias y compartidas depende de las políticas RLS de Supabase.

**Pendiente de validación:**
- Auditar las políticas RLS reales del proyecto Supabase.
- Verificar que un miembro autorizado puede consultar la partida y sus datos.
- Verificar que un usuario no puede acceder a partidas ajenas sin invitación.
- Comprobar los permisos de propietario y miembro.
- Repetir las comprobaciones con dos cuentas en un proyecto Supabase independiente.

El código de la aplicación contempla partidas compartidas, pero esto no sustituye la validación independiente de las políticas de seguridad del backend.

---

## 5. Estado de las pruebas y última fase completada

La estrategia de calidad y pruebas está documentada en:

- `docs/estrategia_pruebas_y_criterios_calidad_nombres.md`
- `docs/catalogo_pruebas_componentes.md`
- `docs/plan_de_pruebas_e2e.md`


### Pruebas de componentes

Se ha ampliado la cobertura automatizada de componentes y de los flujos de selección de nombres.

Estado actual:

- AccesoScreen: 6 pruebas superadas.
- PerfilScreen: 6 pruebas superadas.
- InicioScreen: 20 pruebas superadas.
- InvitacionPartidaDialog: 8 pruebas superadas.
- UnirsePartidaDialog: 15 pruebas superadas.
- TarjetaNombre: 5 pruebas superadas.
- TarjetaDeslizable: 1 prueba superada.
- SeleccionNombresScreen: 1 prueba de integración controlada superada.

**Total documentado: 62 pruebas de componentes superadas.**

La prueba de SeleccionNombresScreen comprueba el funcionamiento conjunto del modo lectura y los gestos de decisión mediante repositorios fake.

La cobertura de TarjetaNombre y TarjetaDeslizable se refiere específicamente al nuevo modo lectura. No implica que todos los comportamientos de estos componentes estén completamente cubiertos.

El total de pruebas de componentes no debe confundirse con el total de tests del proyecto.

### Validación global más reciente

El usuario ha confirmado:

- `flutter analyze`: sin errores ni avisos.
- `flutter test`: 106 tests superados (`106 All tests passed!`).

Las 106 pruebas incluyen las 62 pruebas de componentes documentadas, además de pruebas técnicas, de repositorios fake y el nuevo flujo E2E-10.


### Entorno y tecnología de pruebas

- Sistema de trabajo: Windows.
- Aplicación: Flutter Web.
- Navegador objetivo: Chrome.
- Automatización: `flutter_test` y `testWidgets`.
- Ejecución de pruebas: `flutter test`.
- Análisis estático: `flutter analyze`.
- No se utilizará `integration_test` para Chrome.
- La dependencia `integration_test` permanece declarada actualmente en `dev_dependencies` de `pubspec.yaml`, pero no forma parte de la estrategia de ejecución acordada.
- Android e iOS quedan fuera del alcance actual de pruebas.


### Nueva funcionalidad — Modo lectura de tarjetas

Se ha implementado en la rama `tests-componentes` un modo de lectura para las descripciones de las tarjetas de nombres.

Comportamiento acordado:

- El modo predeterminado mantiene los gestos originales de decisión.
- La descripción muestra un indicador discreto «Leer».
- Al pulsar la descripción se activa el modo lectura.
- El contenido de la descripción puede desplazarse verticalmente para leerlo completo.
- Mientras está activo, los gestos de decisión quedan deshabilitados.
- Al pulsar «Cerrar», se recupera el modo de decisión y sus gestos.
- Cambiar de nombre restablece el modo de decisión.
- Entrar y salir del modo lectura no debe modificar la elección ni el nombre actual.
- No se modifica el tamaño exterior de la tarjeta.
- La pantalla de nombres guardados queda fuera de esta modificación.

La funcionalidad dispone de siete pruebas automatizadas entre TarjetaNombre, TarjetaDeslizable y SeleccionNombresScreen.

**Pendiente:** validación manual de los gestos táctiles en dispositivos físicos Android e iOS. Las pruebas automatizadas ejecutadas en Windows/Flutter Web no sustituyen esta comprobación.


### Pruebas E2E

Existe un plan documentado con 24 escenarios E2E distribuidos en cuatro bloques:

1. Acceso, perfil y ciclo de vida de sesión.
2. Gestión de partidas.
3. Selección de nombres, elecciones y nombres guardados.
4. Invitaciones, unión a partidas y sincronización.

La revisión funcional y la clasificación técnica están completadas.

Las pruebas de componentes actuales cubren partes de esos escenarios, incluyendo la invitación y la aceptación desde InicioScreen. Sin embargo, no debe afirmarse que los 24 escenarios E2E estén implementados como flujos completos.

**E2E-10 — Superado:**

- Se ha corregido el tratamiento de errores durante la carga de partidas en `InicioScreen`.
- Se muestra un indicador de carga, un mensaje de error y una opción para reintentar.
- Se ha incorporado `test/suites/inicio_carga_partidas_test.dart`.
- La prueba utiliza `FakePartidasRepository` para provocar un error inicial y comprobar la recuperación mediante un segundo intento.
- La prueba está superada y no necesita Supabase real.

Esto no significa que los 24 escenarios E2E estén implementados como flujos completos. Los restantes siguen pendientes de planificación y ejecución.

### Integración Supabase y backend real

Todavía está pendiente:

- Crear un proyecto Supabase independiente para pruebas.
- Implementar las pruebas de integración con los repositorios reales.
- Validar las políticas RLS.
- Validar las RPC de participantes e invitaciones.
- Validar la aceptación de invitaciones con dos usuarios.
- Comprobar la sincronización Realtime.

Los fakes permiten comprobar la lógica de interfaz y las interacciones, pero no sustituyen las pruebas contra el backend real.

No se utilizará el proyecto Supabase actual para pruebas automatizadas destructivas.

### Suite antigua

`test/suites/auth_y_ciclo_vida_test.dart` continúa en el proyecto.

Antes de retirarla se comparará su cobertura con las nuevas pruebas y se conservarán los comportamientos útiles que todavía no estén protegidos.

---

## 6. Próximos pasos acordados

E2E-10 está resuelto y superado. Los siguientes trabajos se centran en ampliar la cobertura sin duplicar pruebas existentes y preparar la validación contra un backend independiente.

### Validación pendiente — Modo lectura

- Probar la apertura y cierre de lectura en dispositivos físicos.
- Comprobar el desplazamiento vertical de descripciones largas.
- Comprobar que no se producen favoritos o descartes accidentales.
- Verificar que los gestos originales se recuperan al cerrar.
- Confirmar que no hay regresiones en la pantalla de nombres guardados.

Las pruebas automatizadas de Flutter Web están superadas. Esta validación física sigue pendiente.

### Bloque 1 — Flujos controlados adicionales

- Continuar con los escenarios E2E que aporten cobertura adicional real.
- Utilizar `flutter_test` y `testWidgets`.
- Reutilizar los cinco fakes existentes.
- No duplicar pruebas de componentes que ya cubran suficientemente un comportamiento.
- Mantener E2E-10 como caso superado.
- No utilizar `integration_test` para Chrome.

### Bloque 2 — Preparación de Supabase staging

Crear un proyecto Supabase independiente destinado exclusivamente a pruebas.

Antes de utilizarlo:
- Configurar el esquema y las funciones necesarias.
- Preparar las políticas RLS.
- Definir los usuarios y datos de prueba.
- Establecer un procedimiento seguro de limpieza.
- Separar sus credenciales de las del proyecto utilizado por la aplicación.

No utilizar el proyecto Supabase actual para pruebas destructivas.

### Bloque 3 — Pruebas de integración Supabase

Implementar pruebas con las implementaciones reales de los repositorios.

Comenzar por `NombresSupabaseRepository` y ampliar progresivamente al resto de repositorios y operaciones.

Comprobar lectura, transformación de datos, operaciones de escritura, permisos y gestión de errores.

### Bloque 4 — Validación con backend real

Ejecutar en Supabase staging las validaciones complementarias identificadas en el plan E2E.

Comprobar especialmente:
- Permisos y políticas RLS.
- Acceso a partidas compartidas.
- Separación de datos entre usuarios.
- Invitaciones y aceptación mediante RPC.
- Consulta de participantes.
- Sincronización Realtime con dos usuarios.

### Bloque 5 — Regresión e integración continua

Seleccionar las pruebas críticas de las suites existentes y configurar posteriormente la ejecución automatizada en CI.

- Ejecutar las suites de pruebas.
- Ejecutar el análisis estático.
- Revisar el workflow de despliegue existente antes de introducir cambios.
- No alterar el despliegue como efecto colateral de incorporar pruebas.

### Mantenimiento de las suites existentes

`test/suites/auth_y_ciclo_vida_test.dart` continúa en el proyecto.

Antes de retirarla se comparará su cobertura con las nuevas pruebas y se conservarán los comportamientos útiles que todavía no estén protegidos.

---

## 7. Decisiones y restricciones que no deben olvidarse

- Supabase es la fuente de verdad para autenticación, perfiles, partidas, elecciones y catálogo de nombres.
- El catálogo de nombres se obtiene desde la tabla `names` mediante `NombresSupabaseRepository`.
- Los CSV que permanezcan en `assets/data` no deben considerarse la fuente activa del catálogo. No eliminarlos sin comprobar previamente todas sus referencias.
- Las elecciones pertenecen a cada usuario, incluso cuando una partida se comparte.
- Las funcionalidades de partidas compartidas e invitaciones deben respetar los permisos del propietario y de los miembros.
- Las pruebas de componentes deben utilizar dependencias controladas y no depender de Supabase real.
- Las pruebas de integración Supabase y los E2E con backend real deben utilizar un proyecto independiente de staging.
- No ejecutar pruebas destructivas contra el proyecto Supabase actual.
- No incluir claves privadas, credenciales `service_role` ni otros secretos en el repositorio o la documentación.
- Apple Sign In continúa pospuesto.
- No se dispone de Mac. Para compilar y firmar iOS será necesario un entorno macOS con Xcode o un servicio CI con runner Mac.
- Mantener intacta la rama `local` mientras se trabaja en `tests-componentes`.
- El alcance actual de las pruebas automatizadas se limita a Flutter Web y `flutter_test`/`testWidgets` desde Windows.
- No se utilizará `integration_test` para Chrome. La dependencia permanece declarada en `pubspec.yaml`, pero no forma parte de la estrategia actual.
- Las pruebas Android e iOS están fuera del alcance actual.

---



### Estado de la rama de trabajo

La rama de trabajo es `tests-componentes`.

**Funcionalidades y pruebas incorporadas:**

- Modo lectura de tarjetas, publicado en GitHub en el commit `02ab77f`.
- Tratamiento de errores y reintentos de carga de partidas en `InicioScreen`.
- Prueba E2E-10 en `test/suites/inicio_carga_partidas_test.dart`.

**Validación local confirmada:**

- `flutter analyze`: sin errores.
- `flutter test`: 106 tests superados.

**Pendiente:**

- Validación manual del modo lectura en dispositivos físicos.
- Continuar los flujos controlados que aporten cobertura adicional.
- Preparar Supabase staging y las pruebas de integración.
- Validar el backend real y configurar CI.
- Revisar la suite antigua antes de retirarla.

Los cambios de E2E-10 están validados localmente, pero todavía están pendientes de commit y publicación en GitHub.

La rama `local` permanece intacta.


