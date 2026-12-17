# Aplicación Nombres — Estado del proyecto y próximos pasos

**Última actualización:** 13 de diciembre de 2026  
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

### Pendiente — compartir partidas
- [ ] Diseñar el flujo de invitación (enlace o código).
- [ ] Implementar aceptación y rechazo de invitaciones.
- [ ] Permitir que los miembros vean las partidas compartidas.
- [ ] Revisar y adaptar las políticas RLS para propietarios y miembros.
- [ ] Mantener las elecciones separadas por usuario.
- [ ] Mostrar y comparar las coincidencias entre participantes.
- [ ] Probar el flujo completo con dos cuentas distintas.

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

Las elecciones son por usuario, aunque en el futuro varios usuarios puedan participar en una misma partida.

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

### Seguridad RLS y limitación actual de miembros

Las políticas se ajustaron para evitar recursión entre `games` y `game_members`.

Actualmente, la consulta de partidas está restringida al creador (`games.created_by = auth.uid()`) y la política de lectura de membresías permite al usuario ver su propia fila de `game_members`. La inserción de membresía permite al creador añadir su propia pertenencia.

Esto significa que **la estructura de miembros existe, pero compartir partidas con otros usuarios todavía no está implementado**. Antes de habilitar invitaciones habrá que diseñar y revisar cuidadosamente las políticas RLS para permitir acceso a miembros autorizados sin reintroducir recursión ni abrir datos de otros usuarios.

---

## 5. Última fase completada y pruebas

Se completó la migración de partidas y elecciones desde almacenamiento local a Supabase.

Se realizaron las siguientes comprobaciones:

- `flutter analyze`: sin errores.
- `flutter test`: todos los tests pasaron.
- En Chrome se creó una partida y se comprobó su registro en `games`.
- Se comprobó que la partida aparecía en la lista.
- Se corrigió un problema por el que las elecciones no encontraban el UUID de una partida creada durante la sesión: el repositorio de elecciones actualiza el mapa de partidas cuando lo necesita.
- Se comprobó que los nombres cargaban correctamente.
- Se guardaron y recuperaron elecciones al salir y volver a entrar en la partida.

El usuario confirmó que todo funcionó correctamente.

### Git

El usuario confirmó que había realizado el **commit** de los cambios de migración.

En la comprobación anterior a ese commit, `git status` mostraba ocho archivos modificados:

- `lib/app_dependencies.dart`
- `lib/data/local/almacenamiento_local_repository.dart`
- `lib/data/supabase/elecciones_supabase_repository.dart`
- `lib/data/supabase/partidas_supabase_repository.dart`
- `lib/main.dart`
- `lib/models/eleccion_nombre.dart`
- `lib/models/nombre.dart`
- `lib/repositories/almacenamiento_repository.dart`

También aparecía `.vscode/` como carpeta no rastreada. Se decidió no incluirla en el commit.

**Pendiente de confirmar:** si, además del commit, el usuario ya ejecutó `git push origin arquitectura-supabase`. No asumir que el commit está publicado en GitHub hasta confirmarlo.

---

## 6. Próximos pasos acordados

El orden de trabajo propuesto es el siguiente. No empezar varias fases a la vez.

### Fase 1 — Limpieza de arquitectura y código obsoleto

**Siguiente tarea recomendada.**

Revisar el código actual y retirar únicamente lo que haya quedado obsoleto tras la migración a Supabase:

- `AlmacenamientoLocalRepository`.
- `AlmacenamientoRepository`.
- Servicios antiguos que utilicen `SharedPreferences` para persistir partidas o elecciones.
- Pantallas y código sin referencias, por ejemplo `BienvenidaScreen`, si se confirma que ya no se utiliza.
- Dependencias de `SharedPreferences` que hayan quedado sin uso, pero solo después de comprobar todas las referencias.

Precauciones:

- No retirar `NombresLocalRepository`, `NombresService` ni los CSV del catálogo.
- No borrar los valores antiguos de `SharedPreferences` de forma indiscriminada. Por ahora pueden permanecer como datos dormidos; no es necesario borrarlos para que Supabase sea la fuente principal.
- Comprobar referencias antes de eliminar clases, servicios, imports o dependencias.
- Mantener la compatibilidad con los tests.
- Tras cada grupo coherente de cambios, ejecutar formato, análisis y tests.

Resultado esperado: una arquitectura más sencilla en la que Supabase sea la única fuente de persistencia de partidas y elecciones, mientras el catálogo de nombres continúa siendo local.

### Fase 2 — Verificación posterior a la limpieza

Ejecutar:

```bash
dart format lib test
flutter analyze
flutter test
```

Después probar en Chrome:

1. Iniciar sesión con Google.
2. Verificar el perfil.
3. Crear una partida.
4. Cerrar y volver a abrir la aplicación.
5. Comprobar que la partida sigue apareciendo.
6. Entrar en la partida y comprobar que se carga el catálogo.
7. Marcar nombres como «Me gusta» y «Favorito».
8. Salir y volver a entrar y comprobar que se conservan.
9. Eliminar una partida de prueba y comprobar que desaparece.

No hacer commit/push hasta que la fase esté probada.

### Fase 3 — Compartir partidas entre usuarios

