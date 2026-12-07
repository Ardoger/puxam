import 'package:flutter_test/flutter_test.dart';
import 'package:puxam/models/conteo.dart';
import 'package:puxam/repositories/conteo_repository_sqlite.dart';
import 'package:puxam/services/base_datos.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late Database base;
  late ConteoRepositorySqlite repositorio;

  setUp(() async {
    base = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: BaseDatos.version,
        onCreate: BaseDatos.crearEsquema,
      ),
    );
    repositorio = ConteoRepositorySqlite(() async => base);
  });

  tearDown(() => base.close());

  Conteo conteo(DateTime fecha, {String nota = ''}) => Conteo(
        fecha: fecha,
        billetes: {100000: 1},
        monedas: {1000: 2},
        monedasPorDenominacion: true,
        totalManualCentavos: 102000,
        nota: nota,
      );

  test('guardar asigna id y obtener devuelve el mismo conteo', () async {
    final guardado = await repositorio.guardar(conteo(DateTime(2026, 12, 5)));

    expect(guardado.id, isNotNull);

    final leido = await repositorio.obtener(guardado.id!);
    expect(leido, isNotNull);
    expect(leido!.totalContado, 102000);
    expect(leido.billetes, {100000: 1});
    expect(leido.monedas, {1000: 2});
  });

  test('guardar con id existente actualiza sin crear otro registro', () async {
    final guardado = await repositorio.guardar(conteo(DateTime(2026, 12, 5)));
    await repositorio.guardar(guardado.copiarCon(nota: 'Editado'));

    final todos = await repositorio.listar();
    expect(todos, hasLength(1));
    expect(todos.single.nota, 'Editado');
  });

  test('listar ordena del mas reciente al mas antiguo', () async {
    await repositorio.guardar(conteo(DateTime(2026, 12, 1), nota: 'a'));
    await repositorio.guardar(conteo(DateTime(2026, 12, 5), nota: 'b'));
    await repositorio.guardar(conteo(DateTime(2026, 12, 3), nota: 'c'));

    final notas = (await repositorio.listar()).map((c) => c.nota).toList();
    expect(notas, ['b', 'c', 'a']);
  });

  test('eliminar quita el registro y obtener devuelve nulo', () async {
    final guardado = await repositorio.guardar(conteo(DateTime(2026, 12, 5)));

    await repositorio.eliminar(guardado.id!);

    expect(await repositorio.obtener(guardado.id!), isNull);
    expect(await repositorio.listar(), isEmpty);
  });

  test('conserva un total manual vacio', () async {
    final sinManual = Conteo(fecha: DateTime(2026, 12, 5));
    final guardado = await repositorio.guardar(sinManual);

    final leido = await repositorio.obtener(guardado.id!);
    expect(leido!.totalManualCentavos, isNull);
  });
}
