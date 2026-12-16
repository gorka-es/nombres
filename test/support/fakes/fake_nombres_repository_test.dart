import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'fake_nombres_repository.dart';

import 'package:nombres/models/nombre.dart';

void main() {
  group('FakeNombresRepository', () {
    test('inicialmente no considera cargados los nombres', () async {
      final repository = FakeNombresRepository();

      expect(await repository.estanCargados(), isFalse);
      expect(repository.llamadasEstanCargados, 1);
    });

    test('cargarNombres marca los nombres como cargados', () async {
      final repository = FakeNombresRepository();

      await repository.cargarNombres();

      expect(repository.llamadasCargarNombres, 1);
      expect(await repository.estanCargados(), isTrue);
    });

    test('devuelve los nombres de cada género', () async {
      final masculino = _crearNombre(
        id: '1',
        nombre: 'Aitor',
        genero: 'masculino',
      );
      final femenino = _crearNombre(id: '2', nombre: 'Ane', genero: 'femenino');
      final unisex = _crearNombre(id: '3', nombre: 'Alex', genero: 'unisex');

      final repository = FakeNombresRepository(
        masculinos: [masculino],
        femeninos: [femenino],
        unisex: [unisex],
      );

      expect(await repository.obtenerMasculinos(), [masculino]);
      expect(await repository.obtenerFemeninos(), [femenino]);
      expect(await repository.obtenerUnisex(), [unisex]);

      expect(repository.llamadasObtenerMasculinos, 1);
      expect(repository.llamadasObtenerFemeninos, 1);
      expect(repository.llamadasObtenerUnisex, 1);
    });

    test('establecerCargados permite cambiar el estado', () async {
      final repository = FakeNombresRepository();

      repository.establecerCargados(true);
      expect(await repository.estanCargados(), isTrue);

      repository.establecerCargados(false);
      expect(await repository.estanCargados(), isFalse);
    });

    test('si falla la carga, no marca los nombres como cargados', () async {
      final error = Exception('Error de carga');
      final repository = FakeNombresRepository()..errorCargarNombres = error;

      await expectLater(repository.cargarNombres(), throwsA(same(error)));

      expect(repository.llamadasCargarNombres, 1);
      expect(await repository.estanCargados(), isFalse);
    });

    test(
      'permite mantener una operación pendiente hasta completarla',
      () async {
        final completer = Completer<void>();
        final repository = FakeNombresRepository()
          ..cargarNombresPendiente = completer;

        final operacion = repository.cargarNombres();

        expect(repository.llamadasCargarNombres, 1);
        expect(await repository.estanCargados(), isFalse);

        completer.complete();
        await operacion;

        expect(await repository.estanCargados(), isTrue);
      },
    );

    test('las listas devueltas no se pueden modificar', () async {
      final nombre = _crearNombre(
        id: '1',
        nombre: 'Aitor',
        genero: 'masculino',
      );

      final repository = FakeNombresRepository(masculinos: [nombre]);

      final resultado = await repository.obtenerMasculinos();

      expect(
        () => resultado.add(
          _crearNombre(id: '2', nombre: 'Unai', genero: 'masculino'),
        ),
        throwsUnsupportedError,
      );
    });
  });
}

Nombre _crearNombre({
  required String id,
  required String nombre,
  required String genero,
}) {
  return Nombre(
    id: id,
    nombre: nombre,
    genero: genero,
    referencias: 'Referencia de prueba',
    significado: 'Significado de prueba',
  );
}
