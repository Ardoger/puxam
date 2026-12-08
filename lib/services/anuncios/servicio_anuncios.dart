import 'package:flutter/widgets.dart';

abstract class ServicioAnuncios {
  Future<void> inicializar();

  bool get puedeSolicitarAnuncios;

  Widget construirBanner(double anchoDisponible);
}
