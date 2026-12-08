import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puxam/models/denominacion.dart';
import 'package:puxam/theme/colores_fijos.dart';
import 'package:puxam/theme/puxam_colores.dart';
import 'package:puxam/theme/puxam_tema.dart';

const double _minimo = 4.5;

double _razon(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final claro = la > lb ? la : lb;
  final oscuro = la > lb ? lb : la;
  return (claro + 0.05) / (oscuro + 0.05);
}

String _hex(Color c) =>
    c.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();

List<(String, Color, Color)> _pares(ThemeData tema) {
  final c = tema.extension<PuxamColores>()!;
  final esquema = tema.colorScheme;
  return [
    ('texto sobre superficie', c.texto, c.superficie),
    ('texto sobre fondo', c.texto, c.fondo),
    ('texto sobre superficie alterna', c.texto, c.superficieAlterna),
    ('tenue sobre superficie', c.tenue, c.superficie),
    ('ok sobre su fondo', c.ok, c.okFondo),
    ('malo sobre su fondo', c.malo, c.maloFondo),
    ('aviso sobre su fondo', c.aviso, c.avisoFondo),
    ('acento sobre superficie', c.acento, c.superficie),
    ('texto de boton principal sobre acento', esquema.onPrimary, c.acento),
    (
      'texto de boton de ayuda sobre acento oscuro',
      esquema.onSecondary,
      c.acentoOscuro
    ),
    ('texto de boton principal deshabilitado', esquema.onPrimary, c.tenue),
    ('blanco sobre tecla', ColoresTeclado.texto, ColoresTeclado.tecla),
    (
      'blanco sobre fondo de teclado',
      ColoresTeclado.texto,
      ColoresTeclado.fondo
    ),
    (
      'blanco sobre barra de teclado',
      ColoresTeclado.texto,
      ColoresTeclado.barra
    ),
    for (final d in [...Denominacion.billetes, ...Denominacion.monedas])
      (
        'blanco sobre boton mas de ${d.centavos}',
        ColoresTeclado.texto,
        ColoresDenominacion.de(d)
      ),
  ];
}

void main() {
  final temas = {'claro': PuxamTema.claro, 'oscuro': PuxamTema.oscuro};
  for (final entrada in temas.entries) {
    test('contraste WCAG minimo 4.5 en tema ${entrada.key}', () {
      final fallos = <String>[];
      for (final (nombre, texto, fondo) in _pares(entrada.value)) {
        final razon = _razon(texto, fondo);
        if (razon < _minimo) {
          fallos.add(
              '$nombre ${_hex(texto)}/${_hex(fondo)} = ${razon.toStringAsFixed(2)}');
        }
      }
      expect(fallos, isEmpty);
    });
  }

  test('la razon de contraste coincide con el valor de referencia WCAG', () {
    expect(_razon(Colors.black, Colors.white), closeTo(21, 0.001));
    expect(_razon(Colors.white, Colors.white), closeTo(1, 0.001));
  });
}
