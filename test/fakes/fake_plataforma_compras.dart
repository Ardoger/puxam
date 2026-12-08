import 'dart:async';

import 'package:in_app_purchase_platform_interface/in_app_purchase_platform_interface.dart';

class FakePlataformaCompras extends InAppPurchasePlatform {
  final StreamController<List<PurchaseDetails>> controlador =
      StreamController<List<PurchaseDetails>>.broadcast();
  bool disponible = true;
  ProductDetailsResponse respuestaProductos = ProductDetailsResponse(
    productDetails: const [],
    notFoundIDs: const [],
  );
  bool compraIniciada = true;
  Object? errorDisponible;
  Object? errorCompra;
  Object? errorRestauracion;
  Object? errorCompletar;
  int compras = 0;
  int restauraciones = 0;
  final List<PurchaseDetails> completadas = [];

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => controlador.stream;

  @override
  Future<bool> isAvailable() async {
    final error = errorDisponible;
    if (error != null) throw error;
    return disponible;
  }

  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> identifiers) async =>
      respuestaProductos;

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    compras++;
    final error = errorCompra;
    if (error != null) throw error;
    return compraIniciada;
  }

  @override
  Future<void> restorePurchases({String? applicationUserName}) async {
    restauraciones++;
    final error = errorRestauracion;
    if (error != null) throw error;
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async {
    completadas.add(purchase);
    final error = errorCompletar;
    if (error != null) throw error;
  }
}
