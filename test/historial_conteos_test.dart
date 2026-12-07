import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puxam/models/conteo.dart';
import 'package:puxam/screens/pantalla_conteo.dart';
import 'package:puxam/state/conteo_estado.dart';
import 'package:puxam/theme/puxam_tema.dart';
import 'package:puxam/widgets/historial_conteos.dart';
import 'package:puxam/widgets/tarjeta_historial.dart';
import 'package:provider/provider.dart';

import 'repositorio_falso.dart';

Conteo _conteo(int id, {int? manual, String nota = ''}) => Conteo(
      id: id,
      fecha: DateTime(2026, 12, 5, 2, 4),
      billetes: {50000: 5, 20000: 5},
      monedasTotalCentavos: 8300,
      totalManualCentavos: manual,
      nota: nota,
    );

Future<void> _montar(
  WidgetTester tester, {
  EstadoHistorial estado = EstadoHistorial.listo,
  List<Conteo> conteos = const [],
  ValueChanged<Conteo>? onCargar,
  ValueChanged<Conteo>? onEliminar,
}) async {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: PuxamTema.claro,
    home: Scaffold(
      body: SingleChildScrollView(
        child: HistorialConteos(
          estado: estado,
          conteos: conteos,
          onCargar: onCargar ?? (_) {},
          onEliminar: onEliminar ?? (_) {},
        ),
      ),
    ),
  ));
}

void main() {
  testWidgets('estado cargando', (tester) async {
    await _montar(tester, estado: EstadoHistorial.cargando);
    expect(find.text('Seguimiento — conteos guardados'), findsOneWidget);
    expect(find.text('Cargando historial...'), findsOneWidget);
  });

  testWidgets('estado error', (tester) async {
    await _montar(tester, estado: EstadoHistorial.error);
    expect(find.text('No se pudo cargar el historial.'), findsOneWidget);
  });

  testWidgets('estado vacio', (tester) async {
    await _montar(tester);
    expect(find.text('Todavía no guardas ningún conteo'), findsOneWidget);
    expect(find.textContaining('Guardar conteo'), findsOneWidget);
    expect(find.byType(TarjetaHistorial), findsNothing);
  });

  testWidgets('tarjeta con sobrante, nota, columnas y resumen',
      (tester) async {
    await _montar(
      tester,
      conteos: [_conteo(1, manual: 300000, nota: 'Caja 39')],
    );
    expect(find.text('sáb 5 de dic - 02:04 a.m.'), findsOneWidget);
    expect(find.text('Caja 39'), findsOneWidget);
    expect(find.text(r'Sobrante +$583.00'), findsOneWidget);
    expect(find.text(r'$3,583.00'), findsOneWidget);
    expect(find.text(r'$3,000.00'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);
    expect(find.text(r'5x500 - 5x200 - Monedas $83.00'), findsOneWidget);
  });

  testWidgets('etiquetas de diferencia', (tester) async {
    await _montar(tester, conteos: [
      _conteo(1, manual: 358300),
      _conteo(2, manual: 358000),
      _conteo(3, manual: 359000),
      _conteo(4),
    ]);
    expect(find.text('Cuadró'), findsOneWidget);
    expect(find.text(r'Sobrante +$3.00'), findsOneWidget);
    expect(find.text(r'Faltante -$7.00'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
  });

  testWidgets('cargar de nuevo llama al callback', (tester) async {
    final conteo = _conteo(7, manual: 358300);
    Conteo? recibido;
    await _montar(tester, conteos: [conteo], onCargar: (c) => recibido = c);
    await tester.tap(find.text('Cargar de nuevo'));
    expect(recibido, same(conteo));
  });

  testWidgets('eliminar pide confirmacion y cancelar no elimina',
      (tester) async {
    Conteo? eliminado;
    await _montar(tester,
        conteos: [_conteo(7, manual: 358300)], onEliminar: (c) => eliminado = c);
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(eliminado, isNull);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('eliminar confirmado llama al callback', (tester) async {
    final conteo = _conteo(7, manual: 358300);
    Conteo? eliminado;
    await _montar(tester, conteos: [conteo], onEliminar: (c) => eliminado = c);
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
        of: find.byType(AlertDialog), matching: find.text('Eliminar')));
    await tester.pumpAndSettle();
    expect(eliminado, same(conteo));
  });

  testWidgets('en la pantalla, cargar de nuevo llena el formulario y sube',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repositorio = RepositorioFalso();
    repositorio.guardados.add(_conteo(1, manual: 358300, nota: 'Cierre'));
    await tester.pumpWidget(MaterialApp(
      theme: PuxamTema.claro,
      home: PantallaConteo(repositorio: repositorio),
    ));
    await tester.pumpAndSettle();
    final lista = find.byType(Scrollable).first;
    await tester.drag(lista, const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(tester.state<ScrollableState>(lista).position.pixels, greaterThan(0));
    await tester.ensureVisible(find.text('Cargar de nuevo'));
    await tester.tap(find.text('Cargar de nuevo'));
    await tester.pumpAndSettle();
    expect(tester.state<ScrollableState>(lista).position.pixels, 0);
    final estado = Provider.of<ConteoEstado>(
        tester.element(find.byType(Scaffold)),
        listen: false);
    expect(estado.nota, 'Cierre');
    expect(estado.textoManual, '3583');
  });
}
