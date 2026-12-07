import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puxam/main.dart';
import 'package:puxam/repositories/conteo_repository_sqlite.dart';
import 'package:puxam/services/base_datos.dart';
import 'package:puxam/state/conteo_estado.dart';
import 'package:puxam/widgets/tarjeta_historial.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'ayudas_pantalla.dart';

Future<void> _esperarBase(WidgetTester tester) async {
  await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)));
  await tester.pump();
}

Future<void> _eliminarPrimero(WidgetTester tester, String boton) async {
  await tocarTexto(tester, 'Eliminar', primero: true);
  expect(find.byType(AlertDialog), findsOneWidget);
  await tester.tap(find.descendant(
      of: find.byType(AlertDialog), matching: find.text(boton)));
  await tester.pump();
  await _esperarBase(tester);
  await tester.pumpAndSettle();
}

void main() {
  late Database base;

  setUp(() async {
    base = await abrirBaseEnMemoria();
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

    await tocarCampo(tester, 'Cantidad de billetes de 500 pesos');
    await teclear(tester, '2');
    await tocarCampo(tester, 'Cantidad de billetes de 20 pesos');
    await teclear(tester, '3');
    expect(estadoDe(tester).conteo.totalContado, 106000);

    await tocarTexto(tester, 'Monedas por denominación');
    expect(estadoDe(tester).monedasPorDenominacion, isTrue);
    await tocarCampo(tester, 'Cantidad de monedas de 10 pesos');
    await teclear(tester, '2');
    expect(estadoDe(tester).conteo.totalContado, 108000);

    await tocarCampo(tester, 'Total manual en pesos');
    await teclear(tester, '1100');
    expect(find.text('Faltante'), findsOneWidget);
    expect(estadoDe(tester).conteo.diferenciaCentavos, -2000);

    await tocarTexto(tester, 'Guardar conteo');
    await _esperarBase(tester);
    expect(find.text(ConteoEstado.mensajeGuardado), findsOneWidget);
    expect(find.byType(TarjetaHistorial), findsOneWidget);
    expect(find.textContaining('Faltante -'), findsOneWidget);
    expect(find.text('Todavía no guardas ningún conteo'), findsNothing);

    await tocarTexto(tester, 'Limpiar todo');
    expect(estadoDe(tester).conteo.totalContado, 0);
    expect(estadoDe(tester).textoManual, '');

    await tocarTexto(tester, 'Cargar de nuevo');
    final estado = estadoDe(tester);
    expect(estado.billetes, {50000: 2, 2000: 3});
    expect(estado.monedas, {1000: 2});
    expect(estado.monedasPorDenominacion, isTrue);
    expect(estado.conteo.totalContado, 108000);
    expect(estado.conteo.totalManualCentavos, 110000);
    expect(find.text(ConteoEstado.mensajeCargado), findsOneWidget);
    expect(find.text('Faltante'), findsOneWidget);

    await tocarTexto(tester, 'Guardar conteo');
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
