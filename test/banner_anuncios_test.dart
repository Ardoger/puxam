import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:puxam/screens/pantalla_conteo.dart';
import 'package:puxam/services/anuncios/ids_anuncios.dart';
import 'package:puxam/services/anuncios/servicio_anuncios.dart';
import 'package:puxam/state/monetizacion_estado.dart';
import 'package:puxam/theme/puxam_tema.dart';

import 'ayudas_pantalla.dart';
import 'fakes/fake_premium_repository.dart';
import 'fakes/fake_servicio_anuncios.dart';
import 'fakes/fake_servicio_compras.dart';
import 'repositorio_falso.dart';

class _AnunciosContados extends FakeServicioAnuncios {
  int banners = 0;

  @override
  Widget construirBanner(double anchoDisponible) {
    banners++;
    return super.construirBanner(anchoDisponible);
  }
}

Future<void> _montar(
  WidgetTester tester,
  ServicioAnuncios anuncios, {
  bool premium = false,
}) async {
  configurarVista(tester, const Size(800, 1600));
  final monetizacion =
      MonetizacionEstado(FakePremiumRepository(premium), FakeServicioCompras());
  addTearDown(monetizacion.dispose);
  await monetizacion.cargar();
  await tester.pumpWidget(
    ChangeNotifierProvider<MonetizacionEstado?>.value(
      value: monetizacion,
      child: MaterialApp(
        theme: PuxamTema.claro,
        home: PantallaConteo(
          repositorio: RepositorioFalso(),
          anuncios: anuncios,
        ),
      ),
    ),
  );
  await tester.pump();
}

double _altoEspacio(WidgetTester tester) =>
    tester.getSize(find.byKey(const Key('espacio-banner'))).height;

void main() {
  testWidgets('free con permiso muestra el banner reservado', (tester) async {
    await _montar(tester, FakeServicioAnuncios()..inicializado = true);
    expect(find.byKey(const Key('banner_falso')), findsOneWidget);
    expect(_altoEspacio(tester),
        greaterThanOrEqualTo(ServicioAnuncios.alturaReservada));
    expect(_altoEspacio(tester),
        tester.getSize(find.byKey(const Key('banner_falso'))).height);
  });

  testWidgets('premium no ocupa espacio ni pide el banner', (tester) async {
    final anuncios = _AnunciosContados()..inicializado = true;
    await _montar(tester, anuncios, premium: true);
    expect(find.byKey(const Key('banner_falso')), findsNothing);
    expect(anuncios.banners, 0);
    expect(_altoEspacio(tester), 0);
  });

  testWidgets('sin permiso de anuncios no se pide el banner', (tester) async {
    final anuncios = _AnunciosContados();
    await _montar(tester, anuncios);
    expect(find.byKey(const Key('banner_falso')), findsNothing);
    expect(anuncios.banners, 0);
    expect(_altoEspacio(tester), 0);
  });

  test('el ID de banner real solo se usa en release', () {
    const real = 'ca-app-pub-1/2';
    expect(IdsAnuncios.bannerPara(release: true, configurado: real), real);
    expect(IdsAnuncios.bannerPara(release: false, configurado: real),
        IdsAnuncios.bannerPrueba);
    expect(IdsAnuncios.bannerPara(release: true, configurado: ''),
        IdsAnuncios.bannerPrueba);
  });
}
