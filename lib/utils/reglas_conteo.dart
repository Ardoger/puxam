class ReglasConteo {
  ReglasConteo._();

  static const int maxCantidadPorDenominacion = 100000;
  static const int maxImporteCentavos = 999999999;
  static const String mensajeGuardadoVacio =
      'Cuenta al menos un billete o escribe el total manual antes de guardar.';

  static int ajustarCantidad(int cantidad) =>
      _acotar(cantidad, maxCantidadPorDenominacion);

  static int ajustarImporte(int centavos) =>
      _acotar(centavos, maxImporteCentavos);

  static String? validarGuardado({
    required int totalContado,
    required int? totalManualCentavos,
  }) {
    if (totalContado == 0 && totalManualCentavos == null) {
      return mensajeGuardadoVacio;
    }
    return null;
  }

  static int _acotar(int valor, int maximo) {
    if (valor < 0) {
      return 0;
    }
    return valor > maximo ? maximo : valor;
  }
}
