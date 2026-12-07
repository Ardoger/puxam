import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puxam/models/conteo.dart';
import 'package:puxam/models/estado_diferencia.dart';
import 'package:puxam/screens/pantalla_conteo.dart';
import 'package:puxam/state/conteo_estado.dart';
import 'package:puxam/theme/puxam_tema.dart';
import 'package:puxam/utils/reglas_conteo.dart';
import 'package:puxam/widgets/campo_nota.dart';
import 'package:puxam/widgets/tarjetas_totales.dart';
import 'package:puxam/widgets/teclado_numerico.dart';
import 'package:provider/provider.dart';

import 'repositorio_falso.dart';

Future<RepositorioFalso> _montar(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repositorio = RepositorioFalso();
  await tester.pumpWidget(MaterialApp(
    theme: PuxamTema.claro,
    home: PantallaConteo(repositorio: repositorio),
  ));
  await tester.pump();
  return repositorio;
}

ConteoEstado _estado(WidgetTester tester) =>
    Provider.of<ConteoEstado>(tester.element(find.byType(Scaffold)),
        listen: false);

Future<void> _tocarCampo(WidgetTester tester, String etiqueta) async {
  await tester.tap(find.bySemanticsLabel(etiqueta));
  await tester.pump();
}

Future<void> _teclear(WidgetTester tester, String teclas) async {
  for (final t in teclas.split('')) {
    final clave = t == '.' ? 'tecla-punto' : 'tecla-$t';
    await tester.tap(find.byKey(Key(clave)));
    await tester.pump();
  }
}

Future<void> _tocarTexto(WidgetTester tester, String texto) async {
  final boton = find.text(texto);
  await tester.ensureVisible(boton);
  await tester.tap(boton);
  await tester.pump();
}

