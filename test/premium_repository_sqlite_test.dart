import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:puxam/repositories/conteo_repository_sqlite.dart';
import 'package:puxam/repositories/premium_repository_sqlite.dart';
import 'package:puxam/services/base_datos.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<Database> abrirV1(String ruta) {
  return databaseFactoryFfi.openDatabase(
    ruta,
    options: OpenDatabaseOptions(
      version: 1,
      onCreate: (base, _) => base.execute('''
CREATE TABLE conteos (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  fecha INTEGER NOT NULL,
  billetes TEXT NOT NULL,
  monedas TEXT NOT NULL,
  monedas_por_denominacion INTEGER NOT NULL,
  monedas_total INTEGER NOT NULL,
  total_manual INTEGER,
  nota TEXT NOT NULL
)
'''),
    ),
  );
}

Future<Database> abrirActual(String ruta) {
  return databaseFactoryFfi.openDatabase(
    ruta,
    options: OpenDatabaseOptions(
      version: BaseDatos.version,
      onCreate: BaseDatos.crearEsquema,
      onUpgrade: BaseDatos.actualizarEsquema,
    ),
  );
}

void main() {
  late Directory directorio;
  late String ruta;

  setUpAll(sqfliteFfiInit);

  setUp(() {
    directorio = Directory.systemTemp.createTempSync('puxam_premium_');
    ruta = '${directorio.path}/puxam.db';
  });

  tearDown(() {
    directorio.deleteSync(recursive: true);
  });

  test('la version de la base es 2', () {
    expect(BaseDatos.version, 2);
  });

  test('crear v2 limpia crea ambas tablas y premium es false', () async {
    final base = await abrirActual(ruta);
    final tablas = await base.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    );
    final nombres = tablas.map((f) => f['name']).toSet();
    expect(nombres, containsAll(['conteos', 'ajustes']));
    expect(await PremiumRepositorySqlite(() async => base).leer(), isFalse);
    await base.close();
  });

  test('migrar v1 a v2 conserva los conteos y deja premium en false',
      () async {
    final v1 = await abrirV1(ruta);
    for (var i = 1; i <= 3; i++) {
      await v1.insert('conteos', {
        'fecha': i * 1000,
        'billetes': '{"100":$i}',
        'monedas': '{}',
        'monedas_por_denominacion': 0,
        'monedas_total': 0,
        'total_manual': null,
        'nota': 'nota $i',
      });
    }
    await v1.close();

    final v2 = await abrirActual(ruta);
    expect(await v2.getVersion(), 2);
    final filas = await v2.query('conteos', orderBy: 'id');
    expect(filas.length, 3);
    expect(filas.map((f) => f['nota']), ['nota 1', 'nota 2', 'nota 3']);
    expect(filas.map((f) => f['fecha']), [1000, 2000, 3000]);
    expect(await PremiumRepositorySqlite(() async => v2).leer(), isFalse);
    expect(await ConteoRepositorySqlite(() async => v2).listar(), hasLength(3));
    await v2.close();
  });

  test('guardar premium true se relee con una conexion nueva', () async {
    final primera = await abrirActual(ruta);
    await PremiumRepositorySqlite(() async => primera).guardar(true);
    await primera.close();

    final segunda = await abrirActual(ruta);
    final repo = PremiumRepositorySqlite(() async => segunda);
    expect(await repo.leer(), isTrue);
    await repo.guardar(false);
    expect(await repo.leer(), isFalse);
    expect(await segunda.query('ajustes'), hasLength(1));
    await segunda.close();
  });
}
