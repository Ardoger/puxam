import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_platform_interface/in_app_purchase_platform_interface.dart';
import 'package:puxam/services/compras/servicio_compras.dart';
import 'package:puxam/services/compras/servicio_compras_play.dart';

import 'fakes/fake_plataforma_compras.dart';

ProductDetails _producto() => ProductDetails(
      id: idProductoQuitarAnuncios,
      title: 'Quitar anuncios',
      description: 'Compra unica',
      price: '1.00',
      rawPrice: 1,
      currencyCode: 'USD',
    );

PurchaseDetails _compra(
  PurchaseStatus estado, {
  required bool pendiente,
  String id = idProductoQuitarAnuncios,
}) =>
    PurchaseDetails(
      productID: id,
      verificationData: PurchaseVerificationData(
        localVerificationData: '',
        serverVerificationData: '',
        source: 'prueba',
      ),
      transactionDate: null,
      status: estado,
    )..pendingCompletePurchase = pendiente;

void main() {
  late FakePlataformaCompras plataforma;
  late ServicioComprasPlay servicio;
  late List<ResultadoCompra> resultados;

  setUpAll(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    InAppPurchase.instance;
    debugDefaultTargetPlatformOverride = null;
  });

  setUp(() {
    plataforma = FakePlataformaCompras();
    InAppPurchasePlatform.instance = plataforma;
    servicio = ServicioComprasPlay();
    resultados = [];
    servicio.resultados.listen(resultados.add);
  });

  tearDown(() async {
    await servicio.liberar();
    await plataforma.controlador.close();
  });

  void conProducto() {
    plataforma.respuestaProductos = ProductDetailsResponse(
      productDetails: [_producto()],
      notFoundIDs: const [],
    );
  }

  Future<void> emitir(PurchaseDetails compra) async {
    plataforma.controlador.add([compra]);
    await pumpEventQueue();
  }

  test('sin Play Store el producto no esta disponible y comprar no lanza', () async {
    plataforma.disponible = false;
    expect(await servicio.productoDisponible(), isFalse);
    await servicio.comprar();
    await pumpEventQueue();
    expect(plataforma.compras, 0);
  });

  test('con producto disponible productoDisponible devuelve true', () async {
    conProducto();
    expect(await servicio.productoDisponible(), isTrue);
  });

  test('producto no encontrado emite error al comprar', () async {
    await servicio.comprar();
    await pumpEventQueue();
    expect(resultados, [ResultadoCompra.error]);
    expect(plataforma.compras, 0);
  });

  test('compra no iniciada emite error', () async {
    conProducto();
    plataforma.compraIniciada = false;
    await servicio.comprar();
    await pumpEventQueue();
    expect(plataforma.compras, 1);
    expect(resultados, [ResultadoCompra.error]);
  });

  test('compra exitosa emite comprado y completa si esta pendiente', () async {
    final compra = _compra(PurchaseStatus.purchased, pendiente: true);
    await emitir(compra);
    expect(resultados, [ResultadoCompra.comprado]);
    expect(plataforma.completadas, [compra]);
  });

  test('compra exitosa emite comprado y no completa si no esta pendiente', () async {
    await emitir(_compra(PurchaseStatus.purchased, pendiente: false));
    expect(resultados, [ResultadoCompra.comprado]);
    expect(plataforma.completadas, isEmpty);
  });

  test('restaurar emite restaurado', () async {
    await servicio.restaurar();
    await emitir(_compra(PurchaseStatus.restored, pendiente: false));
    expect(plataforma.restauraciones, 1);
    expect(resultados, [ResultadoCompra.restaurado]);
  });

  test('compra cancelada emite cancelado', () async {
    await emitir(_compra(PurchaseStatus.canceled, pendiente: false));
    expect(resultados, [ResultadoCompra.cancelado]);
  });

  test('compra pendiente emite pendiente', () async {
    await emitir(_compra(PurchaseStatus.pending, pendiente: false));
    expect(resultados, [ResultadoCompra.pendiente]);
  });

  test('compras de otro producto se ignoran', () async {
    await emitir(_compra(PurchaseStatus.purchased, pendiente: true, id: 'otro'));
    expect(resultados, isEmpty);
    expect(plataforma.completadas, isEmpty);
  });

  test('una excepcion al consultar disponibilidad no se propaga', () async {
    plataforma.errorDisponible = StateError('falla');
    expect(await servicio.productoDisponible(), isFalse);
    await servicio.comprar();
    await pumpEventQueue();
    expect(resultados, [ResultadoCompra.error]);
  });

  test('una excepcion al comprar no se propaga y emite error', () async {
    conProducto();
    plataforma.errorCompra = StateError('falla');
    await servicio.comprar();
    await pumpEventQueue();
    expect(resultados, [ResultadoCompra.error]);
  });

  test('una excepcion al restaurar no se propaga y emite error', () async {
    plataforma.errorRestauracion = StateError('falla');
    await servicio.restaurar();
    await pumpEventQueue();
    expect(resultados, [ResultadoCompra.error]);
  });

  test('una excepcion al completar emite error y no comprado', () async {
    plataforma.errorCompletar = StateError('falla');
    await emitir(_compra(PurchaseStatus.purchased, pendiente: true));
    expect(resultados, [ResultadoCompra.error]);
  });

  test('un error en el flujo de compras emite error', () async {
    plataforma.controlador.addError(StateError('falla'));
    await pumpEventQueue();
    expect(resultados, [ResultadoCompra.error]);
  });
}
