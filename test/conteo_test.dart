import 'package:flutter_test/flutter_test.dart';
import 'package:puxam/models/conteo.dart';
import 'package:puxam/models/estado_diferencia.dart';

void main() {
  final fecha = DateTime(2026, 12, 5, 2, 4);

  test('caso de referencia: billete de 1000 y monedas por denominacion cuadra',
      () {
    final conteo = Conteo(
      fecha: fecha,
      billetes: {100000: 1},
      monedasPorDenominacion: true,
      monedas: {1000: 2, 500: 1, 200: 3, 100: 4, 50: 2},
      totalManualCentavos: 103600,
    );

    expect(conteo.totalMonedas, 3600);
    expect(conteo.totalContado, 103600);
    expect(conteo.diferenciaCentavos, 0);
    expect(conteo.estado, EstadoDiferencia.cuadra);
  });

  test('conteo guardado de ejemplo: 31 billetes y 5103 pesos', () {
    final conteo = Conteo(
      fecha: fecha,
      billetes: {50000: 5, 20000: 5, 10000: 10, 5000: 10, 2000: 1},
      monedasPorDenominacion: true,
      monedas: {1000: 5, 500: 5, 200: 2, 100: 3, 50: 2},
      totalManualCentavos: 510300,
    );

    expect(conteo.cantidadBilletes, 31);
    expect(conteo.totalMonedas, 8300);
    expect(conteo.totalContado, 510300);
    expect(conteo.estado, EstadoDiferencia.cuadra);
  });

  test('monedas como importe total cuando no hay desglose', () {
    final conteo = Conteo(
      fecha: fecha,
      billetes: {20000: 1},
      monedas: {1000: 9},
      monedasTotalCentavos: 5000,
    );

    expect(conteo.totalMonedas, 5000);
    expect(conteo.totalContado, 25000);
  });

  test('sobrante, faltante y sin comparar', () {
    final base = Conteo(fecha: fecha, billetes: {10000: 2});

    expect(base.estado, EstadoDiferencia.sinComparar);
    expect(base.diferenciaCentavos, isNull);

    final sobrante = base.copiarCon(totalManualCentavos: () => 19900);
    expect(sobrante.diferenciaCentavos, 100);
    expect(sobrante.estado, EstadoDiferencia.sobrante);

    final faltante = base.copiarCon(totalManualCentavos: () => 20100);
    expect(faltante.diferenciaCentavos, -100);
    expect(faltante.estado, EstadoDiferencia.faltante);
  });

  test('copiarCon puede borrar el total manual', () {
    final conteo = Conteo(fecha: fecha, totalManualCentavos: 100);

    expect(conteo.copiarCon(totalManualCentavos: () => null).totalManualCentavos,
        isNull);
    expect(conteo.copiarCon(nota: 'x').totalManualCentavos, 100);
  });

  test('ida y vuelta por mapa conserva todos los datos', () {
    final conteo = Conteo(
      id: 7,
      fecha: fecha,
      billetes: {50000: 2},
      monedas: {50: 3},
      monedasPorDenominacion: true,
      monedasTotalCentavos: 10,
      totalManualCentavos: 123,
      nota: 'Antes de comer',
    );

    final copia = Conteo.desdeMapa(conteo.aMapa());

    expect(copia.id, 7);
    expect(copia.fecha, fecha);
    expect(copia.billetes, {50000: 2});
    expect(copia.monedas, {50: 3});
    expect(copia.monedasPorDenominacion, isTrue);
    expect(copia.monedasTotalCentavos, 10);
    expect(copia.totalManualCentavos, 123);
    expect(copia.nota, 'Antes de comer');
  });

  test('la nota acepta hasta 120 caracteres', () {
    expect(() => Conteo(fecha: fecha, nota: 'a' * Conteo.maxNota),
        returnsNormally);
    expect(() => Conteo(fecha: fecha, nota: 'a' * (Conteo.maxNota + 1)),
        throwsA(isA<AssertionError>()));
  });
}
