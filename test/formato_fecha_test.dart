import 'package:flutter_test/flutter_test.dart';
import 'package:puxam/utils/formato_fecha.dart';

void main() {
  group('FormatoFecha.formatear', () {
    test('ejemplo de referencia', () {
      expect(
        FormatoFecha.formatear(DateTime(2026, 12, 5, 2, 4)),
        'sáb 5 de dic - 02:04 a.m.',
      );
    });

    test('medianoche es 12:00 a.m.', () {
      expect(
        FormatoFecha.formatear(DateTime(2026, 12, 5, 0, 0)),
        'sáb 5 de dic - 12:00 a.m.',
      );
    });

    test('mediodia es 12:00 p.m.', () {
      expect(
        FormatoFecha.formatear(DateTime(2026, 12, 5, 12, 0)),
        'sáb 5 de dic - 12:00 p.m.',
      );
    });

    test('1 p.m.', () {
      expect(
        FormatoFecha.formatear(DateTime(2026, 12, 5, 13, 0)),
        'sáb 5 de dic - 01:00 p.m.',
      );
    });

    test('11:59 p.m.', () {
      expect(
        FormatoFecha.formatear(DateTime(2026, 12, 5, 23, 59)),
        'sáb 5 de dic - 11:59 p.m.',
      );
    });

    test('11:59 a.m.', () {
      expect(
        FormatoFecha.formatear(DateTime(2026, 12, 5, 11, 59)),
        'sáb 5 de dic - 11:59 a.m.',
      );
    });

    test('cada dia de la semana', () {
      const esperados = ['lun', 'mar', 'mié', 'jue', 'vie', 'sáb', 'dom'];
      for (var i = 0; i < 7; i++) {
        final fecha = DateTime(2026, 12, 7 + i, 10, 30);
        expect(
          FormatoFecha.formatear(fecha),
          '${esperados[i]} ${7 + i} de dic - 10:30 a.m.',
        );
      }
    });

    test('cada mes', () {
      const esperados = [
        'ene',
        'feb',
        'mar',
        'abr',
        'may',
        'jun',
        'jul',
        'ago',
        'sep',
        'oct',
        'nov',
        'dic',
      ];
      for (var i = 0; i < 12; i++) {
        final texto = FormatoFecha.formatear(DateTime(2026, i + 1, 15, 8, 5));
        expect(texto.contains(' 15 de ${esperados[i]} - 08:05 a.m.'), isTrue);
      }
    });

    test('dia de un digito y de dos', () {
      expect(
        FormatoFecha.formatear(DateTime(2026, 3, 3, 9, 7)),
        'mar 3 de mar - 09:07 a.m.',
      );
      expect(
        FormatoFecha.formatear(DateTime(2026, 3, 25, 9, 7)),
        'mié 25 de mar - 09:07 a.m.',
      );
    });
  });
}
