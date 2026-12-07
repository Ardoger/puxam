import '../models/conteo.dart';
import '../models/denominacion.dart';
import 'dinero.dart';

class ResumenConteo {
  ResumenConteo._();

  static const String separador = ' - ';
  static const String sinBilletes = 'Sin billetes';

  static String de(Conteo conteo) {
    final partes = <String>[
      ..._piezas(conteo.billetes, Denominacion.billetes, pesos: false),
      if (conteo.monedasPorDenominacion)
        ..._piezas(conteo.monedas, Denominacion.monedas, pesos: true),
      if (conteo.totalMonedas > 0)
        'Monedas ${Dinero.formatear(conteo.totalMonedas)}',
    ];
    return partes.isEmpty ? sinBilletes : partes.join(separador);
  }

  static Iterable<String> _piezas(
    Map<int, int> cantidades,
    List<Denominacion> orden, {
    required bool pesos,
  }) sync* {
    for (final denominacion in orden) {
      final cantidad = cantidades[denominacion.centavos] ?? 0;
      if (cantidad <= 0) continue;
      final valor = pesos
          ? Dinero.formatearDenominacion(denominacion.centavos)
          : '${denominacion.centavos ~/ 100}';
      yield '${cantidad}x$valor';
    }
  }
}
