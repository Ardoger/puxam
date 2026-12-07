import 'package:flutter_test/flutter_test.dart';
import 'package:puxam/utils/reglas_conteo.dart';

void main() {
  group('constantes', () {
    test('topes', () {
      expect(ReglasConteo.maxCantidadPorDenominacion, 100000);
      expect(ReglasConteo.maxImporteCentavos, 999999999);
    });
  });

  group('ajustarCantidad', () {
    test('respeta valores dentro del tope', () {
      expect(ReglasConteo.ajustarCantidad(0), 0);
      expect(ReglasConteo.ajustarCantidad(99999), 99999);
      expect(ReglasConteo.ajustarCantidad(100000), 100000);
    });

    test('recorta al tope', () {
      expect(ReglasConteo.ajustarCantidad(100001), 100000);
      expect(ReglasConteo.ajustarCantidad(999999), 100000);
    });

    test('negativos pasan a cero', () {
      expect(ReglasConteo.ajustarCantidad(-1), 0);
    });
  });

  group('ajustarImporte', () {
    test('respeta valores dentro del tope', () {
      expect(ReglasConteo.ajustarImporte(0), 0);
      expect(ReglasConteo.ajustarImporte(999999998), 999999998);
      expect(ReglasConteo.ajustarImporte(999999999), 999999999);
    });

    test('recorta al tope', () {
      expect(ReglasConteo.ajustarImporte(1000000000), 999999999);
    });

    test('negativos pasan a cero', () {
      expect(ReglasConteo.ajustarImporte(-5), 0);
    });
  });

  group('validarGuardado', () {
    const mensaje =
        'Cuenta al menos un billete o escribe el total manual antes de guardar.';

    test('cero contado y sin total manual devuelve el mensaje', () {
      expect(
        ReglasConteo.validarGuardado(
            totalContado: 0, totalManualCentavos: null),
        mensaje,
      );
      expect(ReglasConteo.mensajeGuardadoVacio, mensaje);
    });

    test('total manual en cero es valido', () {
      expect(
        ReglasConteo.validarGuardado(totalContado: 0, totalManualCentavos: 0),
        isNull,
      );
    });

    test('total manual positivo es valido', () {
      expect(
        ReglasConteo.validarGuardado(
            totalContado: 0, totalManualCentavos: 500),
        isNull,
      );
    });

    test('contado positivo sin total manual es valido', () {
      expect(
        ReglasConteo.validarGuardado(
            totalContado: 100, totalManualCentavos: null),
        isNull,
      );
    });

    test('contado y manual presentes es valido', () {
      expect(
        ReglasConteo.validarGuardado(totalContado: 100, totalManualCentavos: 100),
        isNull,
      );
    });
  });
}
