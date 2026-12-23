# Aplicación Nombres — Estrategia de pruebas y criterios de calidad

**Última actualización:** 21 de diciembre de 2026  
**Proyecto:** Aplicación elección nombre  
**Repositorio:** [https://github.com/gorka-es/nombres](https://github.com/gorka-es/nombres)

Este documento define la estrategia común de calidad y pruebas del proyecto. Complementa, pero no sustituye, a:

- `estado_proyecto_nombres_y_hoja_de_ruta.md`: contexto técnico, decisiones y hoja de ruta general.
    
- `plan_de_pruebas_e2e.md`: especificación detallada de los 24 casos E2E.
    

Debe actualizarse cuando cambien las decisiones de pruebas, la arquitectura que las soporta o los criterios de aceptación.

---

## 1. Objetivo

Construir una estrategia de pruebas que permita detectar defectos pronto, comprobar los flujos reales de usuario y evitar que los errores corregidos reaparezcan.

La estrategia debe ser:

- **Fiable:** cada prueba debe comprobar un comportamiento concreto y no limitarse a verificar que no se produce una excepción.
    
- **Determinista:** los tests de componentes no deben depender de Internet, OAuth real, Supabase de producción ni datos externos.
    
- **Mantenible:** reutilizar fakes y utilidades comunes sin crear abstracciones innecesarias.
    
- **Proporcionada:** priorizar los riesgos funcionales y de datos; evitar pruebas visuales costosas que aporten poco.
    
- **Automatizable:** poder ejecutar las suites localmente y en integración continua.
    
- **Segura:** no utilizar ni borrar datos reales para probar.
    

## 2. Suites de pruebas

El proyecto tendrá cuatro suites funcionales diferenciadas:

1. Pruebas de componentes.
2. Pruebas de integración Supabase.
3. Pruebas E2E (End-to-End).
4. Pruebas de regresión.

Los tests unitarios técnicos de lógica pueden servir de apoyo a estas suites, sin constituir una suite funcional independiente.

### 2.1. Pruebas de componentes

**Propósito:** comprobar de forma aislada que una pantalla, widget o componente responde correctamente a sus estados, entradas, acciones y dependencias.

Tecnología prevista: `flutter_test`, con repositorios falsos (_fakes_) inyectados.

Características:

- No deben realizar llamadas de red.
    
- No deben necesitar una instancia real de Supabase.
    
- No deben abrir OAuth ni depender del portapapeles real, salvo que se controle explícitamente la dependencia.
    
- Deben verificar tanto lo que ve el usuario como las llamadas y cambios de estado que produce cada acción.
    
- Deben cubrir estados normales, vacíos, de carga, error y casos límite relevantes.
    

Áreas previstas:

- Acceso y perfil.
    
- Inicio y creación de partidas.
    
- Selección de nombres y gestos de tarjetas.
    
- Nombres guardados y comparación de coincidencias.
    
- Diálogos de invitación y de unión a partida.
    
- Widgets de tarjetas.
    
- `MiAplicacion` y ciclo de vida de sesión, una vez que todas las dependencias necesarias se puedan inyectar.
    

La estructura inicial propuesta es:

```
test/
├── components/
│   ├── auth/
│   ├── inicio/
│   ├── seleccion/
│   ├── guardados/
│   ├── invitaciones/
│   ├── widgets/
│   └── app/
├── unit/
│   ├── repositories/
│   └── services/
└── support/
    ├── fakes/
    ├── builders/
    └── test_helpers.dart
```

La estructura es orientativa. Solo se crearán directorios y archivos cuando haya pruebas reales que ubicar en ellos.

### 2.2. Pruebas de integración Supabase

**Propósito:** comprobar que los repositorios y adaptadores reales de la aplicación se comunican correctamente con Supabase, reciben y transforman los datos esperados y ejecutan las operaciones de backend conforme a las reglas definidas.

Estas pruebas se diferencian de las pruebas de componentes porque no utilizan fakes para sustituir el backend. Se utilizan las implementaciones reales de los repositorios y un proyecto Supabase independiente destinado a pruebas.

La ubicación y el mecanismo de ejecución se decidirán cuando se prepare el proyecto Supabase staging. No se debe asumir que estas pruebas utilizarán `integration_test`, ya que se ha decidido no utilizar esa tecnología para los flujos automatizados en Chrome.

Áreas de comprobación:

- Lectura de datos desde las tablas de Supabase.
- Transformación y clasificación de los datos recibidos.
- Inserción, actualización y eliminación de registros.
- Comportamiento de las políticas RLS según el usuario y sus permisos.
- Ejecución y resultados de las funciones RPC utilizadas por la aplicación.
- Persistencia de los cambios en el backend.
- Comportamiento ante errores de conexión, consulta o permisos.
- Suscripciones y eventos Realtime, cuando corresponda.

Criterios:

- Se utilizarán los repositorios Supabase reales, no sus fakes.
- Se ejecutarán contra un proyecto Supabase independiente de pruebas.
- Los datos de prueba deberán ser identificables y estar aislados.
- Cada prueba limpiará únicamente los datos que ella misma haya creado.
- No se utilizarán credenciales ni datos personales de producción.
- Una prueba con fake no se considerará evidencia de que la integración con Supabase funciona.

La implementación será progresiva, comenzando por `NombresSupabaseRepository` y ampliándose después a los demás repositorios.

Estado actual:

- La aplicación ya dispone de repositorios Supabase.
- No existe todavía una suite específica de integración Supabase.
- No existe todavía un proyecto Supabase independiente para pruebas.
- La implementación queda pendiente hasta preparar ese entorno.

### 2.3. Pruebas E2E (End-to-End)

**Propósito:** comprobar flujos completos desde la perspectiva del usuario, atravesando pantallas, navegación, repositorios y, cuando corresponda, persistencia.

Ubicación prevista: `integration_test/`.

La especificación funcional está en `plan_de_pruebas_e2e.md`, que contiene 24 casos distribuidos en cuatro bloques:

1. Acceso, perfil y ciclo de vida de sesión.
2. Gestión de partidas.
3. Selección de nombres, elecciones y nombres guardados.
4. Invitaciones, unión a partidas y sincronización.

Se distinguen dos niveles:

**E2E controlados**
- Ejecutan flujos completos de interfaz y navegación con repositorios fake o dependencias controladas.
- No necesitan conexión a Supabase ni credenciales reales.
- Permiten comprobar las interacciones entre pantallas y el comportamiento de la aplicación.
- No demuestran por sí solos que la persistencia, RLS, RPC o Realtime funcionen en el backend.

**E2E con backend real**
- Utilizan un proyecto Supabase independiente, destinado exclusivamente a pruebas (staging).
- Verifican persistencia, aislamiento de datos, RLS, RPC, invitaciones y Realtime.
- No se ejecutarán contra el proyecto Supabase utilizado por la aplicación en producción.

Estado actual:
- El plan contiene 24 casos E2E revisados funcional y técnicamente, y clasificados según sus dependencias.
- Los 24 casos están clasificados para una ejecución controlada mediante repositorios fake y dependencias inyectadas. E2E-10 permanece bloqueado hasta corregir el tratamiento de errores y el mecanismo de reintento de carga de partidas en InicioScreen.
- E2E-14, E2E-19 y E2E-21 a E2E-24 requieren validación complementaria con Supabase staging.
- E2E-14, E2E-19, E2E-23 y E2E-24 necesitan dos usuarios de prueba para validar los comportamientos reales correspondientes.
- Las dependencias RPC y Realtime están identificadas en el plan.
- Existen fakes reutilizables para los cinco repositorios principales.
- No existe una suite `integration_test` implementada. La dependencia permanece declarada en `dev_dependencies` de `pubspec.yaml`, pero no se utilizará para automatizar las pruebas en Chrome.

La clasificación detallada y los requisitos de cada caso se mantienen en `plan_de_pruebas_e2e.md`.

Por tanto:
- La revisión funcional y la clasificación técnica están completadas.
- Continuar implementando los flujos controlados mediante `flutter_test` y `testWidgets`.
- Revisar los fakes y la cobertura existente antes de añadir pruebas.
- Resolver el bloqueo de E2E-10.
- Preparar Supabase staging para las validaciones de backend real.
- Se implementarán primero los E2E controlados.
- Los casos que requieran backend real quedarán pendientes hasta disponer del entorno separado de Supabase staging.

Criterios generales:

- Los flujos OAuth externos deben controlarse o aislarse; no se debe dejar que una automatización dependa de una ventana de Google que requiera intervención manual.
- Preparar y limpiar únicamente datos creados por la propia prueba, con identificadores inequívocos.
- No asumir que una prueba ha validado RLS o persistencia real si se ha ejecutado con fakes.
- No ejecutar pruebas destructivas contra el proyecto Supabase actual.

    

### 2.4. Pruebas de regresión

**Propósito:** ejecutar un conjunto reducido y rápido de pruebas críticas para detectar que un defecto corregido o una funcionalidad esencial vuelve a fallar.

La regresión no será una copia completa de componentes ni de E2E. Será una **selección explícita** de pruebas existentes, complementada por un test específico cuando un defecto histórico no esté cubierto.

Criterios para incluir una prueba:

- Protege una regla de negocio importante.
    
- Cubre un defecto que ya ocurrió y podría reaparecer.
    
- Protege autenticación, aislamiento entre usuarios o integridad de datos.
    
- Cubre una interacción crítica o un punto de fallo con impacto alto.
    
- Tiene un resultado estable y tiempo de ejecución razonable.
    

La selección inicial deberá considerar, como mínimo:

- Acceso sin sesión y transición a sesión autenticada.
    
- Perfil obligatorio cuando el nombre está vacío.
    
- Invalidación de datos al cambiar de usuario o cerrar sesión.
    
- Creación y eliminación de partidas con confirmación.
    
- Separación de elecciones por usuario.
    
- Protección del estado `favorito` frente a una degradación accidental a `meGusta`.
    
- Umbral de gesto: un arrastre insuficiente no debe guardar una elección.
    
- Exclusión de nombres descartados y composición correcta de la segunda vuelta.
    
- Permisos distintos para propietario y miembro.
    
- Validación y aceptación de invitaciones.
    
- Actualización de coincidencias y sincronización Realtime.
    

La lista definitiva se establecerá cuando las pruebas nuevas estén implementadas y se conozca su estabilidad y cobertura efectiva.

## 3. Infraestructura compartida para pruebas de componentes

### 3.1. Fakes de repositorios

Se prevé disponer de fakes configurables para las interfaces:

- `FakeAuthRepository`
    
- `FakePartidasRepository`
    
- `FakeEleccionesRepository`
    
- `FakeNombresRepository`
    
- `FakeInvitacionesRepository`
    

Cada fake debe permitir, cuando corresponda:

- Definir el resultado de cada método.
    
- Provocar errores controlados.
    
- Registrar cuántas veces se invocó un método y con qué argumentos.
    
- Mantener estado mutable para comprobar cambios.
    
- Simular operaciones pendientes o latencia mediante `Completer`.
    
- Emitir cambios de autenticación o eventos cuando la interfaz lo permita.
    

No se añadirá Mockito o Mocktail de entrada. Los fakes manuales son la opción inicial; se reconsiderará una librería de mocks solo si los fakes se vuelven difíciles de mantener o no permiten expresar escenarios necesarios.


### 3.2. Inyección de dependencias

Los tests deben poder proporcionar todas las dependencias que utiliza la aplicación.

**Prerrequisito arquitectónico completado:** se ha incorporado `InvitacionesRepository` a `AppDependencies` y se pasa desde el punto de composición a `InicioScreen`.

`AppDependencies.supabase()` crea la implementación Supabase del repositorio de invitaciones. Los tests pueden proporcionar una implementación fake sin inicializar Supabase.

`MiAplicacion` recibe las dependencias mediante su constructor. Para las pruebas controladas se debe montar directamente con dependencias inyectadas, sin ejecutar `main()` ni inicializar el cliente real de Supabase.

Esta modificación está implementada en la rama `tests-componentes`.


### 3.3. Aislamiento

En pruebas de componentes:

- No inicializar Supabase si se han inyectado fakes.
    
- No usar credenciales reales.
    
- No depender de servicios externos.
    
- No compartir estado mutable entre tests.
    
- Restablecer controladores, suscripciones y recursos al finalizar cada prueba.
    
- Controlar explícitamente el reloj cuando una caducidad o fecha afecte al resultado.
    

## 4. Criterios de calidad para cada prueba

Una prueba solo se considerará válida si cumple estos criterios:

1. **Nombre preciso:** describe el comportamiento que se verifica.
    
2. **Escenario reproducible:** deja claras las condiciones iniciales.
    
3. **Acción real:** ejecuta la interacción o llamada que activa el comportamiento.
    
4. **Resultado observable:** comprueba el estado de interfaz, navegación o resultado funcional esperado.
    
5. **Efectos verificados:** comprueba las llamadas al repositorio y sus argumentos cuando sean relevantes.
    
6. **Ausencia de efectos indebidos:** verifica que no se ejecutan acciones que debían quedar bloqueadas, canceladas o invalidadas.
    
7. **Aislamiento:** no depende de red, orden de ejecución ni estado residual de otros tests.
    
8. **Asíncronía controlada:** espera el resultado real de las operaciones y no oculta carreras o errores.
    
9. **Valor diagnóstico:** si falla, debe ser razonablemente claro qué comportamiento dejó de cumplirse.
    

No es suficiente que un test pase porque no hubo excepción, porque se renderizó un widget genérico o porque un fake siempre devolvió un resultado correcto.

## 5. Estados y escenarios que deben considerarse

Según el componente, se evaluarán:

- Estado inicial y renderizado correcto.
    
- Estado de carga.
    
- Estado vacío o ausencia de resultados.
    
- Resultado correcto con datos.
    
- Error de repositorio y recuperación/reintento.
    
- Entrada vacía, espacios, formato inválido y normalización.
    
- Doble pulsación o acción repetida.
    
- Cancelación de diálogos y operaciones.
    
- Operación pendiente y finalización asíncrona.
    
- Cambio de usuario o pérdida de sesión.
    
- Permisos insuficientes.
    
- Límites de umbrales y casos frontera.
    
- Actualizaciones concurrentes o eventos externos.
    

No todos los escenarios son aplicables a todos los componentes. La selección debe responder al riesgo real del componente.

## 6. Reglas para animaciones, gestos y pruebas visuales

- Evitar `pumpAndSettle()` cuando haya animaciones continuas, controladores que no terminan o procesos que mantienen actividad.
    
- Para animaciones, avanzar el tiempo mediante `pump()` con duraciones controladas y comprobar estados intermedios y finales.
    
- En gestos, verificar desplazamiento, umbral, dirección, cancelación y número de callbacks.
    
- Un gesto cancelado o inferior al umbral no debe ejecutar la acción de negocio.
    
- No empezar con una colección masiva de golden tests.
    
- Añadir golden tests solo cuando una representación visual estable sea importante y el coste de mantenerlos esté justificado.
    
- Priorizar primero el comportamiento funcional y la compatibilidad entre Windows local y CI.
    

## 7. Calidad del código y puertas de aceptación

Después de cada grupo coherente de cambios, ejecutar en este orden:

```
dart format lib test
flutter analyze
flutter test
```

Los flujos controlados se ejecutarán mediante `flutter test`. No se utilizará `integration_test` para Chrome.

Las pruebas de integración contra Supabase staging tendrán su propio mecanismo de ejecución, que se decidirá cuando se prepare ese entorno.

Criterios de aceptación de un cambio:

- El formato no introduce diferencias pendientes.
    
- `flutter analyze` termina sin incidencias.
    
- Las pruebas pertinentes pasan.
    
- Las nuevas pruebas fallan si se introduce deliberadamente el defecto que pretenden detectar, cuando sea viable comprobarlo.
    
- No se han debilitado ni eliminado aserciones para conseguir un resultado verde.
    
- No se han añadido dependencias sin necesidad justificada.
    
- No se han incluido secretos ni datos reales.
    

Si una comprobación falla, detener el avance, identificar la causa y corregirla antes de continuar.

## 8. Estrategia de Supabase para pruebas de integración y E2E

Se distinguirán dos tipos de pruebas que utilizan el backend real:

- **Integración Supabase:** comprueba repositorios y adaptadores individualmente contra el backend.
- **E2E con backend real:** comprueba flujos completos de usuario que atraviesan la aplicación y el backend.

### Nivel controlado

La aplicación se ejecuta con dependencias o servicios controlados para comprobar la navegación y los flujos de interfaz de forma repetible.

Este nivel no demuestra por sí solo que las políticas RLS, las RPC, la persistencia o Realtime funcionen correctamente.

### Nivel backend de pruebas

La aplicación utiliza un proyecto Supabase de staging/pruebas para verificar:

- Autenticación y perfiles en el entorno controlado.
    
- Persistencia de partidas y elecciones.
    
- Separación de datos entre usuarios.
    
- Políticas RLS para propietarios y miembros.
    
- Invitaciones y aceptación.
    
- RPC de participantes y coincidencias.
    
- Eventos Realtime y concurrencia.
    

Reglas de seguridad:

- No ejecutar pruebas destructivas contra producción.
    
- No utilizar cuentas personales como fixtures automatizados.
    
- Crear datos de prueba identificables y aislados.
    
- Limpiar solo los datos que la propia suite haya creado.
    
- No incluir claves privadas, `service_role` ni secretos en el repositorio, logs o documentos.
    
- Usar secretos protegidos del entorno de CI cuando sean necesarios.
    
- Si no existe un entorno de staging seguro, no ejecutar automáticamente pruebas que creen, modifiquen o borren datos en el proyecto real.
    

## 9. Integración continua (CI)

La automatización se abordará después de disponer de suites fiables.

La CI debería separar, al menos, estos trabajos:

1. **Análisis estático:** `flutter analyze`.
2. **Componentes y unitarios:** `flutter test`.
3. **Integración Supabase:** pruebas contra el proyecto de staging, con secretos y condiciones de ejecución protegidos.
4. **E2E controlados:** solo cuando el runner y las dependencias estén configurados.
5. **E2E con Supabase staging:** trabajo separado, con secretos y condiciones de ejecución protegidos.
6. **Despliegue:** no debe confundirse con la validación de calidad.
    

El workflow actual de despliegue debe revisarse antes de integrar los nuevos trabajos. La rama y versión de Flutter configuradas en CI deben corresponderse con la estrategia de ramas y el SDK que se decida mantener. No modificar el despliegue como efecto colateral de añadir tests sin comprobar primero su funcionamiento.

El orden de estos trabajos en CI describe la organización de la validación automatizada, no el orden temporal de implementación de las suites.

El orden de desarrollo será el establecido en el apartado 10, comenzando por los E2E controlados y preparando posteriormente Supabase staging y las pruebas de integración con backend real.

## 10. Orden de implementación acordado

No abordar todas las suites simultáneamente. El orden es:

1. **Auditoría y preparación:** completada.
2. **Plan de componentes:** completado y aprobado.
3. **Implementación de componentes:** completada para los grupos documentados en `docs/catalogo_pruebas_componentes.md`.
4. **Revisión E2E:** completada. Los 24 escenarios están revisados funcional y técnicamente, y clasificados según sus dependencias en `docs/plan_de_pruebas_e2e.md`.
5. **Flujos controlados:** en curso. Se utilizan `flutter_test`, `testWidgets`, repositorios fake y dependencias inyectadas. Se han completado los grupos de componentes documentados y se han añadido pruebas para el modo lectura de tarjetas. Se continuará con los escenarios que aporten cobertura adicional sin duplicar pruebas existentes.
6. **Resolución de E2E-10:** corregir el tratamiento de errores y el mecanismo de reintento de carga de partidas en InicioScreen antes de considerar válido ese escenario.
7. **Preparación de Supabase staging:** crear un proyecto independiente antes de implementar o ejecutar pruebas que necesiten backend real.
8. **Integración Supabase:** comenzar por `NombresSupabaseRepository` y ampliar progresivamente las pruebas a los demás repositorios y operaciones de backend.
9. **E2E con backend real:** automatizar las comprobaciones de flujos completos, persistencia, RLS, RPC y Realtime contra staging.
10. **Regresión:** seleccionar pruebas críticas existentes y añadir casos para defectos históricos no cubiertos.
11. **CI:** configurar comandos y workflows, sin comprometer el despliegue existente.

El entorno automatizado actual se limita a Flutter Web y `flutter_test` en Windows. No se utilizará `integration_test` para Chrome.

No pasar a una fase posterior si la anterior tiene defectos bloqueantes o decisiones pendientes.

No se utilizará el proyecto Supabase actual para pruebas automatizadas destructivas.


## 11. Situación de partida, auditoría y estado actual

### 11.1. Auditoría inicial

La auditoría inicial se realizó sobre la rama `local`, en el commit:

`0873e2f27a5153b86c7afcf60a243e7755a4f9f7`

En aquel momento:
- Flutter 3.50.2 stable y Dart 3.14.2 en el entorno auditado.
- `flutter analyze`: sin incidencias.
- `flutter test --reporter expanded`: 10 tests en `test/suites/auth_y_ciclo_vida_test.dart`.
- No existía todavía `integration_test/`.
- No había workflow específico de CI para tests; existía un workflow de despliegue.
- `AppDependencies` no incluía `InvitacionesRepository`.

La auditoría detectó problemas de validez en la suite antigua:

- Un test llamado como si probara `MiAplicacion` montaba directamente `AccesoScreen`.
- Un test que pretendía cubrir errores de carga utilizaba fakes que no podían provocar esos errores.
- Tests etiquetados como contratos de `AuthSupabaseRepository` utilizaban un fake y no el adaptador Supabase real.
- Una prueba de Google OAuth verificaba un helper de limpieza de URL, no el inicio de sesión real.
- Supabase se inicializaba en tests que utilizaban fakes, introduciendo una dependencia innecesaria.

Decisión acordada: sustituir la suite antigua cuando las nuevas pruebas cubran de forma demostrable lo que realmente merezca conservarse. No borrar `test/suites/auth_y_ciclo_vida_test.dart` antes de implementar y verificar su cobertura sustitutiva.

### 11.2. Estado actual de la rama de pruebas

Rama de trabajo: `tests-componentes`.

La rama `local` se mantiene intacta.

**Arquitectura de dependencias**
- `AppDependencies` incluye `InvitacionesRepository`.
- `AppDependencies.supabase()` construye su implementación Supabase.
- `MiAplicacion` pasa el repositorio de invitaciones a `InicioScreen`.
- Las dependencias pueden inyectarse para probar la aplicación sin inicializar Supabase.

**Fakes de repositorios**
- `FakeAuthRepository`.
- `FakePartidasRepository`.
- `FakeEleccionesRepository`.
- `FakeNombresRepository`.
- `FakeInvitacionesRepository`.

Los fakes permiten configurar resultados y errores, registrar llamadas y argumentos, controlar operaciones asíncronas y mantener estado de prueba.


**Pruebas de componentes**

- AccesoScreen: 6 pruebas superadas.
- PerfilScreen: 6 pruebas superadas.
- InicioScreen: 20 pruebas superadas.
- InvitacionPartidaDialog: 8 pruebas superadas.
- UnirsePartidaDialog: 15 pruebas superadas.
- TarjetaNombre: 5 pruebas superadas.
- TarjetaDeslizable: 1 prueba superada.
- SeleccionNombresScreen: 1 prueba de integración controlada superada.

Total del catálogo: 62 pruebas de componentes superadas.

**Validación global más reciente**

El usuario ha confirmado:
- `flutter analyze`: sin errores ni avisos.
- `flutter test`: 105 tests superados.

El total de 105 incluye también pruebas técnicas y de repositorios fake. No debe confundirse con el inventario de 62 pruebas de componentes.

**Cobertura nueva: modo lectura**

Se han incorporado siete tests para comprobar:
- Apertura y cierre del modo lectura.
- Indicadores «Leer» y «Cerrar».
- Desplazamiento vertical de la descripción.
- Bloqueo de gestos de decisión mientras se lee.
- Recuperación de los gestos al cerrar el modo lectura.

La validación automatizada se ha realizado en Flutter Web. Queda pendiente la comprobación manual en dispositivos físicos Android e iOS.


**Entorno de pruebas**
- Sistema de trabajo: Windows.
- Entorno objetivo de la aplicación: Flutter Web en Chrome.
- Automatización: `flutter_test` y `testWidgets`.
- Ejecución: `flutter test`.
- No se utilizará `integration_test` para Chrome.
- La dependencia `integration_test` está declarada actualmente en `dev_dependencies` de `pubspec.yaml`, pero no se utilizará para la estrategia acordada.

### 11.3. Estado de las pruebas E2E

El plan contiene 24 escenarios distribuidos en cuatro bloques.

La revisión funcional y la clasificación técnica de los 24 escenarios están completadas.

**Cobertura relacionada ya implementada en pruebas de componentes:**
- INI-018 e INI-019 comprueban las dependencias necesarias para iniciar la unión a una partida desde InicioScreen.
- INI-020 comprueba la aceptación correcta de una invitación desde InicioScreen, la recarga de partidas y elecciones y la actualización de la lista.
- INV-001 a INV-008 cubren el diálogo de invitación.
- UNR-001 a UNR-015 cubren el diálogo de unión.
- El modo lectura de tarjetas está cubierto parcialmente mediante cinco pruebas de TarjetaNombre, una de TarjetaDeslizable y una de SeleccionNombresScreen.
- Estas pruebas comprueban que el texto puede leerse mediante desplazamiento vertical, que los gestos de decisión quedan bloqueados durante la lectura y que se recuperan al cerrar.
- Esta cobertura no significa que E2E-16 esté completamente implementado ni que se haya validado el comportamiento táctil en dispositivos físicos.

Estas pruebas no sustituyen a una validación de backend real ni significan que los 24 escenarios E2E estén implementados como flujos completos.

**Bloqueos y aspectos pendientes:**
- E2E-10 continúa bloqueado por la ausencia de tratamiento adecuado de errores y reintento en la carga de partidas de InicioScreen.
- Los comportamientos de RLS, RPC, persistencia y Realtime necesitan validación contra Supabase staging.
- No existe todavía un proyecto Supabase independiente para staging.
- No existe un workflow específico de CI para estas pruebas.

**Decisiones de ejecución:**
- Los flujos controlados se automatizarán con `flutter_test` y `testWidgets`.
- No se utilizará `integration_test` para Chrome.
- La dependencia `integration_test` permanece declarada en `pubspec.yaml`, pero no forma parte de la estrategia actual.
- Los flujos que necesiten backend real se validarán en un proyecto Supabase staging independiente.

Los fakes permiten comprobar los flujos de interfaz y navegación, pero no sustituyen las pruebas reales de persistencia, RLS, RPC ni Realtime.

### 11.4. Situación de la suite antigua

`test/suites/auth_y_ciclo_vida_test.dart` todavía no se ha eliminado ni sustituido.

Antes de retirarla se comparará su cobertura con las nuevas pruebas y se conservarán los comportamientos útiles que todavía no estén protegidos.

La eliminación solo se realizará cuando la sustitución esté demostrada mediante pruebas.


## 12. Cómo mantener este documento

Actualizarlo cuando:

- Se apruebe o cambie la estructura de suites.
    
- Se incorporen o retiren herramientas de mocking o integración.
    
- Cambien los criterios de aceptación.
    
- Se complete una fase de la estrategia.
    
- Se decida qué pruebas forman parte de regresión.
    
- Se configure o modifique la CI.
    
- Se detecte un defecto que requiera una nueva protección permanente.
    

Al actualizarlo:

- Mantener las decisiones históricas relevantes, señalando qué está vigente y qué ha cambiado.
    
- No marcar tareas como completadas sin evidencia de ejecución.
    
- No afirmar que una prueba valida backend real si se ejecutó con fakes.
    
- Mantener sincronizados los nombres y alcances con `plan_de_pruebas_e2e.md` y el documento de estado general.