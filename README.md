# Nómbralo

**Aplicación para descubrir, organizar y elegir nombres.**

Nómbralo es una aplicación desarrollada con Flutter que permite crear partidas de elección de nombres, consultar un catálogo local y guardar las preferencias de cada usuario. La autenticación y la persistencia de perfiles, partidas y elecciones se gestionan mediante Supabase.

> **Estado del proyecto:** aplicación funcional en desarrollo. La autenticación con Google, los perfiles, la creación y gestión de partidas y el guardado de elecciones están implementados. La colaboración entre varias personas dentro de una misma partida está planificada, pero todavía no está disponible.

- **Aplicación web:** https://gorka-es.github.io/nombres/
- **Repositorio:** https://github.com/gorka-es/nombres
- **Rama de desarrollo documentada:** `arquitectura-supabase`
- **Licencia:** privada. Todos los derechos reservados, salvo autorización expresa del titular.

---

## Índice

- [1. Visión general](#1-visión-general)
- [2. Funcionalidades](#2-funcionalidades)
- [3. Estado del desarrollo](#3-estado-del-desarrollo)
- [4. Tecnologías](#4-tecnologías)
- [5. Arquitectura](#5-arquitectura)
- [6. Modelo de datos](#6-modelo-de-datos)
- [7. Autenticación y seguridad](#7-autenticación-y-seguridad)
- [8. Catálogo de nombres](#8-catálogo-de-nombres)
- [9. Requisitos de desarrollo](#9-requisitos-de-desarrollo)
- [10. Instalación y ejecución local](#10-instalación-y-ejecución-local)
- [11. Configuración de Supabase](#11-configuración-de-supabase)
- [12. Pruebas y calidad](#12-pruebas-y-calidad)
- [13. Despliegue web](#13-despliegue-web)
- [14. Desarrollo y publicación para iOS](#14-desarrollo-y-publicación-para-ios)
- [15. Flujo de trabajo con Git](#15-flujo-de-trabajo-con-git)
- [16. Decisiones técnicas y consideraciones](#16-decisiones-técnicas-y-consideraciones)
- [17. Hoja de ruta](#17-hoja-de-ruta)
- [18. Problemas conocidos y limitaciones](#18-problemas-conocidos-y-limitaciones)
- [19. Privacidad, licencia y contribuciones](#19-privacidad-licencia-y-contribuciones)

---

## 1. Visión general

Nómbralo está pensada para ayudar a organizar el proceso de elección de nombres. El usuario puede crear una partida, indicar el género de los nombres que quiere consultar y revisar el catálogo para guardar sus preferencias.

La aplicación separa dos tipos de información:

- **Datos de la aplicación que deben persistir y sincronizarse:** usuarios, perfiles, partidas y elecciones. Se almacenan en Supabase.
- **Catálogo estático de nombres:** se incluye en los recursos locales de la aplicación y se carga desde archivos CSV.

Esta separación permite que las partidas y las preferencias estén asociadas a la cuenta del usuario, mientras que el catálogo puede consultarse desde los recursos distribuidos con la aplicación.

### Objetivos del proyecto

- Ofrecer una experiencia sencilla para crear y gestionar listas de nombres.
- Permitir clasificar nombres según las preferencias personales.
- Conservar las elecciones al cerrar sesión o volver a abrir la aplicación.
- Asociar los datos a la cuenta autenticada.
- Preparar la arquitectura para que, en una fase posterior, varias personas puedan participar en una misma partida sin mezclar sus elecciones.

## 2. Funcionalidades

### 2.1. Funcionalidades implementadas

| Funcionalidad | Descripción | Estado |
|---|---|---|
| Inicio de sesión con Google | Autenticación mediante Supabase Auth | Implementada |
| Sesión de usuario | Supabase mantiene la sesión hasta cerrar sesión | Implementada |
| Perfil | Perfil asociado al identificador de Supabase | Implementado |
| Nombre visible | Si `display_name` está vacío o es nulo, se solicita al usuario | Implementado |
| Crear partidas | Creación de partidas con nombre y configuración | Implementada |
| Tipo de nombre | Selección de nombres masculinos o femeninos | Implementada |
| Incluir unisex | Opción para incluir nombres unisex | Implementada |
| Consultar nombres | Carga del catálogo local distribuido con la aplicación | Implementada |
| Marcar preferencias | Guardar «Me gusta», «Favorito» o «Descartado» | Implementada |
| Persistencia | Partidas y elecciones se guardan en Supabase | Implementada |
| Recuperación | Los datos se recuperan al volver a entrar | Probada |
| Eliminar partidas | Eliminación de partidas desde la aplicación | Probada |

### 2.2. Estados de elección

Cada elección se identifica por partida, usuario y nombre. Los estados contemplados son:

- `meGusta`: el nombre interesa al usuario.
- `favorito`: el usuario lo considera uno de sus favoritos.
- `descartado`: el usuario descarta el nombre.

La lógica probada contempla que una elección «Me gusta» no debe rebajar un nombre que ya está marcado como «Favorito». Las elecciones pueden modificarse o eliminarse.

### 2.3. Funcionalidades previstas

Las siguientes funcionalidades todavía no deben considerarse disponibles:

- Invitar a otras personas a una partida.
- Aceptar o rechazar invitaciones.
- Consultar partidas compartidas.
- Comparar las elecciones de distintos participantes.
- Mostrar coincidencias entre participantes.
- Inicio de sesión con Apple.
- Publicación de una versión iOS en App Store.

## 3. Estado del desarrollo

El proyecto ya ha superado la fase inicial y la migración de la persistencia de partidas y elecciones a Supabase.

### Hitos completados

- Proyecto Flutter creado y operativo.
- Repositorio GitHub y rama de trabajo configurados.
- Aplicación web desplegada en GitHub Pages.
- Supabase conectado.
- Autenticación con Google configurada.
- Perfiles guardados en Supabase.
- Catálogo local de nombres integrado.
- Partidas migradas a la tabla `games`.
- Membresía del creador registrada en `game_members`.
- Elecciones migradas a `name_choices`.
- Creación, consulta y eliminación de partidas probadas.
- Guardado, modificación y recuperación de elecciones probados.
- Limpieza del código antiguo de persistencia local revisada y comprobada según la hoja de ruta del proyecto.
- `flutter analyze` y `flutter test` superados en la fase de migración y en la limpieza documentada.

### Próximo objetivo funcional

La siguiente gran funcionalidad es permitir compartir partidas entre usuarios. La tabla `game_members` ya existe, pero el flujo de invitación, la autorización de miembros y la comparación de elecciones aún deben diseñarse e implementarse.

> La información de estado de este README refleja la documentación del proyecto actualizada el 13 de diciembre de 2026. Conviene actualizar esta sección cuando se complete cada fase.

## 4. Tecnologías

| Tecnología | Uso |
|---|---|
| Flutter | Framework de desarrollo multiplataforma |
| Dart | Lenguaje de programación |
| Supabase | Backend gestionado |
| Supabase Auth | Autenticación de usuarios |
| PostgreSQL | Base de datos relacional de Supabase |
| Row Level Security (RLS) | Control de acceso a los registros |
| Git | Control de versiones |
| GitHub | Repositorio y automatización |
| GitHub Pages | Publicación de la versión web |
| GitHub Actions | Automatización del despliegue web |

### Versiones del entorno documentadas

- Flutter: `3.47.7 stable`
- Dart: `3.13.5`
- Git: `2.52.0`
- Sistema de desarrollo documentado: Windows 10 Pro de 64 bits
- Editor: Visual Studio Code
- Android Studio instalado para herramientas y emuladores Android

Las versiones pueden cambiar con futuras actualizaciones. Si se modifica la versión de Flutter, es recomendable volver a ejecutar el análisis estático y los tests.

## 5. Arquitectura

La aplicación utiliza una arquitectura basada en separación de responsabilidades y repositorios.

A nivel conceptual, las responsabilidades se distribuyen así:

| Capa | Responsabilidad |
|---|---|
| Presentación | Pantallas, navegación, formularios y estados visuales |
| Modelos | Representación de partidas, nombres y elecciones |
| Repositorios | Contratos que definen las operaciones de datos |
| Datos locales | Lectura del catálogo estático de nombres |
| Datos remotos | Acceso a Supabase para perfiles, partidas y elecciones |
| Dependencias | Construcción y conexión de las implementaciones utilizadas por la aplicación |

### 5.1. Flujo general

```mermaid
flowchart TD
    A[Usuario] --> B[Interfaz Flutter]
    B --> C[Repositorios]
    C --> D[Supabase]
    C --> E[Repositorio local de nombres]
    D --> F[Supabase Auth]
    D --> G[(PostgreSQL)]
    E --> H[Archivos CSV incluidos]
```

### 5.2. Persistencia local y remota

Es importante mantener esta distinción:

- Supabase es la fuente de verdad para autenticación, perfiles, partidas y elecciones.
- El catálogo estático de nombres permanece en local y se carga desde los CSV incluidos en la aplicación.
- No se debe volver a introducir persistencia local de partidas o elecciones sin una decisión arquitectónica expresa.
- La existencia de una tabla `names` en Supabase no significa que la aplicación esté utilizando actualmente esa tabla como origen del catálogo.

### 5.3. Identificadores de partidas

La interfaz utiliza un identificador local numérico para gestionar las partidas en la UI, mientras que Supabase utiliza un UUID para las relaciones y la persistencia. Los repositorios deben mantener correctamente la correspondencia entre ambos identificadores.

### 5.4. Estructura del código

La organización funcional conocida incluye:

- `lib/main.dart`: punto de entrada de la aplicación.
- `lib/app_dependencies.dart`: configuración de dependencias de la aplicación.
- `lib/models/`: modelos de datos.
- `lib/repositories/`: contratos de repositorio.
- `lib/data/local/`: acceso a recursos locales.
- `lib/data/supabase/`: implementaciones conectadas a Supabase.
- `lib/screens/`: pantallas de la aplicación.
- `lib/theme/`: configuración visual y tema.

Este esquema describe las áreas identificadas durante el desarrollo; no pretende sustituir el árbol de directorios real del repositorio. Para cambios de código, debe comprobarse siempre la estructura vigente.

## 6. Modelo de datos

La base de datos de Supabase contiene las tablas principales siguientes.

### 6.1. `profiles`

Almacena la información de perfil asociada a una cuenta autenticada.

| Campo | Tipo / descripción |
|---|---|
| `id` | UUID, clave primaria y referencia a `auth.users(id)` con borrado en cascada |
| `display_name` | Texto nullable |
| `created_at` | Fecha de creación |
| `updated_at` | Fecha de actualización |

Si el nombre visible está vacío o es nulo, la aplicación debe solicitarlo al usuario.

### 6.2. `games`

Almacena las partidas creadas por los usuarios.

| Campo | Tipo / descripción |
|---|---|
| `id` | UUID, clave primaria |
| `name` | Nombre de la partida |
| `gender` | Texto: `Masculino` o `Femenino` |
| `created_by` | UUID del usuario creador, referencia a `auth.users(id)` |
| `created_at` | Fecha de creación |
| `updated_at` | Fecha de actualización |
| `include_unisex` | Booleano, por defecto `false` |

### 6.3. `game_members`

Registra qué usuarios pertenecen a cada partida.

| Campo | Tipo / descripción |
|---|---|
| `game_id` | UUID de la partida, referencia a `games(id)` con borrado en cascada |
| `user_id` | UUID del usuario, referencia a `auth.users(id)` con borrado en cascada |
| `role` | Texto: `owner` o `member` |
| `joined_at` | Fecha de incorporación |

La clave primaria es compuesta por (`game_id`, `user_id`).

Actualmente se registra la pertenencia del creador. La estructura permite preparar la participación de otros usuarios, pero el flujo de invitaciones y el acceso compartido todavía no están implementados.

### 6.4. `names`

Existe una tabla SQL de catálogo con los campos conocidos:

- `id`
- `name`
- `gender`
- `references_text`
- `meaning`

**Importante:** el catálogo utilizado actualmente por la aplicación sigue cargándose desde los archivos CSV locales. La existencia de esta tabla no cambia ese comportamiento.

### 6.5. `name_choices`

Almacena las elecciones de cada usuario para cada nombre de una partida.

| Campo | Tipo / descripción |
|---|---|
| `game_id` | UUID de la partida |
| `user_id` | UUID del usuario |
| `name_id` | Texto que identifica el nombre y referencia a `names(id)` en el esquema documentado |
| `state` | `meGusta`, `favorito` o `descartado` |
| `updated_at` | Fecha de actualización |

La clave primaria es compuesta por (`game_id`, `user_id`, `name_id`). La relación documentada con `game_members(game_id,user_id)` vincula las elecciones con la pertenencia del usuario a la partida.

### 6.6. Relaciones conceptuales

```mermaid
erDiagram
    AUTH_USERS ||--|| PROFILES : tiene
    AUTH_USERS ||--o{ GAMES : crea
    GAMES ||--o{ GAME_MEMBERS : contiene
    AUTH_USERS ||--o{ GAME_MEMBERS : participa
    GAME_MEMBERS ||--o{ NAME_CHOICES : realiza
    GAMES ||--o{ NAME_CHOICES : recibe
    NAMES ||--o{ NAME_CHOICES : identifica
```

El diagrama representa las relaciones conceptuales descritas en la documentación. Para conocer todas las restricciones, índices, valores por defecto y políticas reales hay que consultar el esquema SQL vigente en Supabase.

## 7. Autenticación y seguridad

### 7.1. Autenticación

- El inicio de sesión con Google está configurado mediante Supabase Auth.
- La sesión se mantiene hasta que el usuario cierra sesión.
- Al iniciar la aplicación, se comprueba si existe una sesión válida.
- Los perfiles se relacionan con el identificador UUID del usuario autenticado.
- Apple Sign In está aplazado para una fase posterior.

### 7.2. Row Level Security (RLS)

Las tablas con datos de usuarios deben protegerse mediante políticas RLS. Las políticas se ajustaron durante la migración para evitar recursión entre `games` y `game_members`.

La situación documentada para el acceso a partidas es:

- La consulta de partidas está restringida al creador (`games.created_by = auth.uid()`).
- La política de lectura de membresías permite al usuario ver su propia fila de `game_members`.
- La inserción de membresía permite al creador registrar su propia pertenencia.
- El acceso compartido de otros usuarios no está habilitado todavía.

Antes de implementar invitaciones será necesario revisar las políticas de todas las tablas afectadas. No basta con modificar la consulta de partidas: hay que garantizar que un miembro autorizado pueda acceder a la partida y a sus datos sin exponer información de otros usuarios ni reintroducir recursión en las políticas.

### 7.3. Gestión de credenciales

La URL de Supabase y la clave publicable se proporcionan a la aplicación mediante variables de compilación (`--dart-define`) durante el desarrollo y mediante GitHub Secrets en el despliegue.

No se deben guardar en el repositorio:

- Contraseñas.
- Claves privadas o `service_role` de Supabase.
- Tokens de acceso.
- Credenciales OAuth.
- Secretos de firma o publicación.

La clave publicable de cliente no sustituye a las políticas RLS: la seguridad de los datos debe estar garantizada por la configuración de permisos del backend.

## 8. Catálogo de nombres

El catálogo estático se distribuye con la aplicación mediante archivos CSV y se carga a través de los componentes locales de datos, identificados durante el desarrollo como `NombresLocalRepository` y `NombresService`.

La migración a Supabase afectó a las partidas y las elecciones, no al catálogo.

Por tanto:

- Los CSV forman parte de los recursos de la aplicación.
- El catálogo se consulta desde el almacenamiento local empaquetado.
- No debe eliminarse el repositorio local del catálogo como parte de una limpieza de persistencia.
- La tabla SQL `names` existe, pero no es el origen actualmente utilizado por la interfaz.

La documentación disponible no especifica aquí el origen editorial, la licencia ni el detalle completo de las columnas de cada CSV. Esos datos deben añadirse cuando se verifiquen los archivos y sus fuentes.

## 9. Requisitos de desarrollo

Para trabajar con el proyecto se necesita:

- Windows 10/11, macOS o Linux compatible con Flutter.
- Flutter SDK. La versión documentada del proyecto es `3.47.7 stable`.
- Dart SDK incluido con Flutter. La versión documentada es `3.13.5`.
- Git.
- Visual Studio Code o un IDE compatible.
- Android Studio si se van a utilizar emuladores o herramientas Android.
- Acceso al proyecto de Supabase y a su configuración.
- Navegador Chrome para ejecutar y probar la versión web.

Para compilar y firmar una aplicación iOS se necesita macOS con Xcode o un servicio de integración continua que proporcione un runner Mac.

## 10. Instalación y ejecución local

Los siguientes pasos describen una instalación de desarrollo en Windows usando PowerShell.

### 10.1. Clonar el repositorio

```powershell
git clone https://github.com/gorka-es/nombres.git
cd nombres
```

Si se va a trabajar en la rama documentada:

```powershell
git checkout arquitectura-supabase
```

### 10.2. Instalar dependencias

```powershell
flutter pub get
```

### 10.3. Configurar Supabase

Se necesitan dos valores de configuración:

- URL del proyecto Supabase.
- Clave publicable de Supabase.

Se pasan al ejecutar Flutter mediante `--dart-define`. No se deben escribir credenciales reales en este README ni en archivos versionados.

Ejemplo con valores de marcador de posición:

```powershell
flutter run -d chrome --web-port 5000 `
  --dart-define=SUPABASE_URL=https://TU-PROYECTO.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=TU_CLAVE_PUBLICABLE
```

Sustituye los marcadores por los valores correspondientes al proyecto. La URL del ejemplo no es una URL de configuración válida.

### 10.4. Ejecutar en otros dispositivos

Para consultar los dispositivos disponibles:

```powershell
flutter devices
```

Para ejecutar en un dispositivo o emulador Android:

```powershell
flutter run -d <ID_DEL_DISPOSITIVO> `
  --dart-define=SUPABASE_URL=https://TU-PROYECTO.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=TU_CLAVE_PUBLICABLE
```

El identificador debe sustituirse por uno de los que muestre `flutter devices`.

## 11. Configuración de Supabase

La aplicación depende de un proyecto Supabase configurado con:

- Supabase Auth y proveedor Google.
- Tabla `profiles`.
- Tabla `games`.
- Tabla `game_members`.
- Tabla `name_choices`.
- Esquema de catálogo `names`.
- Relaciones, restricciones y políticas RLS correspondientes.

### Configuración del proveedor Google

El proveedor Google debe estar habilitado y configurado en Supabase Auth y en el proyecto OAuth correspondiente. También deben estar correctamente configuradas las URL de redirección permitidas para los entornos utilizados (desarrollo y producción).

Los valores concretos de credenciales OAuth y las URL de callback deben consultarse en la configuración vigente de Supabase y del proveedor. No deben copiarse a documentación pública.

### Variables de configuración

| Variable | Uso |
|---|---|
| `SUPABASE_URL` | URL del proyecto Supabase |
| `SUPABASE_PUBLISHABLE_KEY` | Clave publicable utilizada por el cliente |

En local se pasan con `--dart-define`. En GitHub Actions se configuran como secretos del repositorio con esos nombres.

No utilizar una clave `service_role` en la aplicación Flutter: esa clave no debe distribuirse en clientes.

## 12. Pruebas y calidad

Antes de dar por terminado un cambio, ejecutar desde la raíz del proyecto:

```bash
dart format lib test
flutter analyze
flutter test
```

Orden recomendado:

1. Formatear el código.
2. Ejecutar el análisis estático.
3. Ejecutar los tests.
4. Si aparece un error, corregirlo antes de continuar.
5. Realizar las pruebas manuales relevantes en Chrome o en el dispositivo correspondiente.

### Pruebas funcionales principales

La comprobación manual de la funcionalidad existente debe cubrir:

1. Iniciar sesión con Google.
2. Verificar que se muestra o solicita el nombre de perfil cuando corresponda.
3. Crear una partida.
4. Comprobar que aparece en la lista.
5. Cerrar y volver a abrir la aplicación.
6. Comprobar que la partida sigue disponible.
7. Entrar en la partida y verificar que se carga el catálogo.
8. Marcar nombres como «Me gusta» y «Favorito».
9. Comprobar que un «Me gusta» no rebaja un favorito.
10. Salir y volver a entrar en la partida.
11. Verificar que las elecciones se conservan.
12. Eliminar una partida de prueba y comprobar que desaparece.

Las pruebas de colaboración entre usuarios deberán añadirse cuando se implemente el sistema de invitaciones y acceso compartido. Deben realizarse con, al menos, dos cuentas distintas.

## 13. Despliegue web

La aplicación web se publica mediante GitHub Pages.

- **URL publicada:** https://gorka-es.github.io/nombres/
- **Workflow:** `.github/workflows/deploy.yml`
- **Base href:** `/nombres/`
- **Secretos requeridos:** `SUPABASE_URL` y `SUPABASE_PUBLISHABLE_KEY`

El workflow existente está configurado para Flutter `3.47.7` y ya se ha probado.

### Comprobaciones de despliegue

- Los secretos están configurados en el repositorio.
- GitHub Pages está habilitado para el método de despliegue utilizado por el workflow.
- El `base href` corresponde al nombre del repositorio (`/nombres/`).
- La aplicación puede inicializar Supabase en producción.
- Las URL de redirección de Google OAuth incluyen el dominio de producción que corresponda.

No modificar el workflow ni el `base href` si no existe una necesidad concreta. Después de cambiar la configuración de autenticación o Supabase, comprobar también el inicio de sesión en la versión publicada.

## 14. Desarrollo y publicación para iOS

Flutter permite desarrollar buena parte de la aplicación desde Windows, pero la compilación y firma de una aplicación iOS requieren macOS y Xcode.

El entorno de desarrollo documentado es Windows y no se dispone de un Mac propio. Por ello, para generar y firmar la aplicación será necesario:

- Utilizar un Mac propio o prestado con una versión compatible de Xcode, o
- Utilizar un servicio de CI que proporcione un runner macOS.

Tareas pendientes para iOS:

1. Revisar la configuración iOS del proyecto Flutter.
2. Definir el identificador de paquete.
3. Configurar firma y capacidades necesarias.
4. Preparar las credenciales de Apple Developer.
5. Configurar App Store Connect.
6. Compilar desde macOS.
7. Probar en dispositivos iOS reales.
8. Revisar diseño, navegación y tamaños de pantalla.
9. Revisar autenticación, sincronización y permisos.
10. Preparar la publicación.

No es correcto asumir que se puede generar y firmar el IPA final directamente desde Windows sin un entorno Mac.

## 15. Flujo de trabajo con Git

La rama de trabajo documentada es:

```bash
arquitectura-supabase
```

Comandos habituales:

```bash
git status
git branch
git pull
git add .
git commit -m "Descripción del cambio"
git push origin arquitectura-supabase
```

Antes de confirmar cambios:

- Revisar `git status`.
- No añadir archivos temporales o configuración local innecesaria.
- No incluir `.vscode/` salvo que exista una razón concreta.
- No subir secretos ni credenciales.
- Ejecutar formato, análisis y tests.
- Probar manualmente los cambios relevantes.

No hacer commit ni push de cambios que todavía no se hayan probado. Evitar incluir modificaciones ajenas a la tarea.

## 16. Decisiones técnicas y consideraciones

Estas decisiones deben respetarse salvo que se acuerde explícitamente un cambio:

1. **Supabase es la fuente de verdad** para autenticación, perfiles, partidas y elecciones.
2. **El catálogo permanece local** y se carga desde los CSV incluidos.
3. Las elecciones pertenecen a cada usuario, incluso cuando una partida pueda compartirse en el futuro.
4. `game_members` constituye la base de la futura relación entre usuarios y partidas, pero no implica que compartir esté ya habilitado.
5. La seguridad debe resolverse mediante políticas RLS revisadas, no confiando únicamente en filtros de la interfaz.
6. No eliminar datos reales de Supabase para facilitar pruebas.
7. No borrar valores antiguos de almacenamiento local de forma indiscriminada.
8. No retirar los componentes locales del catálogo al limpiar código antiguo de persistencia.
9. No incluir secretos en el repositorio ni en documentación.
10. Evitar servicios de pago si existe una alternativa gratuita razonable.

## 17. Hoja de ruta

La hoja de ruta recoge las fases previstas. El orden puede ajustarse cuando se revise el estado real del repositorio.

### Fase 1. Limpieza y verificación de arquitectura

La hoja de ruta del proyecto marca como completadas la revisión y limpieza del código antiguo de persistencia local, así como las comprobaciones de formato, análisis, tests y pruebas manuales posteriores.

Debe mantenerse la separación entre la persistencia remota de partidas/elecciones y el catálogo local.

### Fase 2. Compartir partidas

- Diseñar el sistema de invitación mediante enlace o código.
- Definir cómo se identifica a la persona invitada.
- Implementar aceptación y rechazo.
- Registrar la pertenencia en `game_members`.
- Mostrar partidas propias y compartidas.
- Definir permisos de propietario y miembro.
- Revisar políticas RLS de forma coordinada.
- Mantener las elecciones separadas por usuario.
- Probar con dos cuentas reales.

### Fase 3. Comparación de elecciones

- Consultar las elecciones de los participantes autorizados.
- Identificar coincidencias.
- Diseñar cómo se presentan los resultados.
- Asegurar que cada usuario solo pueda acceder a los datos permitidos.
- Probar cambios y sincronización entre participantes.

### Fase 4. Mejoras de autenticación y experiencia

- Revisar errores y casos límite de inicio y cierre de sesión.
- Revisar el cambio entre cuentas.
- Valorar recuperación de acceso si procede.
- Valorar la incorporación de Apple Sign In.

### Fase 5. Preparación de iOS

- Configurar el proyecto en macOS/Xcode.
- Configurar identificador de paquete y firma.
- Preparar Apple Developer y App Store Connect.
- Compilar y probar la aplicación iOS.

### Fase 6. Revisión final y publicación

- Revisar la interfaz en distintos tamaños de móvil.
- Probar con varias cuentas.
- Probar sincronización entre dispositivos y navegadores.
- Auditar políticas RLS y permisos.
- Revisar errores, estados de carga y mensajes.
- Preparar la versión de producción y su publicación.

## 18. Problemas conocidos y limitaciones

### Compartir partidas aún no está implementado

Aunque existe `game_members`, el acceso compartido no está habilitado. Las consultas y políticas actuales se diseñaron para el propietario. No se debe presentar la aplicación como colaborativa hasta completar invitaciones, permisos y pruebas con varias cuentas.

### La tabla `names` no es el origen del catálogo en la aplicación

El catálogo activo se carga desde CSV locales. No debe asumirse que cualquier modificación de la tabla SQL `names` se reflejará en la aplicación.

### iOS requiere un entorno Mac

El desarrollo desde Windows no elimina el requisito de macOS/Xcode para compilar y firmar la aplicación iOS.

### Detalles que deben verificarse al actualizar este README

- Árbol exacto de carpetas del repositorio.
- Dependencias y versiones exactas de `pubspec.yaml`.
- Esquema SQL completo, índices, restricciones y políticas RLS vigentes.
- Procedencia y licencia de los datos del catálogo CSV.
- Capturas de pantalla actuales.
- Estado de publicación de cada versión y de cada plataforma.

## 19. Privacidad, licencia y contribuciones

### Privacidad

La aplicación gestiona cuentas y datos asociados a usuarios. La protección efectiva depende de la configuración de Supabase Auth, las políticas RLS y el tratamiento adecuado de las credenciales.

Este README no sustituye a una política de privacidad para usuarios finales. Antes de una publicación pública será necesario preparar y enlazar la documentación legal y de privacidad que corresponda.

### Licencia

**Nómbralo es un proyecto privado. Todos los derechos reservados.**

No se concede mediante este repositorio permiso general para copiar, modificar, redistribuir o explotar el código o sus recursos. La publicación del repositorio, incluso si fuera accesible, no debe interpretarse como una concesión de licencia de código abierto.

La procedencia y los derechos de uso del catálogo de nombres deben documentarse por separado cuando se verifiquen sus fuentes.

### Contribuciones

El proyecto no está abierto actualmente a contribuciones públicas. Cualquier colaboración, reutilización o distribución debe contar con autorización expresa del titular.

---

## Referencias del proyecto

- Repositorio: https://github.com/gorka-es/nombres
- Aplicación web: https://gorka-es.github.io/nombres/
- Backend: Supabase
- Rama de desarrollo documentada: `arquitectura-supabase`

**Última revisión documental:** 13 de diciembre de 2026.
