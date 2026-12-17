# Aplicación Nombres — Estado del proyecto y próximos pasos

**Última actualización:** 17 de diciembre de 2026  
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

Se ha completado la implementación de las pruebas de componentes correspondientes a los grupos documentados en el catálogo.

Estado registrado:
- 66/66 tests superados en la última validación global confirmada.
- `flutter analyze` sin incidencias en esa validación.
- Pruebas de `AccesoScreen`, `PerfilScreen` e `InicioScreen` implementadas.
- Fakes de los repositorios preparados para aislar las dependencias.

La cifra de tests debe actualizarse cuando se realice una nueva ejecución global. No debe interpretarse como una garantía de que el número siga siendo el mismo después de nuevos cambios.

### Pruebas E2E

Existe un plan documentado con 24 casos E2E distribuidos en cuatro bloques:

1. Acceso, perfil y ciclo de vida de sesión.
2. Gestión de partidas.
3. Selección de nombres, elecciones y nombres guardados.
4. Invitaciones, unión a partidas y sincronización.

**Estado de la revisión técnica: completada.**

Se han contrastado los 24 casos con la implementación actual y se han actualizado los resultados esperados que no coincidían con el comportamiento real.

Casos ajustados:
- E2E-06: precisión del tratamiento de errores durante la carga inicial.
- E2E-10: identificación de la ausencia de tratamiento de errores y reintento en la carga de partidas de `InicioScreen`.
- E2E-11: aclaración del comportamiento de cancelación durante la creación de partidas.
- E2E-19: diferenciación entre nombres guardados y comparación detallada de coincidencias.
- E2E-23: aclaración del comportamiento cuando no está disponible `InvitacionesRepository`.
- E2E-24: diferenciación del control de recargas simultáneas entre las dos pantallas.

La revisión ha identificado dos aspectos que requieren atención:
- E2E-10: implementar un estado de error controlado y una opción de reintento en la carga de partidas.
- E2E-23: comprobar el comportamiento de unión cuando las dependencias están disponibles, además del caso en que el repositorio no está disponible.

**Importante:** los 24 casos constituyen una especificación de pruebas. Todavía no existe una suite `integration_test/` implementada ni se han ejecutado estos flujos como una suite E2E completa.

Antes de implementar las pruebas habrá que terminar de concretar su clasificación, las dependencias y los selectores estables necesarios.

### Integración Supabase

La estrategia contempla una suite específica para probar los repositorios y adaptadores reales contra Supabase.

Todavía está pendiente:
- Crear un proyecto Supabase independiente para pruebas.
- Implementar las pruebas de integración, comenzando por `NombresSupabaseRepository`.
- Ampliar progresivamente la cobertura al resto de repositorios y operaciones.

### Seguridad de las pruebas

No se utilizará el proyecto Supabase actual de la aplicación para pruebas automatizadas destructivas.

Las pruebas que creen, modifiquen o eliminen datos en backend deberán ejecutarse en un proyecto independiente y con datos aislados.

---

## 6. Próximos pasos acordados

El trabajo actual está centrado en completar la estrategia de calidad y las pruebas automatizadas. Se seguirá este orden, sin abordar varias fases simultáneamente.

### Fase 1 — Revisión técnica de los 24 casos E2E

**Estado: revisión funcional completada.**

Se han contrastado los 24 casos del plan E2E con el código de la rama `tests-componentes`.

La revisión ha permitido:
- Confirmar los comportamientos que coinciden con la implementación.
- Corregir los resultados esperados que no reflejaban el comportamiento real.
- Identificar las carencias funcionales que deben resolverse antes de considerar superados determinados casos.
- Diferenciar los comportamientos de pantallas que inicialmente estaban descritos de forma demasiado genérica.

Quedan identificados como aspectos pendientes:
- E2E-10: gestión de errores y reintento en la carga de partidas.
- E2E-23: completar la comprobación del flujo de unión con dependencias disponibles.

Antes de implementar los tests habrá que completar la clasificación de dependencias de cada caso y concretar los selectores y las claves `Key` necesarios.

No implementar los E2E hasta cerrar esta preparación.

### Fase 2 — Implementación de E2E controlados

**Estado: pendiente.**

Implementar primero los flujos que puedan probarse sin conexión a Supabase, utilizando repositorios fake y dependencias controladas.

Los tests deben comprobar flujos completos de interfaz y navegación, sin depender de servicios externos ni datos reales.

### Fase 3 — Preparación de Supabase staging

**Estado: pendiente.**

Crear un proyecto Supabase independiente destinado exclusivamente a pruebas.

Antes de utilizarlo:
- Configurar el esquema y las funciones necesarias.
- Preparar las políticas RLS.
- Definir los usuarios y datos de prueba.
- Establecer un procedimiento seguro de limpieza.
- Separar sus credenciales de las del proyecto utilizado por la aplicación.

No utilizar el proyecto Supabase actual para pruebas destructivas.

### Fase 4 — Pruebas de integración Supabase

**Estado: pendiente.**

Implementar pruebas con las implementaciones reales de los repositorios.

Comenzar por `NombresSupabaseRepository` y ampliar progresivamente al resto de repositorios.

Comprobar lectura, transformación de datos, operaciones de escritura, permisos y gestión de errores según corresponda.

### Fase 5 — E2E con backend real

**Estado: pendiente.**

Automatizar los flujos completos que necesiten Supabase staging.

Comprobar especialmente:
- Persistencia.
- Separación de datos entre usuarios.
- Permisos y RLS.
- Invitaciones y aceptación.
- RPC.
- Sincronización Realtime.

### Fase 6 — Suite de regresión

**Estado: pendiente.**

Seleccionar las pruebas críticas de las suites existentes y añadir las necesarias para proteger defectos históricos que no estén cubiertos.

### Fase 7 — Integración continua

**Estado: pendiente.**

Configurar la ejecución automatizada de las suites y el análisis estático.

Revisar el workflow de despliegue existente antes de introducir cambios. No alterar el despliegue como efecto colateral de incorporar pruebas.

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

---


### Trabajo en curso

**Preparación para la implementación de pruebas E2E.**

La revisión funcional de los 24 casos está completada y el documento `docs/plan_de_pruebas_e2e.md` está actualizado.

Se han identificado dos aspectos pendientes en la implementación:
- E2E-10: tratamiento de errores y reintento en la carga de partidas.
- E2E-23: completar la validación del flujo de unión con dependencias disponibles.

### Siguiente paso

Completar la clasificación de los 24 casos E2E según sus dependencias:

- E2E controlados con fakes o dependencias inyectadas.
- Casos que requieren Supabase real.
- Casos que requieren dos usuarios.
- Casos que dependen de RPC o Realtime.

Identificar también los selectores y las claves `Key` necesarios.

Después se implementarán primero los E2E controlados. La preparación de Supabase staging y las pruebas contra backend real se abordarán en las fases posteriores.

