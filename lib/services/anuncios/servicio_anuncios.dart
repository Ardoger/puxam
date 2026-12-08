import 'package:flutter/widgets.dart';

abstract class ServicioAnuncios {
  static const double alturaReservada = 50;

  Future<void> inicializar();

  bool get puedeSolicitarAnuncios;

  Widget construirBanner(double anchoDisponible);
}
