import 'package:flutter/services.dart';
import 'package:csv/csv.dart';

import '../models/nombre.dart';

class NombresService {
  static List<Nombre> _nombresMasculinos = [];
  static List<Nombre> _nombresFemeninos = [];

  static bool _cargados = false;

  static Future<void> cargarNombres() async {
    if (_cargados) return;

    final csvMasculinos = await rootBundle.loadString(
      'assets/data/eoda_nombres_m.csv',
    );

    final csvFemeninos = await rootBundle.loadString(
      'assets/data/eoda_nombres_f.csv',
    );

    _nombresMasculinos = _convertirCSV(csvMasculinos, 'Masculino');

    _nombresFemeninos = _convertirCSV(csvFemeninos, 'Femenino');

    _cargados = true;
  }

  static List<Nombre> _convertirCSV(String contenido, String genero) {
    contenido = contenido.replaceFirst('\uFEFF', '');

    final filas = Csv(
      fieldDelimiter: ';',
      dynamicTyping: false,
    ).decode(contenido);

    if (filas.isEmpty) return [];

    final cabeceras = filas.first
        .map((valor) => valor.toString().trim().toLowerCase())
        .toList();

    final indiceNombre = cabeceras.indexOf('nombre');
    final indiceReferencias = cabeceras.indexOf('referencia/s');
    final indiceSignificado = cabeceras.indexOf('significado');

    if (indiceNombre == -1 ||
        indiceReferencias == -1 ||
        indiceSignificado == -1) {
      throw FormatException(
        'No se han encontrado las columnas esperadas en el CSV.',
      );
    }

    final nombres = <Nombre>[];
    var indice = 0;

    for (final fila in filas.skip(1)) {
      final id = '${genero.toLowerCase()}_$indice';
      indice++;

      if (fila.length <= indiceNombre ||
          fila.length <= indiceReferencias ||
          fila.length <= indiceSignificado) {
        continue;
      }

      final nombre = fila[indiceNombre].toString().trim();
      if (nombre.isEmpty) continue;

      nombres.add(
        Nombre(
          id: id,
          nombre: nombre,
          genero: genero,
          referencias: fila[indiceReferencias].toString().trim(),
          significado: fila[indiceSignificado].toString().trim(),
        ),
      );
    }

    return nombres;
  }

  static List<Nombre> obtenerMasculinos() {
    return List.unmodifiable(_nombresMasculinos);
  }

  static List<Nombre> obtenerFemeninos() {
    return List.unmodifiable(_nombresFemeninos);
  }

  static final List<Nombre> _nombresUnisex = [];

  static List<Nombre> obtenerUnisex() {
    return List.unmodifiable(_nombresUnisex);
  }

  static bool get estanCargados => _cargados;
}
