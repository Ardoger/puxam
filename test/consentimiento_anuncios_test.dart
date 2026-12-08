import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puxam/screens/pantalla_conteo.dart';
import 'package:puxam/services/anuncios/servicio_anuncios_admob.dart';
import 'package:puxam/services/anuncios/servicio_consentimiento.dart';
import 'package:puxam/theme/puxam_tema.dart';

import 'ayudas_pantalla.dart';
import 'fakes/fake_servicio_consentimiento.dart';
import 'repositorio_falso.dart';

const _textoBoton = 'Preferencias de privacidad';

Future<void> _montar(
  WidgetTester tester,
  ServicioConsentimiento consentimiento,
) async {
  configurarVista(tester, const Size(800, 1600));
  await tester.pumpWidget(MaterialApp(
    theme: PuxamTema.claro,
    home: PantallaConteo(
      repositorio: RepositorioFalso(),
      consentimiento: consentimiento,
    ),
  ));
  await tester.pump();
  await tocarTexto(tester, 'Mostrar ayuda');
}

void main() {
  test('sin permiso no se inicializa el SDK ni se permite el banner',
      () async {
    final consentimiento = FakeServicioConsentimiento(permiso: false);
    var iniciosSdk = 0;
    final anuncios = ServicioAnunciosAdmob(
      consentimiento,
      iniciarSdk: () async => iniciosSdk++,
    );
    await anuncios.inicializar();
    expect(consentimiento.solicitudes, 1);
    expect(iniciosSdk, 0);
    expect(anuncios.puedeSolicitarAnuncios, isFalse);
  });

  test('con permiso se inicializa el SDK despues del consentimiento',
      () async {
    final consentimiento = FakeServicioConsentimiento();
    final orden = <String>[];
    final anuncios = ServicioAnunciosAdmob(
      consentimiento,
      iniciarSdk: () async => orden.add('sdk:${consentimiento.solicitudes}'),
    );
    await anuncios.inicializar();
    expect(orden, ['sdk:1']);
    expect(anuncios.puedeSolicitarAnuncios, isTrue);
  });

  test('una falla del consentimiento no rompe el arranque y reintenta',
      () async {
    final consentimiento = FakeServicioConsentimiento(falla: true);
    var iniciosSdk = 0;
    final anuncios = ServicioAnunciosAdmob(
      consentimiento,
      iniciarSdk: () async => iniciosSdk++,
    );
    await anuncios.inicializar();
    expect(iniciosSdk, 0);
    expect(anuncios.puedeSolicitarAnuncios, isFalse);
    await anuncios.inicializar();
    expect(consentimiento.solicitudes, 2);
  });

  test('una falla al iniciar el SDK deja la app sin anuncios', () async {
    final anuncios = ServicioAnunciosAdmob(
      FakeServicioConsentimiento(),
      iniciarSdk: () async => throw StateError('sdk'),
    );
    await anuncios.inicializar();
    expect(anuncios.puedeSolicitarAnuncios, isFalse);
  });

  testWidgets('el boton aparece solo cuando se requiere', (tester) async {
    final consentimiento = FakeServicioConsentimiento(requiereOpciones: true);
    await consentimiento.solicitar();
    await _montar(tester, consentimiento);
    expect(find.text(_textoBoton), findsOneWidget);
    await tester.tap(find.text(_textoBoton));
    await tester.pump();
    expect(consentimiento.opcionesMostradas, 1);
  });

  testWidgets('una falla al abrir las opciones no rompe la pantalla',
      (tester) async {
    final consentimiento =
        FakeServicioConsentimiento(requiereOpciones: true, fallaOpciones: true);
    await consentimiento.solicitar();
    await _montar(tester, consentimiento);
    await tester.tap(find.text(_textoBoton));
    await tester.pump();
    expect(consentimiento.opcionesMostradas, 1);
    expect(tester.takeException(), isNull);
    expect(find.text(_textoBoton), findsOneWidget);
  });

  testWidgets('el boton no aparece si no se requiere', (tester) async {
    final consentimiento = FakeServicioConsentimiento();
    await consentimiento.solicitar();
    await _montar(tester, consentimiento);
    expect(find.text(_textoBoton), findsNothing);
  });

  testWidgets('el boton no aparece si la consulta fallo', (tester) async {
    final consentimiento =
        FakeServicioConsentimiento(requiereOpciones: true, falla: true);
    await expectLater(consentimiento.solicitar(), throwsStateError);
    await _montar(tester, consentimiento);
    expect(find.text(_textoBoton), findsNothing);
  });
}
