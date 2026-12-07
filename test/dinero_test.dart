import 'package:flutter_test/flutter_test.dart';
import 'package:puxam/utils/dinero.dart';

void main() {
  group('formatear', () {
    test('agrupa millares y muestra dos decimales', () {
      expect(Dinero.formatear(103600), r'$1,036.00');
      expect(Dinero.formatear(510300), r'$5,103.00');
      expect(Dinero.formatear(0), r'$0.00');
      expect(Dinero.formatear(5), r'$0.05');
      expect(Dinero.formatear(123456789), r'$1,234,567.89');
    });

    test('puede omitir decimales', () {
      expect(Dinero.formatear(0, conDecimales: false), r'$0');
      expect(Dinero.formatear(200000, conDecimales: false), r'$2,000');
    });

    test('muestra el signo en negativos', () {
      expect(Dinero.formatear(-150), r'-$1.50');
    });

    test('formatea un solo centavo', () {
      expect(Dinero.formatear(1), r'$0.01');
      expect(Dinero.formatear(-1), r'-$0.01');
      expect(Dinero.formatear(99), r'$0.99');
    });

    test('agrupa en los limites de millares', () {
      expect(Dinero.formatear(999), r'$9.99');
      expect(Dinero.formatear(99900), r'$999.00');
      expect(Dinero.formatear(99999), r'$999.99');
      expect(Dinero.formatear(100000), r'$1,000.00');
      expect(Dinero.formatear(-100000), r'-$1,000.00');
    });

    test('omite decimales en negativos y con millares', () {
      expect(Dinero.formatear(-150, conDecimales: false), r'-$1');
      expect(Dinero.formatear(-99, conDecimales: false), r'-$0');
      expect(Dinero.formatear(100000, conDecimales: false), r'$1,000');
      expect(Dinero.formatear(-123456789, conDecimales: false), r'-$1,234,567');
    });
  });

  group('aCentavos', () {
    test('convierte texto a centavos sin errores de decimales', () {
      expect(Dinero.aCentavos('1036'), 103600);
      expect(Dinero.aCentavos('1036.5'), 103650);
      expect(Dinero.aCentavos('0.05'), 5);
      expect(Dinero.aCentavos('.5'), 50);
      expect(Dinero.aCentavos('5.'), 500);
      expect(Dinero.aCentavos(r'$1,036.00'), 103600);
    });

    test('ignora espacios internos, varios separadores y signos repetidos', () {
      expect(Dinero.aCentavos(' 1 036 . 50 '), 103650);
      expect(Dinero.aCentavos('1,234,567.89'), 123456789);
      expect(Dinero.aCentavos(r'$$1,036.00'), 103600);
      expect(Dinero.aCentavos(r'$ $ 1 , 0 3 6'), 103600);
    });

    test('devuelve nulo con entradas invalidas o vacias', () {
      expect(Dinero.aCentavos(''), isNull);
      expect(Dinero.aCentavos('.'), isNull);
      expect(Dinero.aCentavos('1.234'), isNull);
      expect(Dinero.aCentavos('abc'), isNull);
      expect(Dinero.aCentavos('1.2.3'), isNull);
    });
  });

  group('Dinero.formatearDenominacion', () {
    test('omite decimales en enteros y los muestra en fracciones', () {
      expect(Dinero.formatearDenominacion(2000), '\$20');
      expect(Dinero.formatearDenominacion(100000), '\$1,000');
      expect(Dinero.formatearDenominacion(50), '\$0.50');
    });
  });

  group('Dinero.aTextoEntrada', () {
    test('omite decimales cuando son cero', () {
      expect(Dinero.aTextoEntrada(0), '0');
      expect(Dinero.aTextoEntrada(100000), '1000');
    });

    test('usa dos decimales cuando hay fraccion', () {
      expect(Dinero.aTextoEntrada(151050), '1510.50');
      expect(Dinero.aTextoEntrada(50), '0.50');
      expect(Dinero.aTextoEntrada(999999999), '9999999.99');
    });
  });
}
