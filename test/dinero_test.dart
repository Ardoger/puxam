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

    test('devuelve nulo con entradas invalidas o vacias', () {
      expect(Dinero.aCentavos(''), isNull);
      expect(Dinero.aCentavos('.'), isNull);
      expect(Dinero.aCentavos('1.234'), isNull);
      expect(Dinero.aCentavos('abc'), isNull);
      expect(Dinero.aCentavos('1.2.3'), isNull);
    });
  });
}
