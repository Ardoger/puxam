import 'dart:async';

import 'package:puxam/services/compras/servicio_compras.dart';

class FakeServicioCompras implements ServicioCompras {
  final StreamController<ResultadoCompra> controlador =
      StreamController<ResultadoCompra>.broadcast();
  bool disponible = true;
  int compras = 0;
  int restauraciones = 0;
  bool liberado = false;

  @override
  String get idProducto => 'puxam_premium';

  @override
  Stream<ResultadoCompra> get resultados => controlador.stream;

  @override
  Future<bool> productoDisponible() async => disponible;

  @override
  Future<void> comprar() async => compras++;

  @override
  Future<void> restaurar() async => restauraciones++;

  @override
  Future<void> liberar() async {
    liberado = true;
    await controlador.close();
  }

  void emitir(ResultadoCompra resultado) => controlador.add(resultado);
}
