import 'package:flutter_test/flutter_test.dart';
import 'package:puxam/models/conteo.dart';
import 'package:puxam/utils/resumen_conteo.dart';

void main() {
  final fecha = DateTime(2026, 12, 5, 2, 4);

  test('sin nada devuelve Sin billetes', () {
    expect(ResumenConteo.de(Conteo(fecha: fecha)), 'Sin billetes');
  });

  test('lista billetes de mayor a menor y monedas con importe', () {
    final conteo = Conteo(
      fecha: fecha,
      billetes: {20000: 5, 50000: 5},
      monedasTotalCentavos: 8300,
    );
    expect(ResumenConteo.de(conteo), r'5x500 - 5x200 - Monedas $83.00');
  });

  test('monedas por denominacion muestra piezas y suma', () {
    final conteo = Conteo(
      fecha: fecha,
      billetes: {2000: 1},
      monedas: {1000: 2, 50: 1},
      monedasPorDenominacion: true,
    );
    expect(
      ResumenConteo.de(conteo),
      r'1x20 - 2x$10 - 1x$0.50 - Monedas $20.50',
    );
  });

  test('solo monedas no dice Sin billetes', () {
    final conteo = Conteo(fecha: fecha, monedasTotalCentavos: 150);
    expect(ResumenConteo.de(conteo), r'Monedas $1.50');
  });
}
