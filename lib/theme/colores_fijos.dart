import 'package:flutter/material.dart';

import '../models/denominacion.dart';

abstract final class ColoresTeclado {
  static const Color fondo = Color(0xFF1D4ED8);
  static const Color tecla = Color(0xFF2563EB);
  static const Color barra = Color(0xFF1E40AF);
  static const Color texto = Color(0xFFFFFFFF);
}

abstract final class ColoresDenominacion {
  static const Map<int, Color> _porCentavos = {
    100000: Color(0xFF6D28D9),
    50000: Color(0xFF2563EB),
    20000: Color(0xFF16A34A),
    10000: Color(0xFFE11D48),
    5000: Color(0xFFD97706),
    2000: Color(0xFF0284C7),
    1000: Color(0xFF92400E),
    500: Color(0xFF57534E),
    200: Color(0xFFA16207),
    100: Color(0xFF78716C),
    50: Color(0xFFB45309),
  };

  static Color de(Denominacion denominacion) =>
      porCentavos(denominacion.centavos);

  static Color porCentavos(int centavos) {
    final color = _porCentavos[centavos];
    if (color == null) {
      throw ArgumentError.value(centavos, 'centavos', 'sin color asignado');
    }
    return color;
  }
}
