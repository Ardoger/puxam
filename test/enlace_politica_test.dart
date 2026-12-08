import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puxam/screens/pantalla_conteo.dart';
import 'package:puxam/services/enlaces/servicio_enlaces.dart';
import 'package:puxam/services/enlaces/urls_puxam.dart';
import 'package:puxam/theme/puxam_tema.dart';

import 'ayudas_pantalla.dart';
import 'fakes/fake_servicio_enlaces.dart';
import 'repositorio_falso.dart';

const _textoEnlace = 'Política de privacidad';

Future<void> _montar(WidgetTester tester, ServicioEnlaces? enlaces) async {
  configurarVista(tester, const Size(800, 1600));
  await tester.pumpWidget(MaterialApp(
    theme: PuxamTema.claro,
    home: PantallaConteo(repositorio: RepositorioFalso(), enlaces: enlaces),
  ));
  await tester.pump();
  await tocarTexto(tester, 'Mostrar ayuda');
}

void main() {
  test('la politica apunta a una URL https publica', () {
    final url = UrlsPuxam.politicaPrivacidad;
    expect(url.scheme, 'https');
    expect(url.host, 'ardoger.github.io');
    expect(url.path, '/puxam/');
  });

  testWidgets('sin servicio de enlaces no se muestra el enlace',
      (tester) async {
    await _montar(tester, null);
    expect(find.text(_textoEnlace), findsNothing);
  });

  testWidgets('el enlace abre la politica de privacidad', (tester) async {
    final enlaces = FakeServicioEnlaces();
    await _montar(tester, enlaces);
    await tocarTexto(tester, _textoEnlace);
    expect(enlaces.abiertos, [UrlsPuxam.politicaPrivacidad]);
    expect(find.text('No se pudo abrir el enlace.'), findsNothing);
  });

  testWidgets('si no se puede abrir se avisa al usuario', (tester) async {
    final enlaces = FakeServicioEnlaces(resultado: false);
    await _montar(tester, enlaces);
    await tocarTexto(tester, _textoEnlace);
    await tester.pump();
    expect(enlaces.abiertos, hasLength(1));
    expect(find.text('No se pudo abrir el enlace.'), findsOneWidget);
  });
}
