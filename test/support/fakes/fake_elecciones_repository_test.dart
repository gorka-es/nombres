import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nombres/models/eleccion_compartida.dart';
import 'package:nombres/models/eleccion_nombre.dart';

import 'fake_elecciones_repository.dart';

void main() {
  group('FakeEleccionesRepository', () {
    test('recupera los estados de elecciones iniciales', () async {
      final fake = FakeEleccionesRepository(
        eleccionesIniciales: const [
          EleccionNombre(
            partidaId: 1,
            nombreId: 'ana',
            estado: EstadoEleccion.favorito,
          ),
          EleccionNombre(
            partidaId: 1,
            nombreId: 'lucia',
            estado: EstadoEleccion.descartado,
          ),
        ],
      );
      addTearDown(fake.dispose);

      expect(await fake.obtenerEstado(1, 'ana'), EstadoEleccion.favorito);
      expect(await fake.obtenerEstado(1, 'lucia'), EstadoEleccion.descartado);
      expect(await fake.obtenerEstado(1, 'ines'), isNull);
      expect(fake.llamadasObtenerEstado, 3);
    });

    test('guarda, actualiza y elimina una elección', () async {
      final fake = FakeEleccionesRepository();
      addTearDown(fake.dispose);

      await fake.guardarEleccion(
        partidaId: 1,
        nombreId: 'ana',
        estado: EstadoEleccion.meGusta,
      );

      expect(await fake.obtenerEstado(1, 'ana'), EstadoEleccion.meGusta);

      await fake.actualizarEleccion(
        partidaId: 1,
        partidaUuid: 'uuid-1',
        nombreId: 'ana',
        estado: EstadoEleccion.favorito,
      );

      expect(await fake.obtenerEstado(1, 'ana'), EstadoEleccion.favorito);
      expect(fake.eleccionesActualizadas.single['partidaUuid'], 'uuid-1');

      await fake.eliminarEleccion(1, 'ana');

      expect(await fake.obtenerEstado(1, 'ana'), isNull);
      expect(fake.llamadasGuardarEleccion, 1);
      expect(fake.llamadasActualizarEleccion, 1);
      expect(fake.llamadasEliminarEleccion, 1);
    });

    test('permite preparar estados directamente', () async {
      final fake = FakeEleccionesRepository();
      addTearDown(fake.dispose);

      fake.establecerEleccion(
        partidaId: 3,
        nombreId: 'carmen',
        estado: EstadoEleccion.favorito,
      );

      expect(await fake.obtenerEstado(3, 'carmen'), EstadoEleccion.favorito);
    });

    test('filtra las coincidencias por los nombres solicitados', () async {
      final fake = FakeEleccionesRepository(
        eleccionesCompartidas: const [
          EleccionCompartida(
            nombreId: 'ana',
            participantes: [
              EleccionParticipante(
                usuarioId: 'usuario-1',
                nombreParticipante: 'Ana',
                estado: EstadoEleccion.favorito,
                esMia: true,
              ),
            ],
          ),
          EleccionCompartida(
            nombreId: 'lucia',
            participantes: [
              EleccionParticipante(
                usuarioId: 'usuario-2',
                nombreParticipante: 'Luis',
                estado: EstadoEleccion.meGusta,
                esMia: false,
              ),
            ],
          ),
        ],
      );
      addTearDown(fake.dispose);

      final resultado = await fake.obtenerEleccionesCompartidas(
        partidaId: 1,
        partidaUuid: 'uuid-1',
        nombresIds: ['ana'],
      );

      expect(resultado, hasLength(1));
      expect(resultado.single.nombreId, 'ana');
      expect(fake.llamadasObtenerEleccionesCompartidas, 1);
      expect(fake.consultasCompartidas.single['partidaUuid'], 'uuid-1');
    });

    test('emite avisos de cambios a los suscriptores', () async {
      final fake = FakeEleccionesRepository();
      addTearDown(fake.dispose);

      final cambios = <void>[];
      final subscription = fake
          .escucharCambiosElecciones(partidaUuid: 'uuid-1')
          .listen(cambios.add);

      fake.emitirCambioElecciones();

      expect(cambios, hasLength(1));
      expect(fake.llamadasEscucharCambios, 1);
      expect(fake.partidasEscuchadas, ['uuid-1']);

      await subscription.cancel();
    });

    test('un error al guardar no modifica el estado', () async {
      final fake = FakeEleccionesRepository();
      addTearDown(fake.dispose);

      final error = Exception('Error de prueba');
      fake.errorGuardarEleccion = error;

      await expectLater(
        fake.guardarEleccion(
          partidaId: 1,
          nombreId: 'ana',
          estado: EstadoEleccion.favorito,
        ),
        throwsA(same(error)),
      );

      expect(await fake.obtenerEstado(1, 'ana'), isNull);
      expect(fake.llamadasGuardarEleccion, 1);
    });

    test('espera a que termine una operación pendiente', () async {
      final fake = FakeEleccionesRepository();
      addTearDown(fake.dispose);

      final pendiente = Completer<void>();
      fake.guardarEleccionPendiente = pendiente;

      var completada = false;

      final operacion = fake
          .guardarEleccion(
            partidaId: 1,
            nombreId: 'ana',
            estado: EstadoEleccion.meGusta,
          )
          .then((_) {
            completada = true;
          });

      expect(completada, isFalse);
      expect(fake.llamadasGuardarEleccion, 1);

      pendiente.complete();
      await operacion;

      expect(completada, isTrue);
      expect(await fake.obtenerEstado(1, 'ana'), EstadoEleccion.meGusta);
    });
  });
}
