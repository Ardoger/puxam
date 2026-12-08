enum ResultadoCompra { comprado, restaurado, cancelado, pendiente, error }

abstract class ServicioCompras {
  String get idProducto;

  Stream<ResultadoCompra> get resultados;

  Future<bool> productoDisponible();

  Future<void> comprar();

  Future<void> restaurar();

  Future<void> liberar();
}
