import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puxam/screens/pantalla_conteo.dart';
import 'package:puxam/theme/puxam_tema.dart';
import 'package:puxam/widgets/banda_diferencia.dart';
import 'package:puxam/widgets/teclado_numerico.dart';

import 'ayudas_pantalla.dart';
import 'repositorio_falso.dart';

const _tamanos = <String, Size>{
  '360x640': Size(360, 640),
  '320x568': Size(320, 568),
  '412x915': Size(412, 915),
  '800x360 horizontal': Size(800, 360),
};

const _totalManual = 'Total manual en pesos';
const _billetes1000 = 'Cantidad de billetes de 1000 pesos';
const _billetes20 = 'Cantidad de billetes de 20 pesos';
const _importeMonedas = 'Importe total de monedas en pesos';

Future<void> _montar(WidgetTester tester, Size tamano) async {
  configurarVista(tester, tamano);
  await tester.pumpWidget(MaterialApp(
    theme: PuxamTema.claro,
    home: PantallaConteo(repositorio: RepositorioFalso()),
  ));
  await tester.pump();
}

void _verificarVisible(WidgetTester tester, Finder objetivo) {
  final teclado = tester.getRect(find.byType(TecladoNumerico));
  final banner = tester.getRect(find.byKey(const Key('espacio-banner')));
  final rect = tester.getRect(objetivo);
  expect(rect.bottom, lessThanOrEqualTo(teclado.top));
  expect(rect.top, greaterThanOrEqualTo(banner.bottom));
}

void main() {
  for (final entrada in _tamanos.entries) {
    final tamano = entrada.value;
    group(entrada.key, () {
      testWidgets('el teclado no excede 45 por ciento y no hay overflow',
          (tester) async {
        await _montar(tester, tamano);
        for (final etiqueta in [_billetes20, _importeMonedas, _totalManual]) {
          await enfocarConScroll(tester, etiqueta);
          expect(tester.takeException(), isNull);
          final teclado = tester.getRect(find.byType(TecladoNumerico));
          expect(teclado.height, lessThanOrEqualTo(tamano.height * 0.45));
        }
      });

      testWidgets('el campo con foco queda visible sobre el teclado',
          (tester) async {
        await _montar(tester, tamano);
        for (final etiqueta in [_totalManual, _billetes1000, _billetes20]) {
          await enfocarConScroll(tester, etiqueta);
          expect(tester.takeException(), isNull);
          _verificarVisible(tester, find.bySemanticsLabel(etiqueta));
        }
      });

      testWidgets('la banda de diferencia es accesible con scroll',
          (tester) async {
        await _montar(tester, tamano);
        await enfocarConScroll(tester, _totalManual);
        await tester.scrollUntilVisible(
          find.byType(BandaDiferencia),
          100,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        _verificarVisible(tester, find.byType(BandaDiferencia));
      });
    });
  }
}
