import 'package:flutter/widgets.dart';

abstract final class Espacios {
  static const double xxs = 4;
  static const double xs = 6;
  static const double sm = 8;
  static const double smm = 10;
  static const double md = 12;
  static const double mdl = 14;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
}

abstract final class Radios {
  static const double sm = 8;
  static const double md = 12;
  static const double base = 14;
  static const double lg = 16;
  static const double completo = 999;

  static const BorderRadius circularSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius circularMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius circularBase =
      BorderRadius.all(Radius.circular(base));
  static const BorderRadius circularLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius circularCompleto =
      BorderRadius.all(Radius.circular(completo));
}

abstract final class Toques {
  static const double minimo = 48;
  static const Size tamanoMinimo = Size(minimo, minimo);
}
