import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:puxam/services/base_datos.dart';
import 'package:puxam/state/conteo_estado.dart';
import 'package:puxam/theme/puxam_tema.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Widget appConScroll(Widget hijo) => MaterialApp(
      theme: PuxamTema.claro,
      home: Scaffold(body: SingleChildScrollView(child: hijo)),
    );

ConteoEstado estadoDe(WidgetTester tester) =>
    Provider.of<ConteoEstado>(tester.element(find.byType(Scaffold)),
        listen: false);

Future<void> teclear(WidgetTester tester, String teclas) async {
  for (final t in teclas.split('')) {
    final clave = t == '.' ? 'tecla-punto' : 'tecla-$t';
    await tester.tap(find.byKey(Key(clave)));
    await tester.pump();
  }
}

Future<void> tocarCampo(WidgetTester tester, String etiqueta) async {
  final campo = find.bySemanticsLabel(etiqueta);
  await tester.ensureVisible(campo);
  await tester.tap(campo);
  await tester.pump();
}

Future<void> tocarTexto(WidgetTester tester, String texto,
    {bool primero = false}) async {
  var boton = find.text(texto);
  if (primero) boton = boton.first;
  await tester.ensureVisible(boton);
  await tester.tap(boton);
  await tester.pump();
}

Future<Database> abrirActual(String ruta) {
  sqfliteFfiInit();
  return databaseFactoryFfi.openDatabase(
    ruta,
    options: OpenDatabaseOptions(
      version: BaseDatos.version,
      onCreate: BaseDatos.crearEsquema,
      onUpgrade: BaseDatos.actualizarEsquema,
    ),
  );
}

Future<Database> abrirBaseEnMemoria() => abrirActual(inMemoryDatabasePath);

void configurarVista(WidgetTester tester, Size tamano) {
  tester.view.physicalSize = tamano;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> desplazarHasta(WidgetTester tester, Finder objetivo) async {
  final lista = find.byType(Scrollable).first;
  tester.state<ScrollableState>(lista).position.jumpTo(0);
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(objetivo, 100, scrollable: lista);
  await tester.pumpAndSettle();
}

Future<void> enfocarConScroll(WidgetTester tester, String etiqueta) async {
  final campo = find.bySemanticsLabel(etiqueta);
  await desplazarHasta(tester, campo);
  await tester.tap(campo);
  await tester.pumpAndSettle();
}
