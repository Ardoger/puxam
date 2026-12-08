class Dinero {
  Dinero._();

  static final RegExp _entrada = RegExp(r'^\d*\.?\d{0,2}$');
  static final RegExp _millares = RegExp(r'\B(?=(\d{3})+(?!\d))');

  static String formatear(int centavos, {bool conDecimales = true}) {
    final negativo = centavos < 0;
    final absoluto = centavos.abs();
    final enteros = (absoluto ~/ 100).toString().replaceAll(_millares, ',');
    final decimales = (absoluto % 100).toString().padLeft(2, '0');
    final signo = negativo ? '-' : '';
    return conDecimales
        ? '$signo\$$enteros.$decimales'
        : '$signo\$$enteros';
  }

  static String formatearConSigno(int centavos) =>
      centavos < 0 ? formatear(centavos) : '+${formatear(centavos)}';

  static String formatearDenominacion(int centavos) =>
      formatear(centavos, conDecimales: centavos % 100 != 0);

  static int? aCentavos(String texto) {
    final limpio = texto.replaceAll(RegExp(r'[\s,$]'), '');
    if (limpio.isEmpty || limpio == '.' || !_entrada.hasMatch(limpio)) {
      return null;
    }
    final partes = limpio.split('.');
    final enteros = partes[0].isEmpty ? 0 : int.parse(partes[0]);
    final decimales = partes.length > 1 ? partes[1].padRight(2, '0') : '00';
    return enteros * 100 + int.parse(decimales);
  }

  static String aTextoEntrada(int centavos) {
    final enteros = centavos ~/ 100;
    final fraccion = centavos % 100;
    if (fraccion == 0) return '$enteros';
    return '$enteros.${fraccion.toString().padLeft(2, '0')}';
  }
}
