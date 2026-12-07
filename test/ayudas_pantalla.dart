import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:puxam/services/base_datos.dart';
import 'package:puxam/state/conteo_estado.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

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

Future<Database> abrirBaseEnMemoria() {
  sqfliteFfiInit();
  return databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(
      version: BaseDatos.version,
      onCreate: BaseDatos.crearEsquema,
    ),
  );
}
