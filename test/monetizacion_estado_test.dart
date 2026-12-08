import 'package:flutter_test/flutter_test.dart';
import 'package:puxam/services/compras/servicio_compras.dart';
import 'package:puxam/state/monetizacion_estado.dart';

import 'fakes/fake_premium_repository.dart';
import 'fakes/fake_servicio_anuncios.dart';
import 'fakes/fake_servicio_compras.dart';

void main() {
  late FakePremiumRepository repositorio;
  late FakeServicioCompras compras;
  late MonetizacionEstado estado;

  setUp(() async {
    repositorio = FakePremiumRepository();
    compras = FakeServicioCompras();
    estado = MonetizacionEstado(repositorio, compras);
    await estado.cargar();
  });

  tearDown(() async {
    estado.dispose();
    await compras.liberar();
  });

  Future<void> emitir(ResultadoCompra resultado) async {
    compras.emitir(resultado);
    await Future<void>.delayed(Duration.zero);
  }

  test('arranca free con anuncios visibles', () {
    expect(estado.esPremium, isFalse);
    expect(estado.anunciosVisibles, isTrue);
    expect(estado.mensaje, isNull);
  });

  test('comprado pasa a premium y lo guarda', () async {
    await emitir(ResultadoCompra.comprado);
    expect(estado.esPremium, isTrue);
    expect(estado.anunciosVisibles, isFalse);
    expect(repositorio.valor, isTrue);
  });

  test('restaurado pasa a premium y lo guarda', () async {
    await emitir(ResultadoCompra.restaurado);
    expect(estado.esPremium, isTrue);
    expect(repositorio.valor, isTrue);
  });

  test('cancelado sigue free y expone mensaje', () async {
    await emitir(ResultadoCompra.cancelado);
    expect(estado.esPremium, isFalse);
    expect(repositorio.valor, isFalse);
    expect(estado.mensaje, MonetizacionEstado.mensajeCancelado);
  });

  test('pendiente sigue free y expone mensaje', () async {
    await emitir(ResultadoCompra.pendiente);
    expect(estado.esPremium, isFalse);
    expect(estado.mensaje, MonetizacionEstado.mensajePendiente);
  });

  test('error sigue free y expone mensaje', () async {
    await emitir(ResultadoCompra.error);
    expect(estado.esPremium, isFalse);
    expect(repositorio.valor, isFalse);
    expect(estado.mensaje, MonetizacionEstado.mensajeError);
  });

  test('limpiarMensaje borra el mensaje', () async {
    await emitir(ResultadoCompra.error);
    estado.limpiarMensaje();
    expect(estado.mensaje, isNull);
  });

  test('si falla guardar no queda premium', () async {
    repositorio.falla = true;
    await emitir(ResultadoCompra.comprado);
    expect(estado.esPremium, isFalse);
    expect(estado.mensaje, MonetizacionEstado.mensajeErrorGuardar);
  });

  test('carga el valor guardado al iniciar', () async {
    final otroCompras = FakeServicioCompras();
    final otro = MonetizacionEstado(FakePremiumRepository(true), otroCompras);
    await otro.cargar();
    expect(otro.esPremium, isTrue);
    expect(otro.anunciosVisibles, isFalse);
    otro.dispose();
    await otroCompras.liberar();
  });

  test('el fake de anuncios construye banner tras inicializar', () async {
    final anuncios = FakeServicioAnuncios();
    expect(anuncios.puedeSolicitarAnuncios, isFalse);
    await anuncios.inicializar();
    expect(anuncios.puedeSolicitarAnuncios, isTrue);
    expect(anuncios.construirBanner(320), isNotNull);
  });
}
