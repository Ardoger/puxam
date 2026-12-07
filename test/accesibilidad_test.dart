import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puxam/models/conteo.dart';
import 'package:puxam/screens/pantalla_conteo.dart';
import 'package:puxam/theme/medidas.dart';
import 'package:puxam/theme/puxam_tema.dart';

import 'ayudas_pantalla.dart';
import 'repositorio_falso.dart';

const _tamanos = <String, Size>{
  '320x568': Size(320, 568),
  '360x640': Size(360, 640),
};

Future<void> _montar(
  WidgetTester tester,
  Size tamano, {
  double escala = 1,
  ThemeData? tema,
}) async {
  tester.view.physicalSize = tamano;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repositorio = RepositorioFalso();
  repositorio.guardados.add(Conteo(
    id: 1,
    fecha: DateTime(2026, 12, 5, 14, 30),
    billetes: {50000: 5, 20000: 5, 100: 3},
    monedasTotalCentavos: 8300,
    totalManualCentavos: 358300,
    nota: 'Cierre de hoy, Caja 39, turno noche',
  ));
  await tester.pumpWidget(MaterialApp(
    theme: tema ?? PuxamTema.claro,
    builder: (contexto, hijo) => MediaQuery(
      data: MediaQuery.of(contexto).copyWith(
        textScaler: TextScaler.linear(escala),
      ),
      child: hijo!,
    ),
    home: PantallaConteo(repositorio: repositorio),
  ));
  await tester.pumpAndSettle();
}

Future<void> _mostrar(WidgetTester tester, Finder objetivo) async {
  final lista = find.byType(Scrollable).first;
  tester.state<ScrollableState>(lista).position.jumpTo(0);
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(objetivo, 100, scrollable: lista);
  await tester.pumpAndSettle();
}

Future<void> _enfocarCampo(WidgetTester tester, String etiqueta) async {
  await _mostrar(tester, find.bySemanticsLabel(etiqueta));
  await tester.tap(find.bySemanticsLabel(etiqueta));
  await tester.pumpAndSettle();
}

void _exigirToque(WidgetTester tester, Finder objetivo, String nombre) {
  expect(objetivo, findsOneWidget, reason: nombre);
  final rect = tester.getRect(objetivo);
  expect(rect.width, greaterThanOrEqualTo(Toques.minimo - 0.01),
      reason: '$nombre ancho ${rect.width}');
  expect(rect.height, greaterThanOrEqualTo(Toques.minimo - 0.01),
      reason: '$nombre alto ${rect.height}');
}

void main() {
  for (final entrada in _tamanos.entries) {
    final tamano = entrada.value;
    group(entrada.key, () {
      testWidgets('sin overflow con texto al 200 por ciento', (tester) async {
        await _montar(tester, tamano, escala: 2);
        expect(tester.takeException(), isNull);

        await _mostrar(tester, find.text('Guardar conteo'));
        expect(tester.takeException(), isNull);

        await _mostrar(tester, find.text('Cargar de nuevo'));
        expect(tester.takeException(), isNull);
        await _mostrar(tester, find.text('Eliminar'));
        expect(tester.takeException(), isNull);

        await _enfocarCampo(tester, 'Cantidad de billetes de 500 pesos');
        expect(tester.takeException(), isNull);
        expect(find.byKey(const Key('teclado-listo')), findsOneWidget);

        await _enfocarCampo(tester, 'Total manual en pesos');
        expect(tester.takeException(), isNull);
      });

      testWidgets('sin overflow con texto al 200 por ciento en tema oscuro',
          (tester) async {
        await _montar(tester, tamano, escala: 2, tema: PuxamTema.oscuro);
        await _mostrar(tester, find.text('Eliminar'));
        await _enfocarCampo(tester, 'Importe total de monedas en pesos');
        expect(tester.takeException(), isNull);
      });

      testWidgets('los controles tienen toque minimo de 48 dp',
          (tester) async {
        await _montar(tester, tamano);
        await _mostrar(tester, find.bySemanticsLabel('Quitar un billete de 500'));
        _exigirToque(tester, find.bySemanticsLabel('Quitar un billete de 500'),
            'menos');
        _exigirToque(tester, find.bySemanticsLabel('Agregar un billete de 500'),
            'mas');

        await _mostrar(tester, find.bySemanticsLabel('Limpiar todo'));
        _exigirToque(
            tester, find.bySemanticsLabel('Limpiar todo'), 'Limpiar todo');
        _exigirToque(
            tester, find.bySemanticsLabel('Guardar conteo'), 'Guardar conteo');
      });
    });
  }

  testWidgets('teclas y Listo tienen toque minimo de 48 dp', (tester) async {
    await _montar(tester, const Size(360, 740));
    for (final campo in [
      'Cantidad de billetes de 500 pesos',
      'Total manual en pesos',
    ]) {
      await _enfocarCampo(tester, campo);
      _exigirToque(tester, find.byKey(const Key('teclado-listo')), 'Listo');
      for (final clave in [
        for (var d = 0; d <= 9; d++) 'tecla-$d',
        'tecla-borrar',
        'tecla-punto',
        'tecla-limpiar',
        'teclado-borrar-todo',
      ]) {
        final tecla = find.byKey(Key(clave));
        if (tecla.evaluate().isEmpty) continue;
        _exigirToque(tester, tecla, clave);
      }
    }
  });

  testWidgets('etiquetas semanticas de la web presentes', (tester) async {
    await _montar(tester, const Size(360, 640));
    final etiquetas = [
      'Totales',
      'Total manual en pesos',
      'Diferencia',
      'Conteo por denominación',
      'Cantidad de billetes de 500 pesos',
      'Agregar un billete de 500',
      'Quitar un billete de 500',
      'Importe total de monedas en pesos',
      'Historial de conteos',
      'Eliminar conteo del 05/12/2026',
    ];
    for (final etiqueta in etiquetas) {
      await _mostrar(tester, find.bySemanticsLabel(etiqueta));
      expect(find.bySemanticsLabel(etiqueta), findsWidgets, reason: etiqueta);
    }
    await _enfocarCampo(tester, 'Cantidad de billetes de 500 pesos');
    expect(find.bySemanticsLabel('Tecla 5'), findsWidgets);
    expect(find.bySemanticsLabel('Borrar dígito'), findsWidgets);
  });
}
