class FormatoFecha {
  FormatoFecha._();

  static const List<String> _dias = [
    'lun',
    'mar',
    'mié',
    'jue',
    'vie',
    'sáb',
    'dom',
  ];

  static const List<String> _meses = [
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

  static String corta(DateTime fecha) =>
      '${fecha.day}/${fecha.month}/${fecha.year}';

  static String formatear(DateTime fecha) {
    final dia = _dias[fecha.weekday - 1];
    final mes = _meses[fecha.month - 1];
    final hora12 = fecha.hour % 12 == 0 ? 12 : fecha.hour % 12;
    final hora = hora12.toString().padLeft(2, '0');
    final minutos = fecha.minute.toString().padLeft(2, '0');
    final periodo = fecha.hour < 12 ? 'a.m.' : 'p.m.';
    return '$dia ${fecha.day} de $mes - $hora:$minutos $periodo';
  }
}
