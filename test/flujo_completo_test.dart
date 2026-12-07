import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:puxam/main.dart';
import 'package:puxam/repositories/conteo_repository_sqlite.dart';
import 'package:puxam/services/base_datos.dart';
import 'package:puxam/state/conteo_estado.dart';
import 'package:puxam/widgets/tarjeta_historial.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<void> _esperarBase(WidgetTester tester) async {
  await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)));
  await tester.pump();
}

Future<void> _tocarCampo(WidgetTester tester, String etiqueta) async {
  final campo = find.bySemanticsLabel(etiqueta);
  await tester.ensureVisible(campo);
  await tester.tap(campo);
  await tester.pump();
}

Future<void> _teclear(WidgetTester tester, String teclas) async {
  for (final t in teclas.split('')) {
    await tester.tap(find.byKey(Key(t == '.' ? 'tecla-punto' : 'tecla-$t')));
    await tester.pump();
  }
}

Future<void> _tocarTexto(WidgetTester tester, String texto,
    {bool primero = false}) async {
  var boton = find.text(texto);
  if (primero) boton = boton.first;
  await tester.ensureVisible(boton);
  await tester.tap(boton);
  await tester.pump();
}

Future<void> _eliminarPrimero(WidgetTester tester, String boton) async {
  await _tocarTexto(tester, 'Eliminar', primero: true);
  expect(find.byType(AlertDialog), findsOneWidget);
  await tester.tap(find.descendant(
      of: find.byType(AlertDialog), matching: find.text(boton)));
  await tester.pump();
  await _esperarBase(tester);
  await tester.pumpAndSettle();
}

ConteoEstado _estado(WidgetTester tester) =>
    Provider.of<ConteoEstado>(tester.element(find.byType(Scaffold)),
        listen: false);

void main() {
  sqfliteFfiInit();

  late Database base;

  setUp(() async {
    base = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: BaseDatos.version,
        onCreate: BaseDatos.crearEsquema,
      ),
    );
  });

  tearDown(() => base.close());

  testWidgets('flujo completo: contar, guardar, cargar de nuevo y eliminar',
      (tester) async {
    tester.view.physicalSize = const Size(800, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
        PuxamApp(repositorio: ConteoRepositorySqlite(() async => base)));
    await _esperarBase(tester);

    expect(find.text('Todavía no guardas ningún conteo'), findsOneWidget);

    await _tocarCampo(tester, 'Cantidad de billetes de 500 pesos');
    await _teclear(tester, '2');
    await _tocarCampo(tester, 'Cantidad de billetes de 20 pesos');
    await _teclear(tester, '3');
    expect(_estado(tester).conteo.totalContado, 106000);

    await _tocarTexto(tester, 'Monedas por denominación');
    expect(_estado(tester).monedasPorDenominacion, isTrue);
    await _tocarCampo(tester, 'Cantidad de monedas de 10 pesos');
    await _teclear(tester, '2');
    expect(_estado(tester).conteo.totalContado, 108000);

    await _tocarCampo(tester, 'Total manual en pesos');
    await _teclear(tester, '1100');
    expect(find.text('Faltante'), findsOneWidget);
    expect(_estado(tester).conteo.diferenciaCentavos, -2000);

    await _tocarTexto(tester, 'Guardar conteo');
    await _esperarBase(tester);
    expect(find.text(ConteoEstado.mensajeGuardado), findsOneWidget);
    expect(find.byType(TarjetaHistorial), findsOneWidget);
    expect(find.textContaining('Faltante -'), findsOneWidget);
    expect(find.text('Todavía no guardas ningún conteo'), findsNothing);

    await _tocarTexto(tester, 'Limpiar todo');
    expect(_estado(tester).conteo.totalContado, 0);
    expect(_estado(tester).textoManual, '');

    await _tocarTexto(tester, 'Cargar de nuevo');
    final estado = _estado(tester);
    expect(estado.billetes, {50000: 2, 2000: 3});
    expect(estado.monedas, {1000: 2});
    expect(estado.monedasPorDenominacion, isTrue);
    expect(estado.conteo.totalContado, 108000);
    expect(estado.conteo.totalManualCentavos, 110000);
    expect(find.text(ConteoEstado.mensajeCargado), findsOneWidget);
    expect(find.text('Faltante'), findsOneWidget);

    await _tocarTexto(tester, 'Guardar conteo');
    await _esperarBase(tester);
    expect(find.byType(TarjetaHistorial), findsNWidgets(2));
    expect(await tester.runAsync(() => base.query(TablaConteos.nombre)),
        hasLength(2));

    await _eliminarPrimero(tester, 'Cancelar');
    expect(find.byType(TarjetaHistorial), findsNWidgets(2));

    await _eliminarPrimero(tester, 'Eliminar');
    expect(find.byType(TarjetaHistorial), findsOneWidget);

    await _eliminarPrimero(tester, 'Eliminar');
    expect(find.byType(TarjetaHistorial), findsNothing);
    expect(find.text('Todavía no guardas ningún conteo'), findsOneWidget);
    expect(await tester.runAsync(() => base.query(TablaConteos.nombre)),
        isEmpty);
  });
}
