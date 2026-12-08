import 'dart:convert';

import 'estado_diferencia.dart';

class Conteo {
  static const int maxNota = 120;

  Conteo({
    this.id,
    required this.fecha,
    Map<int, int> billetes = const {},
    Map<int, int> monedas = const {},
    this.monedasPorDenominacion = false,
    this.monedasTotalCentavos = 0,
    this.totalManualCentavos,
    this.nota = '',
  })  : billetes = Map.unmodifiable(billetes),
        monedas = Map.unmodifiable(monedas),
        assert(nota.length <= maxNota);

  factory Conteo.vacio(DateTime fecha) => Conteo(fecha: fecha);

  factory Conteo.desdeMapa(Map<String, Object?> mapa) {
    return Conteo(
      id: mapa['id'] as int?,
      fecha: DateTime.fromMillisecondsSinceEpoch(mapa['fecha'] as int),
      billetes: _desdeJson(mapa['billetes'] as String),
      monedas: _desdeJson(mapa['monedas'] as String),
      monedasPorDenominacion: (mapa['monedas_por_denominacion'] as int) == 1,
      monedasTotalCentavos: mapa['monedas_total'] as int,
      totalManualCentavos: mapa['total_manual'] as int?,
      nota: mapa['nota'] as String,
    );
  }

  final int? id;
  final DateTime fecha;
  final Map<int, int> billetes;
  final Map<int, int> monedas;
  final bool monedasPorDenominacion;
  final int monedasTotalCentavos;
  final int? totalManualCentavos;
  final String nota;

  int get totalBilletes => _sumar(billetes);

  int get cantidadBilletes => _contar(billetes);

  int get cantidadMonedas => _contar(monedas);

  int get totalMonedas =>
      monedasPorDenominacion ? _sumar(monedas) : monedasTotalCentavos;

  int get totalContado => totalBilletes + totalMonedas;

  int? get diferenciaCentavos {
    final manual = totalManualCentavos;
    return manual == null ? null : totalContado - manual;
  }

  EstadoDiferencia get estado => EstadoDiferencia.desde(diferenciaCentavos);

  Conteo copiarCon({
    int? id,
    DateTime? fecha,
    Map<int, int>? billetes,
    Map<int, int>? monedas,
    bool? monedasPorDenominacion,
    int? monedasTotalCentavos,
    int? Function()? totalManualCentavos,
    String? nota,
  }) {
    return Conteo(
      id: id ?? this.id,
      fecha: fecha ?? this.fecha,
      billetes: billetes ?? this.billetes,
      monedas: monedas ?? this.monedas,
      monedasPorDenominacion:
          monedasPorDenominacion ?? this.monedasPorDenominacion,
      monedasTotalCentavos: monedasTotalCentavos ?? this.monedasTotalCentavos,
      totalManualCentavos: totalManualCentavos != null
          ? totalManualCentavos()
          : this.totalManualCentavos,
      nota: nota ?? this.nota,
    );
  }

  Map<String, Object?> aMapa() {
    return {
      'id': id,
      'fecha': fecha.millisecondsSinceEpoch,
      'billetes': _aJson(billetes),
      'monedas': _aJson(monedas),
      'monedas_por_denominacion': monedasPorDenominacion ? 1 : 0,
      'monedas_total': monedasTotalCentavos,
      'total_manual': totalManualCentavos,
      'nota': nota,
    };
  }

  static int _contar(Map<int, int> cantidades) =>
      cantidades.values.fold(0, (suma, cantidad) => suma + cantidad);

  static int _sumar(Map<int, int> cantidades) => cantidades.entries
      .fold(0, (suma, e) => suma + e.key * e.value);

  static String _aJson(Map<int, int> cantidades) => jsonEncode(
      cantidades.map((denominacion, cantidad) =>
          MapEntry(denominacion.toString(), cantidad)));

  static Map<int, int> _desdeJson(String json) {
    final datos = jsonDecode(json) as Map<String, dynamic>;
    return datos.map((denominacion, cantidad) =>
        MapEntry(int.parse(denominacion), cantidad as int));
  }
}
