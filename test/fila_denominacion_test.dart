import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puxam/models/denominacion.dart';
import 'package:puxam/theme/colores_fijos.dart';
import 'package:puxam/theme/puxam_tema.dart';
import 'package:puxam/utils/reglas_conteo.dart';
import 'package:puxam/widgets/fila_denominacion.dart';
import 'package:puxam/widgets/seccion_monedas.dart';

Widget _app(Widget hijo) => MaterialApp(
      theme: PuxamTema.claro,
      home: Scaffold(body: SingleChildScrollView(child: hijo)),
    );

Widget _fila(
  Denominacion denominacion,
  int cantidad,
  List<int> cambios, {
  VoidCallback? alTocar,
}) {
  return _app(
    FilaDenominacion(
      denominacion: denominacion,
      cantidad: cantidad,
      enFoco: false,
      onTapCampo: alTocar ?? () {},
      onCambioCantidad: cambios.add,
    ),
  );
}

Widget _seccion({
  required bool porPieza,
  List<bool>? modos,
  VoidCallback? alCerrar,
  Map<int, int> cantidades = const {},
  int totalPiezas = 0,
  int importeCentavos = 0,
  String importeTotal = '',
  List<String>? toques,
}) {
  return _app(
    SeccionMonedas(
      porPieza: porPieza,
      onCambioModo: (v) => modos?.add(v),
      onCerrarTeclado: alCerrar ?? () {},
      importeCentavos: importeCentavos,
      importeTotal: importeTotal,
      totalEnFoco: false,
      onTapTotal: () => toques?.add('total'),
      cantidades: cantidades,
      centavosEnFoco: null,
      onTapDenominacion: (d) => toques?.add('${d.centavos}'),
      onCambioCantidad: (d, c) => toques?.add('${d.centavos}:$c'),
      totalPiezas: totalPiezas,
    ),
  );
}

void main() {
  final b500 = Denominacion.billetes[1];

  testWidgets('el mas suma uno', (tester) async {
    final cambios = <int>[];
    await tester.pumpWidget(_fila(b500, 3, cambios));
    await tester.tap(find.bySemanticsLabel('Agregar un billete de 500'));
    expect(cambios, [4]);
  });

  testWidgets('el menos resta uno', (tester) async {
    final cambios = <int>[];
    await tester.pumpWidget(_fila(b500, 3, cambios));
    await tester.tap(find.bySemanticsLabel('Quitar un billete de 500'));
    expect(cambios, [2]);
  });

  testWidgets('la cantidad no baja de cero', (tester) async {
    final cambios = <int>[];
    await tester.pumpWidget(_fila(b500, 0, cambios));
    await tester.tap(find.bySemanticsLabel('Quitar un billete de 500'));
    expect(cambios, isEmpty);
  });

  testWidgets('la cantidad no pasa del maximo', (tester) async {
    final cambios = <int>[];
    await tester.pumpWidget(
      _fila(b500, ReglasConteo.maxCantidadPorDenominacion, cambios),
    );
    await tester.tap(find.bySemanticsLabel('Agregar un billete de 500'));
    expect(cambios, isEmpty);
  });

  testWidgets('cantidad cero muestra placeholder e importe cero',
      (tester) async {
    await tester.pumpWidget(_fila(b500, 0, []));
    expect(find.text('0'), findsOneWidget);
    expect(find.text('\$0'), findsOneWidget);
  });

  testWidgets('importe con formato de moneda', (tester) async {
    await tester.pumpWidget(_fila(Denominacion.billetes[0], 3, []));
    expect(find.text('3'), findsOneWidget);
    expect(find.text('\$3,000.00'), findsOneWidget);
    expect(find.text('\$1,000'), findsOneWidget);
  });

  testWidgets('tocar el campo avisa', (tester) async {
    var toques = 0;
    await tester.pumpWidget(_fila(b500, 2, [], alTocar: () => toques++));
    await tester.tap(find.text('2'));
    expect(toques, 1);
  });

  testWidgets('el mas usa el color de la denominacion', (tester) async {
    await tester.pumpWidget(_fila(b500, 0, []));
    final colores =
        tester.widgetList<Material>(find.byType(Material)).map((m) => m.color);
    expect(colores, contains(ColoresDenominacion.de(b500)));
  });

  testWidgets('semantica de billetes', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_fila(b500, 0, []));
    expect(
      find.bySemanticsLabel('Cantidad de billetes de 500 pesos'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Agregar un billete de 500'), findsOneWidget);
    expect(find.bySemanticsLabel('Quitar un billete de 500'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('semantica de monedas', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_fila(Denominacion.monedas.last, 0, []));
    expect(
      find.bySemanticsLabel('Cantidad de monedas de 0.50 pesos'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Agregar una moneda de 0.50 pesos'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Quitar una moneda de 0.50 pesos'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('monedas apagado: un solo campo y su leyenda', (tester) async {
    final toques = <String>[];
    await tester.pumpWidget(_seccion(porPieza: false, toques: toques));
    expect(find.text(SeccionMonedas.leyendaTotal), findsOneWidget);
    expect(find.text('Importe total \$'), findsOneWidget);
    expect(find.byType(FilaDenominacion), findsNothing);
    expect(find.text('0.00'), findsOneWidget);
    await tester.tap(find.text('0.00'));
    expect(toques, ['total']);
  });

  testWidgets('monedas apagado muestra importe', (tester) async {
    await tester.pumpWidget(
      _seccion(porPieza: false, importeTotal: '83', importeCentavos: 8300),
    );
    expect(find.text('\$83.00'), findsOneWidget);
  });

  testWidgets('monedas activo: una fila por pieza y total', (tester) async {
    await tester.pumpWidget(
      _seccion(
        porPieza: true,
        cantidades: {1000: 2, 500: 1},
        totalPiezas: 3,
        importeCentavos: 2500,
      ),
    );
    expect(find.byType(FilaDenominacion), findsNWidgets(5));
    for (final texto in ['\$10', '\$5', '\$2', '\$1', '\$0.50']) {
      expect(find.text(texto), findsOneWidget);
    }
    expect(find.text('3 monedas en total'), findsOneWidget);
    expect(find.text(SeccionMonedas.leyendaPorPieza), findsOneWidget);
    expect(find.text('\$25.00'), findsOneWidget);
    expect(find.text('\$20.00'), findsOneWidget);
    expect(find.text('Monedas'), findsOneWidget);
  });

  testWidgets('una moneda en total va en singular', (tester) async {
    await tester.pumpWidget(_seccion(porPieza: true, totalPiezas: 1));
    expect(find.text('1 moneda en total'), findsOneWidget);
  });

  testWidgets('las filas de monedas reportan cambios', (tester) async {
    final toques = <String>[];
    await tester.pumpWidget(
      _seccion(porPieza: true, cantidades: {1000: 2}, toques: toques),
    );
    await tester.tap(find.bySemanticsLabel('Agregar una moneda de 10 pesos'));
    expect(toques, ['1000:3']);
  });

  testWidgets('cambiar el check informa el modo y cierra el teclado',
      (tester) async {
    final modos = <bool>[];
    var cierres = 0;
    await tester.pumpWidget(
      _seccion(porPieza: false, modos: modos, alCerrar: () => cierres++),
    );
    await tester.tap(find.byType(Checkbox));
    expect(modos, [true]);
    expect(cierres, 1);
  });
}
