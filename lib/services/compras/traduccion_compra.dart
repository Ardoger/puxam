import 'package:in_app_purchase/in_app_purchase.dart';

import 'servicio_compras.dart';

class TraduccionCompra {
  const TraduccionCompra(this.resultado, {required this.completar});

  final ResultadoCompra resultado;
  final bool completar;

  @override
  bool operator ==(Object other) =>
      other is TraduccionCompra &&
      other.resultado == resultado &&
      other.completar == completar;

  @override
  int get hashCode => Object.hash(resultado, completar);
}

TraduccionCompra traducirEstadoCompra(
  PurchaseStatus estado, {
  required bool pendingCompletePurchase,
}) {
  final resultado = switch (estado) {
    PurchaseStatus.purchased => ResultadoCompra.comprado,
    PurchaseStatus.restored => ResultadoCompra.restaurado,
    PurchaseStatus.canceled => ResultadoCompra.cancelado,
    PurchaseStatus.pending => ResultadoCompra.pendiente,
    PurchaseStatus.error => ResultadoCompra.error,
  };
  return TraduccionCompra(resultado, completar: pendingCompletePurchase);
}
