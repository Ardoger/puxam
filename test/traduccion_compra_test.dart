import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:puxam/services/compras/servicio_compras.dart';
import 'package:puxam/services/compras/servicio_compras_play.dart';
import 'package:puxam/services/compras/traduccion_compra.dart';

void main() {
  const esperado = {
    PurchaseStatus.purchased: ResultadoCompra.comprado,
    PurchaseStatus.restored: ResultadoCompra.restaurado,
    PurchaseStatus.canceled: ResultadoCompra.cancelado,
    PurchaseStatus.pending: ResultadoCompra.pendiente,
    PurchaseStatus.error: ResultadoCompra.error,
  };

  test('el mapa cubre todos los estados', () {
    expect(esperado.keys.toSet(), PurchaseStatus.values.toSet());
  });

  for (final entrada in esperado.entries) {
    for (final pendiente in [true, false]) {
      test('${entrada.key.name} con pendingCompletePurchase=$pendiente', () {
        final traduccion = traducirEstadoCompra(
          entrada.key,
          pendingCompletePurchase: pendiente,
        );
        expect(traduccion.resultado, entrada.value);
        expect(traduccion.completar, pendiente);
      });
    }
  }

  test('el producto es quitar_anuncios', () {
    expect(idProductoQuitarAnuncios, 'quitar_anuncios');
  });
}
