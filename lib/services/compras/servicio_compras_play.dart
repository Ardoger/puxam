import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';

import 'servicio_compras.dart';
import 'traduccion_compra.dart';

const String idProductoQuitarAnuncios = 'quitar_anuncios';

class ServicioComprasPlay implements ServicioCompras {
  ServicioComprasPlay({InAppPurchase? plataforma})
      : _plataforma = plataforma ?? InAppPurchase.instance {
    _suscripcion = _plataforma.purchaseStream.listen(
      _procesar,
      onError: (Object _) => _resultados.add(ResultadoCompra.error),
    );
  }

  final InAppPurchase _plataforma;
  final StreamController<ResultadoCompra> _resultados =
      StreamController<ResultadoCompra>.broadcast();
  late final StreamSubscription<List<PurchaseDetails>> _suscripcion;
  ProductDetails? _producto;

  @override
  String get idProducto => idProductoQuitarAnuncios;

  @override
  Stream<ResultadoCompra> get resultados => _resultados.stream;

  @override
  Future<bool> productoDisponible() async => await _consultarProducto() != null;

  @override
  Future<void> comprar() async {
    try {
      final producto = _producto ?? await _consultarProducto();
      if (producto == null) {
        _resultados.add(ResultadoCompra.error);
        return;
      }
      final iniciada = await _plataforma.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: producto),
      );
      if (!iniciada) _resultados.add(ResultadoCompra.error);
    } catch (_) {
      _resultados.add(ResultadoCompra.error);
    }
  }

  @override
  Future<void> restaurar() async {
    try {
      await _plataforma.restorePurchases();
    } catch (_) {
      _resultados.add(ResultadoCompra.error);
    }
  }

  @override
  Future<void> liberar() async {
    await _suscripcion.cancel();
    await _resultados.close();
  }

  Future<ProductDetails?> _consultarProducto() async {
    try {
      if (!await _plataforma.isAvailable()) return null;
      final respuesta = await _plataforma.queryProductDetails({idProducto});
      if (respuesta.error != null) return null;
      for (final producto in respuesta.productDetails) {
        if (producto.id == idProducto) return _producto = producto;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _procesar(List<PurchaseDetails> compras) async {
    for (final compra in compras) {
      if (compra.productID != idProducto) continue;
      final traduccion = traducirEstadoCompra(
        compra.status,
        pendingCompletePurchase: compra.pendingCompletePurchase,
      );
      if (traduccion.completar) {
        try {
          await _plataforma.completePurchase(compra);
        } catch (_) {
          _resultados.add(ResultadoCompra.error);
          continue;
        }
      }
      _resultados.add(traduccion.resultado);
    }
  }
}
