import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puxam/theme/puxam_colores.dart';
import 'package:puxam/theme/puxam_tema.dart';
import 'package:puxam/widgets/banda_diferencia.dart';
import 'package:puxam/widgets/renglon_total_contado.dart';
import 'package:puxam/widgets/tarjetas_totales.dart';

Widget _app(Widget hijo) => MaterialApp(
      theme: PuxamTema.claro,
      home: Scaffold(body: SingleChildScrollView(child: hijo)),
    );

Widget _banda(int contado, int? manual) => _app(
      BandaDiferencia(
        contadoCentavos: contado,
        manualCentavos: manual,
        diferenciaCentavos: manual == null ? null : contado - manual,
      ),
    );

Color _fondoBanda(WidgetTester tester) {
  final caja = tester.widget<DecoratedBox>(
    find.descendant(
      of: find.byType(BandaDiferencia),
      matching: find.byType(DecoratedBox),
    ),
  );
  return (caja.decoration as BoxDecoration).color!;
}

void main() {
  group('TarjetaTotalContado', () {
    testWidgets('plural sin monedas', (tester) async {
      await tester.pumpWidget(_app(const TarjetaTotalContado(
        totalCentavos: 150000,
        totalPiezas: 3,
        monedasCentavos: 0,
      )));
      expect(find.text('Total contado'), findsOneWidget);
      expect(find.text('\$1,500.00'), findsOneWidget);
      expect(find.text('3 billetes'), findsOneWidget);
    });

    testWidgets('singular con monedas', (tester) async {
      await tester.pumpWidget(_app(const TarjetaTotalContado(
        totalCentavos: 108300,
        totalPiezas: 1,
        monedasCentavos: 8300,
      )));
      expect(find.text('1 billete + \$83.00 en monedas'), findsOneWidget);
    });

    testWidgets('cero billetes en plural', (tester) async {
      await tester.pumpWidget(_app(const TarjetaTotalContado(
        totalCentavos: 0,
        totalPiezas: 0,
        monedasCentavos: 0,
      )));
      expect(find.text('0 billetes'), findsOneWidget);
    });
  });

  group('TarjetaTotalManual', () {
    testWidgets('leyenda, borde de acento y campo de solo lectura',
        (tester) async {
      final handle = tester.ensureSemantics();
      var toques = 0;
      await tester.pumpWidget(_app(TarjetaTotalManual(
        valor: '',
        enFoco: false,
        onTap: () => toques++,
      )));
      expect(find.text('Total manual'), findsOneWidget);
      expect(
        find.text('Lo que debería haber, según tu registro'),
        findsOneWidget,
      );
      expect(find.text('0.00'), findsOneWidget);
      final decoracion = tester
          .widget<DecoratedBox>(find.byType(DecoratedBox).first)
          .decoration as BoxDecoration;
      final borde = decoracion.border! as Border;
      expect(borde.top.color, PuxamColores.claro.acento);
      expect(borde.top.width, 2);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Total manual en pesos')),
        isNotNull,
      );
      await tester.tap(find.text('0.00'));
      expect(toques, 1);
      handle.dispose();
    });

    testWidgets('muestra el valor con prefijo', (tester) async {
      await tester.pumpWidget(_app(TarjetaTotalManual(
        valor: '1500.5',
        enFoco: true,
        onTap: () {},
      )));
      expect(find.text('\$1500.5'), findsOneWidget);
    });
  });

  group('BandaDiferencia', () {
    testWidgets('sin manual', (tester) async {
      await tester.pumpWidget(_banda(1000, null));
      expect(
        find.text('Escribe el total manual para comparar'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Al escribirlo verás aquí si te falta, te sobra o cuadra exacto.',
        ),
        findsOneWidget,
      );
      expect(_fondoBanda(tester), PuxamColores.claro.superficie);
    });

    testWidgets('cuadra', (tester) async {
      await tester.pumpWidget(_banda(150000, 150000));
      expect(find.text('Cuadra exacto'), findsOneWidget);
      expect(find.text('\$0.00'), findsOneWidget);
      expect(
        find.text('Contado \$1,500.00 = Manual \$1,500.00'),
        findsOneWidget,
      );
      expect(_fondoBanda(tester), PuxamColores.claro.okFondo);
    });

    testWidgets('sobrante', (tester) async {
      await tester.pumpWidget(_banda(150000, 140000));
      expect(find.text('Sobrante'), findsOneWidget);
      expect(find.text('+\$100.00'), findsOneWidget);
      expect(
        find.text('Contaste \$1,500.00 y esperabas \$1,400.00'),
        findsOneWidget,
      );
      expect(_fondoBanda(tester), PuxamColores.claro.avisoFondo);
    });

    testWidgets('faltante', (tester) async {
      await tester.pumpWidget(_banda(140000, 150000));
      expect(find.text('Faltante'), findsOneWidget);
      expect(find.text('-\$100.00'), findsOneWidget);
      expect(
        find.text('Contaste \$1,400.00 y esperabas \$1,500.00'),
        findsOneWidget,
      );
      expect(_fondoBanda(tester), PuxamColores.claro.maloFondo);
    });

    testWidgets('semantica anuncia el estado con texto', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_banda(140000, 150000));
      final nodo = tester.getSemantics(find.byType(BandaDiferencia));
      expect(nodo.label, contains('Faltante'));
      expect(nodo.label, contains('-\$100.00'));
      expect(nodo.label, contains('esperabas'));
      handle.dispose();
    });
  });

  testWidgets('RenglonTotalContado muestra titulo e importe', (tester) async {
    await tester.pumpWidget(_app(
      const RenglonTotalContado(totalCentavos: 1234567),
    ));
    expect(find.text('Total contado'), findsOneWidget);
    expect(find.text('\$12,345.67'), findsOneWidget);
  });
}
