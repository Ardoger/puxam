import 'package:flutter/widgets.dart';
import 'package:puxam/services/anuncios/servicio_anuncios.dart';

class FakeServicioAnuncios implements ServicioAnuncios {
  bool inicializado = false;

  @override
  Future<void> inicializar() async => inicializado = true;

  @override
  bool get puedeSolicitarAnuncios => inicializado;

  @override
  Widget construirBanner(double anchoDisponible) =>
      SizedBox(
        key: const Key('banner_falso'),
        width: anchoDisponible,
        height: ServicioAnuncios.alturaReservada + 6,
      );
}