Es una funcionalidad prioritaria pendiente.

La base de datos ya tiene `game_members`, pero el flujo de invitación y acceso compartido no existe todavía.

Diseñar antes de programar:

- Cómo se invita a otra persona (por ejemplo, mediante enlace o código).
- Cómo se identifica al destinatario.
- Cómo acepta o rechaza una invitación.
- Cómo se registra la pertenencia en `game_members`.
- Cómo se muestran las partidas propias y las compartidas.
- Cómo se protege el acceso con RLS.
- Qué puede hacer el propietario y qué puede hacer un miembro.
- Cómo se mantienen las elecciones separadas por usuario.
- Cómo se comparan las elecciones entre participantes para identificar coincidencias.

No asumir que basta con cambiar la consulta de `games`: habrá que actualizar repositorios, políticas RLS y pantallas de forma coordinada.

### Fase 4 — Mejoras de autenticación

Después de compartir partidas:

- Revisar errores de inicio de sesión y cierre de sesión.
- Revisar el comportamiento cuando cambia la cuenta.
- Revisar recuperación de acceso si procede para el proveedor utilizado.
- Valorar Apple Sign In, que se pospuso anteriormente.

### Fase 5 — Preparación de iOS

El usuario no dispone de Mac. Flutter permite desarrollar desde Windows, pero para generar y firmar una aplicación iOS se necesitará un entorno macOS con Xcode, ya sea un Mac propio/prestado o un servicio CI con runner Mac.

Pendiente:

- Revisar configuración iOS del proyecto.
- Configurar identificador de paquete y firma.
- Configurar credenciales y capacidades necesarias.
- Preparar Apple Developer / App Store Connect cuando corresponda.
- Compilar y probar en entorno Mac.
- Resolver cualquier requisito de publicación.

No afirmar que se puede generar el IPA final directamente desde Windows sin un entorno Mac.

### Fase 6 — Revisión final y publicación

- Revisar interfaz en tamaños de móvil.
- Probar con dos cuentas reales.
- Probar sincronización entre navegadores/dispositivos.
- Revisar políticas RLS y permisos.
- Revisar errores, estados de carga y mensajes al usuario.
- Preparar versión de producción y publicación.

---

## 7. Decisiones y restricciones que no deben olvidarse

- Supabase es la fuente de verdad para autenticación, perfiles, partidas y elecciones.
- El catálogo estático de nombres permanece local.
- Se requiere conexión a Internet para las operaciones que dependen de Supabase.
- Los datos de elecciones pertenecen a cada usuario, incluso cuando una partida se comparta.
- Las invitaciones y el acceso de miembros aún no están implementados.
- Apple Sign In se pospuso.
- No se dispone de Mac.
- No eliminar datos reales para facilitar pruebas.
- No incluir `.vscode/` en Git salvo que exista una razón concreta.
- No subir secretos ni claves al repositorio.

---


## 8. Punto exacto para retomar

**Proyecto:** Aplicación elección nombre.

**Rama de trabajo actual:** `tests-componentes`.

**Rama `local`:** debe permanecer intacta.

**Estado de la aplicación:** la versión funcional está protegida en la rama de trabajo y se están ampliando las pruebas automatizadas.

### Trabajo completado

- Migración de partidas y elecciones a Supabase.
- Arquitectura de dependencias preparada para inyectar los cinco repositorios.
- `InvitacionesRepository` incorporado a `AppDependencies`.
- Cinco fakes de repositorios implementados y probados.
- Pruebas de componentes de `AccesoScreen`, `PerfilScreen` e `InicioScreen`.
- Catálogo de componentes actualizado con 24 pruebas superadas.
- Última validación global confirmada: 66/66 tests y `flutter analyze` sin incidencias.

### Trabajo en curso

**Fase 4 — Revisión técnica de los 24 casos E2E.**

Antes de implementar E2E hay que:
1. Revisar individualmente los 24 casos del documento `plan_de_pruebas_e2e.md`.
2. Confirmar que cada escenario y resultado esperado corresponde al código actual.
3. Identificar qué casos pueden ejecutarse con repositorios fake.
4. Identificar cuáles requieren Supabase real.
5. Comprobar qué selectores y claves (`Key`) hacen falta.

### Decisión sobre Supabase

Actualmente solo existe el proyecto Supabase utilizado por la aplicación.

No se utilizará ese proyecto para pruebas automatizadas destructivas.

Se implementarán primero los E2E controlados, con dependencias inyectadas y repositorios fake.

Las pruebas que necesiten persistencia, RLS, RPC o Realtime quedarán pendientes hasta disponer de un segundo proyecto Supabase independiente para staging.

### Próximos pasos

1. Terminar la revisión técnica de los 24 casos E2E.
2. Actualizar `plan_de_pruebas_e2e.md` con la clasificación y los cambios aprobados.
3. Aprobar el plan definitivo.
4. Implementar los E2E controlados.
5. Preparar Supabase staging antes de implementar las pruebas contra backend real.
6. Diseñar la suite de regresión.
7. Configurar la integración continua sin alterar el workflow de despliegue existente.

No comenzar la implementación E2E hasta cerrar la revisión y aprobar la clasificación de los casos.

