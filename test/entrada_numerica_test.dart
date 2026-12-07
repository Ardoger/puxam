import 'package:flutter_test/flutter_test.dart';
import 'package:puxam/utils/entrada_numerica.dart';

String teclear(EntradaNumerica regla, String teclas, [String inicial = '']) {
  var texto = inicial;
  for (final tecla in teclas.split('')) {
    texto = regla.aplicar(texto, tecla);
  }
  return texto;
}

void main() {
  const borrar = EntradaNumerica.teclaBorrarDigito;
  const borrarTodo = EntradaNumerica.teclaBorrarTodo;

  group('cantidad', () {
    const regla = EntradaNumerica.cantidad;

    test('agrega digitos', () {
      expect(teclear(regla, '123'), '123');
    });

    test('un cero inicial se reemplaza por el digito', () {
      expect(regla.aplicar('0', '5'), '5');
      expect(regla.aplicar('', '0'), '0');
      expect(regla.aplicar('0', '0'), '0');
      expect(teclear(regla, '0007'), '7');
    });

    test('maximo 6 digitos', () {
      expect(teclear(regla, '123456'), '123456');
      expect(teclear(regla, '1234567'), '123456');
      expect(regla.aplicar('999999', '1'), '999999');
    });

    test('ignora el punto', () {
      expect(regla.aplicar('', '.'), '');
      expect(regla.aplicar('12', '.'), '12');
    });

    test('borrar digito quita el ultimo', () {
      expect(regla.aplicar('123', borrar), '12');
      expect(regla.aplicar('1', borrar), '');
      expect(regla.aplicar('', borrar), '');
    });

    test('X borra todo', () {
      expect(regla.aplicar('12345', borrarTodo), '');
      expect(regla.aplicar('', borrarTodo), '');
    });

    test('teclas desconocidas se ignoran', () {
      expect(regla.aplicar('12', 'a'), '12');
      expect(regla.aplicar('12', ''), '12');
      expect(regla.aplicar('12', '12'), '12');
    });

    test('campo vacio equivale a 0', () {
      expect(EntradaNumerica.cantidadAEntero(''), 0);
      expect(EntradaNumerica.cantidadAEntero('0'), 0);
      expect(EntradaNumerica.cantidadAEntero('250'), 250);
    });
  });

  group('importe', () {
    const regla = EntradaNumerica.importe;

    test('agrega digitos y punto', () {
      expect(teclear(regla, '12.5'), '12.5');
    });

    test('punto sobre campo vacio produce 0.', () {
      expect(regla.aplicar('', '.'), '0.');
    });

    test('segundo punto se ignora', () {
      expect(regla.aplicar('1.5', '.'), '1.5');
      expect(regla.aplicar('0.', '.'), '0.');
      expect(regla.aplicar('12.', '.'), '12.');
    });

    test('maximo 2 decimales', () {
      expect(teclear(regla, '1.234'), '1.23');
      expect(regla.aplicar('0.99', '9'), '0.99');
    });

    test('maximo 12 caracteres en total', () {
      expect(teclear(regla, '1234567890123'), '123456789012');
      expect(teclear(regla, '1234567890.1'), '1234567890.1');
      expect(regla.aplicar('123456789012', '.'), '123456789012');
      expect(regla.aplicar('12345678901', '.'), '12345678901.');
      expect(regla.aplicar('123456789.12', '3'), '123456789.12');
      expect(regla.aplicar('1234567890.1', '2'), '1234567890.1');
      expect(regla.aplicar('123456789.1', '2'), '123456789.12');
    });

    test('un cero inicial se reemplaza por el digito', () {
      expect(regla.aplicar('0', '7'), '7');
      expect(regla.aplicar('0', '0'), '0');
      expect(teclear(regla, '05'), '5');
    });

    test('0. conserva el cero', () {
      expect(regla.aplicar('0.', '5'), '0.5');
      expect(teclear(regla, '0.05'), '0.05');
      expect(teclear(regla, '.5'), '0.5');
    });

    test('permite ceros tras el punto y enteros con cero', () {
      expect(teclear(regla, '10.00'), '10.00');
      expect(teclear(regla, '100'), '100');
    });

    test('borrar digito quita el ultimo', () {
      expect(regla.aplicar('12.5', borrar), '12.');
      expect(regla.aplicar('0.', borrar), '0');
      expect(regla.aplicar('7', borrar), '');
      expect(regla.aplicar('', borrar), '');
    });

    test('despues de borrar el punto se puede volver a escribir', () {
      expect(teclear(regla, '${borrar}.5', '12.'), '12.5');
    });

    test('X borra todo', () {
      expect(regla.aplicar('123.45', borrarTodo), '');
      expect(regla.aplicar('', borrarTodo), '');
    });

    test('teclas desconocidas se ignoran', () {
      expect(regla.aplicar('1.5', 'z'), '1.5');
      expect(regla.aplicar('1.5', ','), '1.5');
    });
  });
}
