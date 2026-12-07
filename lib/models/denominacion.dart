enum TipoDenominacion { billete, moneda }

class Denominacion {
  const Denominacion._(this.centavos, this.tipo);

  final int centavos;
  final TipoDenominacion tipo;

  static const List<Denominacion> billetes = [
    Denominacion._(100000, TipoDenominacion.billete),
    Denominacion._(50000, TipoDenominacion.billete),
    Denominacion._(20000, TipoDenominacion.billete),
    Denominacion._(10000, TipoDenominacion.billete),
    Denominacion._(5000, TipoDenominacion.billete),
    Denominacion._(2000, TipoDenominacion.billete),
  ];

  static const List<Denominacion> monedas = [
    Denominacion._(1000, TipoDenominacion.moneda),
    Denominacion._(500, TipoDenominacion.moneda),
    Denominacion._(200, TipoDenominacion.moneda),
    Denominacion._(100, TipoDenominacion.moneda),
    Denominacion._(50, TipoDenominacion.moneda),
  ];
}
