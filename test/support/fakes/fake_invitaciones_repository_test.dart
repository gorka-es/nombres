import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nombres/models/invitacion_partida.dart';

import 'fake_invitaciones_repository.dart';

void main() {
  group('FakeInvitacionesRepository', () {
    const partidaUuid = 'partida-123';

    InvitacionPartida crearInvitacion({
      String codigo = 'ABCD1234',
      DateTime? caducidad,
      DateTime? revocacion,
    }) {
      return InvitacionPartida(
        codigo: codigo,
        fechaCaducidad:
            caducidad ?? DateTime.now().add(const Duration(days: 7)),
        fechaRevocacion: revocacion,
      );
    }

    test('obtiene una invitación existente', () async {
      final invitacion = crearInvitacion();

      final repository = FakeInvitacionesRepository(
        invitacionesIniciales: {partidaUuid: invitacion},
      );

      expect(await repository.obtenerInvitacion(partidaUuid), same(invitacion));
      expect(repository.llamadasObtenerInvitacion, 1);
      expect(repository.ultimoPartidaUuidObtener, partidaUuid);
    });

    test('devuelve null si la partida no tiene invitación', () async {
      final repository = FakeInvitacionesRepository();

      expect(await repository.obtenerInvitacion(partidaUuid), isNull);
    });

    test('regenera una invitación y la guarda', () async {
      final repository = FakeInvitacionesRepository();

      final invitacion = await repository.regenerarInvitacion(partidaUuid);

      expect(invitacion.codigo, 'INV-0001');
      expect(invitacion.estaActiva, isTrue);
      expect(repository.llamadasRegenerarInvitacion, 1);
      expect(repository.ultimoPartidaUuidRegenerar, partidaUuid);

      expect(await repository.obtenerInvitacion(partidaUuid), same(invitacion));
    });

    test('cada regeneración genera un código diferente', () async {
      final repository = FakeInvitacionesRepository();

      final primera = await repository.regenerarInvitacion(partidaUuid);
      final segunda = await repository.regenerarInvitacion(partidaUuid);

      expect(primera.codigo, 'INV-0001');
      expect(segunda.codigo, 'INV-0002');
      expect(segunda.codigo, isNot(primera.codigo));
    });

    test('revoca una invitación existente', () async {
      final invitacion = crearInvitacion();

      final repository = FakeInvitacionesRepository(
        invitacionesIniciales: {partidaUuid: invitacion},
      );

      await repository.revocarInvitacion(partidaUuid);

      final resultado = await repository.obtenerInvitacion(partidaUuid);

      expect(resultado, isNotNull);
      expect(resultado!.fechaRevocacion, isNotNull);
      expect(resultado.estaActiva, isFalse);
      expect(repository.llamadasRevocarInvitacion, 1);
      expect(repository.ultimoPartidaUuidRevocar, partidaUuid);
    });

    test('acepta una invitación activa y devuelve su partida', () async {
      final invitacion = crearInvitacion();

      final repository = FakeInvitacionesRepository(
        invitacionesIniciales: {partidaUuid: invitacion},
      );

      final resultado = await repository.aceptarInvitacion('abcd1234');

      expect(resultado, partidaUuid);
      expect(repository.llamadasAceptarInvitacion, 1);
      expect(repository.ultimoCodigoAceptado, 'abcd1234');
    });

    test('no acepta una invitación caducada', () async {
      final invitacion = crearInvitacion(
        caducidad: DateTime.now().subtract(const Duration(days: 1)),
      );

      final repository = FakeInvitacionesRepository(
        invitacionesIniciales: {partidaUuid: invitacion},
      );

      await expectLater(
        repository.aceptarInvitacion(invitacion.codigo),
        throwsA(isA<StateError>()),
      );
    });

    test('permite configurar un resultado al aceptar una invitación', () async {
      final repository = FakeInvitacionesRepository(
        resultadoAceptarInvitacion: 'partida-configurada',
      );

      final resultado = await repository.aceptarInvitacion('CODIGO');

      expect(resultado, 'partida-configurada');
    });

    test('permite configurar errores en las operaciones', () async {
      final repository = FakeInvitacionesRepository();
      final error = Exception('Error de prueba');

      repository.errorObtenerInvitacion = error;
      await expectLater(
        repository.obtenerInvitacion(partidaUuid),
        throwsA(same(error)),
      );

      repository.errorRegenerarInvitacion = error;
      await expectLater(
        repository.regenerarInvitacion(partidaUuid),
        throwsA(same(error)),
      );

      repository.errorRevocarInvitacion = error;
      await expectLater(
        repository.revocarInvitacion(partidaUuid),
        throwsA(same(error)),
      );

      repository.errorAceptarInvitacion = error;
      await expectLater(
        repository.aceptarInvitacion('CODIGO'),
        throwsA(same(error)),
      );
    });

    test(
      'permite mantener una operación pendiente hasta completarla',
      () async {
        final completer = Completer<void>();
        final repository = FakeInvitacionesRepository(
          invitacionesIniciales: {partidaUuid: crearInvitacion()},
        )..revocarInvitacionPendiente = completer;

        final operacion = repository.revocarInvitacion(partidaUuid);

        expect(repository.llamadasRevocarInvitacion, 1);

        completer.complete();
        await operacion;

        final resultado = await repository.obtenerInvitacion(partidaUuid);

        expect(resultado!.estaActiva, isFalse);
      },
    );

    test('permite sustituir una invitación mediante su helper', () async {
      final repository = FakeInvitacionesRepository();
      final invitacion = crearInvitacion(codigo: 'NUEVO123');

      repository.establecerInvitacion(partidaUuid, invitacion);

      expect(await repository.obtenerInvitacion(partidaUuid), same(invitacion));
    });

    test('no permite modificar el mapa devuelto', () {
      final repository = FakeInvitacionesRepository();

      expect(
        () => repository.invitacionesActuales[partidaUuid] = crearInvitacion(),
        throwsUnsupportedError,
      );
    });
  });
}
