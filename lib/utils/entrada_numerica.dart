class EntradaNumerica {
  const EntradaNumerica._({
    required this.maxCaracteres,
    required this.permitePunto,
    required this.maxDecimales,
  });

  static const String teclaBorrarDigito = '<';
  static const String teclaBorrarTodo = 'X';
  static const String teclaPunto = '.';

  static const EntradaNumerica cantidad = EntradaNumerica._(
    maxCaracteres: 6,
    permitePunto: false,
    maxDecimales: 0,
  );

  static const EntradaNumerica importe = EntradaNumerica._(
    maxCaracteres: 12,
    permitePunto: true,
    maxDecimales: 2,
  );

  final int maxCaracteres;
  final bool permitePunto;
  final int maxDecimales;

  String aplicar(String texto, String tecla) {
    if (tecla == teclaBorrarTodo) {
      return '';
    }
    if (tecla == teclaBorrarDigito) {
      return texto.isEmpty ? texto : texto.substring(0, texto.length - 1);
    }
    if (tecla == teclaPunto) {
      return _agregarPunto(texto);
    }
    if (tecla.length == 1 && tecla.codeUnitAt(0) >= 48 && tecla.codeUnitAt(0) <= 57) {
      return _agregarDigito(texto, tecla);
    }
    return texto;
  }

  String _agregarPunto(String texto) {
    if (!permitePunto || texto.contains('.')) {
      return texto;
    }
    final nuevo = texto.isEmpty ? '0.' : '$texto.';
    return nuevo.length > maxCaracteres ? texto : nuevo;
  }

  String _agregarDigito(String texto, String digito) {
    if (texto == '0') {
      return digito;
    }
    if (texto.length >= maxCaracteres) {
      return texto;
    }
    final punto = texto.indexOf('.');
    if (punto >= 0 && texto.length - punto - 1 >= maxDecimales) {
      return texto;
    }
    return '$texto$digito';
  }

  static int cantidadAEntero(String texto) =>
      texto.isEmpty ? 0 : int.parse(texto);
}
