import 'package:flutter/material.dart';

enum EscalaTexto {
  xs(12, 16),
  sm(14, 20),
  base(16, 24),
  lg(18, 28),
  xl(20, 28),
  x2l(24, 32),
  x3l(30, 36),
  x4l(36, 40),
  x5l(48, 52);

  const EscalaTexto(this.tamano, this.altoLinea);

  final double tamano;
  final double altoLinea;

  double get altura => altoLinea / tamano;
}

abstract final class Tipografia {
  static const String familiaMono = 'monospace';
  static const List<FontFeature> rasgosCifras = [FontFeature.tabularFigures()];

  static TextStyle estilo(EscalaTexto escala, {FontWeight? peso, Color? color}) {
    return TextStyle(
      fontSize: escala.tamano,
      height: escala.altura,
      fontWeight: peso,
      color: color,
    );
  }

  static TextStyle cifras(
    EscalaTexto escala, {
    FontWeight peso = FontWeight.w600,
    Color? color,
  }) {
    return estilo(escala, peso: peso, color: color).copyWith(
      fontFamily: familiaMono,
      fontFeatures: rasgosCifras,
    );
  }

  static TextTheme textTheme(Color texto) {
    return TextTheme(
      displayLarge: estilo(EscalaTexto.x5l, peso: FontWeight.w700),
      displayMedium: estilo(EscalaTexto.x4l, peso: FontWeight.w700),
      displaySmall: estilo(EscalaTexto.x3l, peso: FontWeight.w700),
      headlineLarge: estilo(EscalaTexto.x3l, peso: FontWeight.w700),
      headlineMedium: estilo(EscalaTexto.x2l, peso: FontWeight.w700),
      headlineSmall: estilo(EscalaTexto.xl, peso: FontWeight.w700),
      titleLarge: estilo(EscalaTexto.xl, peso: FontWeight.w600),
      titleMedium: estilo(EscalaTexto.lg, peso: FontWeight.w600),
      titleSmall: estilo(EscalaTexto.base, peso: FontWeight.w600),
      bodyLarge: estilo(EscalaTexto.base),
      bodyMedium: estilo(EscalaTexto.sm),
      bodySmall: estilo(EscalaTexto.xs),
      labelLarge: estilo(EscalaTexto.base, peso: FontWeight.w600),
      labelMedium: estilo(EscalaTexto.sm, peso: FontWeight.w600),
      labelSmall: estilo(EscalaTexto.xs, peso: FontWeight.w600),
    ).apply(bodyColor: texto, displayColor: texto);
  }
}
