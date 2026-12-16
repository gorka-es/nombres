import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'fake_auth_repository.dart';
import 'fake_partidas_repository.dart';

void main() {
  group('FakeAuthRepository', () {
    test('actualiza la sesión y emite cambios de autenticación', () async {
      final fake = FakeAuthRepository();
      addTearDown(fake.dispose);

      final cambios = <void>[];
      final subscription = fake.cambiosAutenticacion.listen(cambios.add);

      fake.establecerSesion(usuarioId: 'usuario-1', nombrePerfil: 'Ana');

      expect(fake.estaAutenticado, isTrue);
      expect(fake.usuarioId, 'usuario-1');
      expect(cambios, hasLength(1));

      fake.limpiarSesion();

      expect(fake.estaAutenticado, isFalse);
      expect(fake.usuarioId, isNull);
      expect(cambios, hasLength(2));

      await subscription.cancel();
    });

    test('guarda y devuelve el nombre del perfil', () async {
      final fake = FakeAuthRepository();

      await fake.guardarNombrePerfil('Ana');

      expect(fake.nombrePerfil, 'Ana');
      expect(await fake.obtenerNombrePerfil(), 'Ana');
      expect(fake.llamadasGuardarNombrePerfil, 1);
      expect(fake.llamadasObtenerNombrePerfil, 1);
      expect(fake.nombresGuardados, ['Ana']);
    });

    test('permite simular un error al guardar el perfil', () async {
      final fake = FakeAuthRepository();
      final error = Exception('Error de prueba');

      fake.errorGuardarNombrePerfil = error;

      await expectLater(fake.guardarNombrePerfil('Ana'), throwsA(same(error)));

      expect(fake.llamadasGuardarNombrePerfil, 1);
      expect(fake.nombrePerfil, isNull);
    });
  });

  group('FakePartidasRepository', () {
    test('crea y elimina partidas conservando los argumentos', () async {
      final fake = FakePartidasRepository(creadorIdPorDefecto: 'usuario-1');

      final partida = await fake.crearPartida(
        'femenino',
        incluirUnisex: true,
        nombre: '  Mi partida  ',
      );

      expect(partida.nombre, 'Mi partida');
      expect(partida.genero, 'femenino');
      expect(partida.incluirUnisex, isTrue);
      expect(partida.creadorId, 'usuario-1');
      expect(fake.llamadasCrearPartida, 1);
      expect(fake.parametrosCreacion.single, {
        'genero': 'femenino',
        'incluirUnisex': true,
        'nombre': '  Mi partida  ',
      });
      expect(fake.partidasActuales, hasLength(1));

      await fake.eliminarPartida(partida);

      expect(fake.llamadasEliminarPartida, 1);
      expect(fake.partidasEliminadas.single, same(partida));
      expect(fake.partidasActuales, isEmpty);
    });

    test('espera a que termine una operación pendiente', () async {
      final fake = FakePartidasRepository();
      final pendiente = Completer<void>();

      fake.cargarPartidasPendiente = pendiente;

      var completada = false;
      final operacion = fake.cargarPartidas('usuario-1').then((_) {
        completada = true;
      });

      expect(fake.llamadasCargarPartidas, 1);
      expect(fake.usuariosCargados, ['usuario-1']);
      expect(completada, isFalse);

      pendiente.complete();
      await operacion;

      expect(completada, isTrue);
    });

    test('permite simular un error al cargar partidas', () async {
      final fake = FakePartidasRepository();
      final error = Exception('Error de prueba');

      fake.errorCargarPartidas = error;

      await expectLater(fake.cargarPartidas('usuario-1'), throwsA(same(error)));

      expect(fake.llamadasCargarPartidas, 1);
    });
  });
}
