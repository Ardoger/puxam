import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puxam/main.dart';

import 'repositorio_falso.dart';

void main() {
  testWidgets('la app arranca y muestra la pantalla de conteo', (tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(PuxamApp(repositorio: RepositorioFalso()));
    await tester.pump();
    expect(find.text('Pesos — conteo'), findsOneWidget);
    expect(find.text('Guardar conteo'), findsOneWidget);
  });
}