void main() {
  testWidgets('muestra banner reservado, denominaciones y sin teclado',
      (tester) async {
    await _montar(tester);
    expect(find.byKey(const Key('espacio-banner')), findsOneWidget);
    expect(find.byType(TecladoNumerico), findsNothing);
    expect(find.text('Cantidad de billetes de 1000 pesos'), findsNothing);
    expect(find.bySemanticsLabel('Cantidad de billetes de 1000 pesos'),
        findsOneWidget);
    expect(find.bySemanticsLabel('Cantidad de billetes de 20 pesos'),
        findsOneWidget);
    expect(find.text(CampoNota.placeholder), findsOneWidget);
  });

  testWidgets('teclear una cantidad actualiza el total y muestra el teclado',
      (tester) async {
    await _montar(tester);
    await _tocarCampo(tester, 'Cantidad de billetes de 100 pesos');
    expect(find.byType(TecladoNumerico), findsOneWidget);
    await _teclear(tester, '12');
    expect(_estado(tester).cantidadBillete(10000), 12);
    expect(find.text('\$1,200.00'), findsWidgets);
    final banner = tester.getRect(find.byKey(const Key('espacio-banner')));
    final teclado = tester.getRect(find.byType(TecladoNumerico));
    expect(banner.bottom <= teclado.top, isTrue);
    await tester.tap(find.byKey(const Key('teclado-listo')));
    await tester.pump();
    expect(find.byType(TecladoNumerico), findsNothing);
  });

  testWidgets('tocar un campo de captura quita el foco de la nota',
      (tester) async {
    await _montar(tester);
    await tester.tap(find.byType(TextField));
    await tester.pump();
    final nota = tester.widget<TextField>(find.byType(TextField));
    expect(nota.focusNode!.hasFocus, isTrue);
    await _tocarCampo(tester, 'Cantidad de billetes de 100 pesos');
    expect(nota.focusNode!.hasFocus, isFalse);
    expect(find.byType(TecladoNumerico), findsOneWidget);
  });

  testWidgets('botones mas y menos cambian la cantidad', (tester) async {
    await _montar(tester);
    final mas = find.bySemanticsLabel('Agregar un billete de 500');
    await tester.tap(mas);
    await tester.pump();
    await tester.tap(mas);
    await tester.pump();
    expect(_estado(tester).cantidadBillete(50000), 2);
    await tester.tap(find.bySemanticsLabel('Quitar un billete de 500'));
    await tester.pump();
    expect(_estado(tester).cantidadBillete(50000), 1);
  });

  testWidgets('total manual y diferencia', (tester) async {
    await _montar(tester);
    await tester.tap(find.bySemanticsLabel('Agregar un billete de 1000'));
    await tester.pump();
    expect(find.text('Escribe el total manual para comparar'), findsOneWidget);
    await _tocarCampo(tester, 'Total manual en pesos');
    await _teclear(tester, '1200');
    expect(find.text('Faltante'), findsOneWidget);
    expect(find.text('-\$200.00'), findsOneWidget);
    await tester.tap(find.byKey(const Key('teclado-borrar-todo')));
    await tester.pump();
    await _teclear(tester, '800');
    expect(find.text('Sobrante'), findsOneWidget);
    expect(find.text('+\$200.00'), findsOneWidget);
    expect(_estado(tester).conteo.estado, EstadoDiferencia.sobrante);
    expect(find.byType(TarjetaTotalManual), findsOneWidget);
  });

  testWidgets('limpiar todo reinicia captura y nota', (tester) async {
    await _montar(tester);
    await tester.tap(find.bySemanticsLabel('Agregar un billete de 1000'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Caja 39');
    await tester.pump();
    expect(_estado(tester).nota, 'Caja 39');
    await _tocarTexto(tester, 'Limpiar todo');
    expect(_estado(tester).cantidadBillete(100000), 0);
    expect(_estado(tester).nota, '');
    expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text, '');
  });

  testWidgets('guardar vacio muestra la validacion', (tester) async {
    final repositorio = await _montar(tester);
    await _tocarTexto(tester, 'Guardar conteo');
    expect(find.text(ReglasConteo.mensajeGuardadoVacio), findsOneWidget);
    expect(repositorio.guardados, isEmpty);
  });

  testWidgets('guardar con datos muestra el exito', (tester) async {
    final repositorio = await _montar(tester);
    await tester.tap(find.bySemanticsLabel('Agregar un billete de 1000'));
    await tester.pump();
    await _tocarTexto(tester, 'Guardar conteo');
    await tester.pump();
    expect(find.text(ConteoEstado.mensajeGuardado), findsOneWidget);
    expect(repositorio.guardados, hasLength(1));
  });

  testWidgets('mientras guarda el boton dice Guardando...', (tester) async {
    final repositorio = await _montar(tester);
    repositorio.pausa = Completer<void>();
    await tester.tap(find.bySemanticsLabel('Agregar un billete de 1000'));
    await tester.pump();
    await _tocarTexto(tester, 'Guardar conteo');
    expect(find.text('Guardando...'), findsOneWidget);
    repositorio.pausa!.complete();
    await tester.pump();
    await tester.pump();
    expect(find.text('Guardar conteo'), findsOneWidget);
  });

  testWidgets('error al guardar muestra el mensaje', (tester) async {
    final repositorio = await _montar(tester);
    await tester.tap(find.bySemanticsLabel('Agregar un billete de 1000'));
    await tester.pump();
    repositorio.falla = true;
    await _tocarTexto(tester, 'Guardar conteo');
    await tester.pump();
    expect(find.text(ConteoEstado.mensajeErrorGuardar), findsOneWidget);
  });

  testWidgets('la ayuda se despliega con cuatro pasos', (tester) async {
    await _montar(tester);
    expect(find.textContaining('4. Guarda el conteo'), findsNothing);
    await _tocarTexto(tester, 'Mostrar ayuda');
    expect(find.textContaining('1. Toca una cantidad'), findsOneWidget);
    expect(find.textContaining('2. En Monedas'), findsOneWidget);
    expect(find.textContaining('3. Escribe el Total manual'), findsOneWidget);
    expect(find.textContaining('4. Guarda el conteo'), findsOneWidget);
    await _tocarTexto(tester, 'Ocultar ayuda');
    expect(find.textContaining('4. Guarda el conteo'), findsNothing);
  });

  testWidgets('la nota respeta el maximo de caracteres', (tester) async {
    await _montar(tester);
    await tester.enterText(find.byType(TextField), 'a' * 200);
    await tester.pump();
    expect(_estado(tester).nota.length, Conteo.maxNota);
  });
}
