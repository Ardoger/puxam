import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puxam/main.dart';

import 'ayudas_pantalla.dart';
import 'repositorio_falso.dart';

void main() {
  testWidgets('la app arranca y muestra la pantalla de conteo', (tester) async {
    configurarVista(tester, const Size(800, 3000));
    await tester.pumpWidget(PuxamApp(repositorio: RepositorioFalso()));
    await tester.pump();
    expect(find.text('Pesos — conteo'), findsOneWidget);
    expect(find.text('Guardar conteo'), findsOneWidget);
  });
}
