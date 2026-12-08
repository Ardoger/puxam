import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:puxam/main.dart';
import 'package:puxam/screens/pantalla_conteo.dart';
import 'package:puxam/screens/pantalla_quitar_anuncios.dart';
import 'package:puxam/services/compras/servicio_compras.dart';
import 'package:puxam/state/monetizacion_estado.dart';
import 'package:puxam/theme/puxam_tema.dart';

import 'ayudas_pantalla.dart';
import 'fakes/fake_premium_repository.dart';
import 'fakes/fake_servicio_anuncios.dart';
import 'fakes/fake_servicio_compras.dart';
import 'repositorio_falso.dart';

const _quitar = 'Quitar anuncios';
const _restaurar = 'Restaurar compra';
const _noDisponible = 'Compra no disponible por ahora';
const _premium = 'Ya eres premium. Gracias.';

class _Entorno {
  _Entorno(this.compras, this.monetizacion);

  final FakeServicioCompras compras;
  final MonetizacionEstado monetizacion;
}

Future<_Entorno> _crear(
  WidgetTester tester, {
  bool premium = false,
  bool disponible = true,
}) async {
  configurarVista(tester, const Size(800, 1600));
  final compras = FakeServicioCompras()..disponible = disponible;
  final monetizacion = MonetizacionEstado(FakePremiumRepository(premium), compras);
  addTearDown(monetizacion.dispose);
  await monetizacion.cargar();
  return _Entorno(compras, monetizacion);
}

Future<_Entorno> _montarPantalla(
  WidgetTester tester, {
  bool premium = false,
  bool disponible = true,
}) async {
  final entorno = await _crear(tester, premium: premium, disponible: disponible);
  await tester.pumpWidget(_conProvider(
    entorno,
    const PantallaQuitarAnuncios(),
  ));
  await tester.pump();
  return entorno;
}

Widget _conProvider(_Entorno entorno, Widget home) {
  return ChangeNotifierProvider<MonetizacionEstado?>.value(
    value: entorno.monetizacion,
    child: MaterialApp(theme: PuxamTema.claro, home: home),
  );
}

Future<_Entorno> _montarConteo(WidgetTester tester, {bool premium = false}) async {
  final entorno = await _crear(tester, premium: premium);
  await tester.pumpWidget(_conProvider(
    entorno,
    PantallaConteo(
      repositorio: RepositorioFalso(),
      anuncios: FakeServicioAnuncios()..inicializado = true,
    ),
  ));
  await tester.pump();
  return entorno;
}

void main() {
  testWidgets('free explica el pago unico y compra y restaura', (tester) async {
    final entorno = await _montarPantalla(tester);
    expect(find.textContaining('pago único'), findsOneWidget);
    expect(find.textContaining('sin internet'), findsOneWidget);
    await tocarTexto(tester, _quitar);
    expect(entorno.compras.compras, 1);
    await tocarTexto(tester, _restaurar);
    expect(entorno.compras.restauraciones, 1);
    expect(find.text(_premium), findsNothing);
  });

  testWidgets('premium muestra el agradecimiento y oculta la compra',
      (tester) async {
    await _montarPantalla(tester, premium: true);
    expect(find.text(_premium), findsOneWidget);
    expect(find.text(_quitar), findsNothing);
    expect(find.text(_restaurar), findsOneWidget);
  });

  testWidgets('sin producto el boton de compra queda deshabilitado',
      (tester) async {
    final entorno = await _montarPantalla(tester, disponible: false);
    expect(find.text(_noDisponible), findsOneWidget);
    expect(find.text(_quitar), findsNothing);
    await tocarTexto(tester, _noDisponible);
    expect(entorno.compras.compras, 0);
    expect(
      tester.getSemantics(find.text(_noDisponible)),
      containsSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
    );
  });

  testWidgets('con producto el boton de compra esta habilitado en semantica',
      (tester) async {
    await _montarPantalla(tester);
    expect(
      tester.getSemantics(find.text(_quitar)),
      containsSemantics(
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
  });

  testWidgets('un mensaje viejo se limpia al reabrir la pantalla',
      (tester) async {
    final entorno = await _montarPantalla(tester);
    entorno.compras.emitir(ResultadoCompra.cancelado);
    await tester.pump();
    await tester.pump();
    expect(find.text(MonetizacionEstado.mensajeCancelado), findsOneWidget);
    await tester.pumpWidget(_conProvider(entorno, const SizedBox()));
    await tester.pumpWidget(
      _conProvider(entorno, const PantallaQuitarAnuncios()),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text(MonetizacionEstado.mensajeCancelado), findsNothing);
  });

  testWidgets('muestra los mensajes de cancelado, pendiente y error',
      (tester) async {
    final entorno = await _montarPantalla(tester);
    for (final (resultado, texto) in [
      (ResultadoCompra.cancelado, MonetizacionEstado.mensajeCancelado),
      (ResultadoCompra.pendiente, MonetizacionEstado.mensajePendiente),
      (ResultadoCompra.error, MonetizacionEstado.mensajeError),
    ]) {
      entorno.compras.emitir(resultado);
      await tester.pump();
      await tester.pump();
      expect(find.text(texto), findsOneWidget);
    }
  });

  testWidgets('una compra exitosa cambia la pantalla a premium',
      (tester) async {
    final entorno = await _montarPantalla(tester);
    entorno.compras.emitir(ResultadoCompra.comprado);
    await tester.pump();
    await tester.pump();
    expect(find.text(_premium), findsOneWidget);
    expect(find.text(_quitar), findsNothing);
  });

  testWidgets('la ayuda abre la pantalla de compra solo en free',
      (tester) async {
    await _montarConteo(tester);
    await tocarTexto(tester, 'Mostrar ayuda');
    await tocarTexto(tester, _quitar);
    await tester.pumpAndSettle();
    expect(find.byType(PantallaQuitarAnuncios), findsOneWidget);
    expect(find.text(_quitar), findsOneWidget);
  });

  testWidgets('premium no muestra el boton en la ayuda', (tester) async {
    await _montarConteo(tester, premium: true);
    await tocarTexto(tester, 'Mostrar ayuda');
    expect(find.text(_quitar), findsNothing);
  });

  testWidgets('al volverse premium desaparece la zona de anuncios',
      (tester) async {
    final entorno = await _montarConteo(tester);
    await tocarTexto(tester, 'Mostrar ayuda');
    expect(find.byKey(const Key('banner_falso')), findsOneWidget);
    expect(find.text(_quitar), findsOneWidget);
    entorno.compras.emitir(ResultadoCompra.comprado);
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('banner_falso')), findsNothing);
    expect(find.text(_quitar), findsNothing);
    expect(
      tester.getSize(find.byKey(const Key('espacio-banner'))).height,
      0,
    );
  });

  testWidgets('PuxamApp recibe las dependencias por constructor',
      (tester) async {
    final entorno = await _crear(tester, premium: true);
    await tester.pumpWidget(PuxamApp(
      repositorio: RepositorioFalso(),
      anuncios: FakeServicioAnuncios()..inicializado = true,
      monetizacion: entorno.monetizacion,
    ));
    await tester.pump();
    expect(find.byKey(const Key('banner_falso')), findsNothing);
  });
}
