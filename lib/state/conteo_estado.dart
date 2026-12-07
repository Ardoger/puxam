import 'package:flutter/foundation.dart';

import '../models/conteo.dart';
import '../repositories/conteo_repository.dart';
import '../utils/entrada_numerica.dart';
import '../utils/reglas_conteo.dart';

enum TipoCampo { billete, moneda, monedasTotal, totalManual }

enum EstadoHistorial { cargando, listo, error }

enum TipoMensaje { exito, error }

class CampoFoco {
  const CampoFoco(this.tipo, [this.denominacion]);

  final TipoCampo tipo;
  final int? denominacion;

  @override
  bool operator ==(Object other) =>
      other is CampoFoco &&
      other.tipo == tipo &&
      other.denominacion == denominacion;

  @override
  int get hashCode => Object.hash(tipo, denominacion);
}

class ConteoEstado extends ChangeNotifier {
  ConteoEstado(this._repositorio, {DateTime Function()? reloj})
      : _reloj = reloj ?? DateTime.now;

  static const int maxHistorial = 50;
  static const String mensajeGuardado = 'Conteo guardado en el historial.';
  static const String mensajeErrorGuardar =
      'No se pudo guardar: inténtalo de nuevo.';
  static const String mensajeErrorHistorial = 'No se pudo cargar el historial.';
  static const String mensajeErrorEliminar = 'No se pudo eliminar ese conteo.';
  static const String mensajeCargado =
      'Conteo cargado. Puedes corregirlo y guardarlo de nuevo.';

  final ConteoRepository _repositorio;
  final DateTime Function() _reloj;

  CampoFoco? _foco;
  Map<int, int> _billetes = const {};
  Map<int, int> _monedas = const {};
  bool _monedasPorDenominacion = false;
  String _textoMonedasTotal = '';
  String _textoManual = '';
  String _nota = '';
  bool _guardando = false;
  String? _mensaje;
  TipoMensaje? _tipoMensaje;
  List<Conteo> _historial = const [];
  EstadoHistorial _estadoHistorial = EstadoHistorial.cargando;

  CampoFoco? get foco => _foco;
  Map<int, int> get billetes => _billetes;
  Map<int, int> get monedas => _monedas;
  bool get monedasPorDenominacion => _monedasPorDenominacion;
  String get textoMonedasTotal => _textoMonedasTotal;
  String get textoManual => _textoManual;
  String get nota => _nota;
  bool get guardando => _guardando;
  String? get mensaje => _mensaje;
  TipoMensaje? get tipoMensaje => _tipoMensaje;
  List<Conteo> get historial => _historial;
  EstadoHistorial get estadoHistorial => _estadoHistorial;
  bool get historialVacio =>
      _estadoHistorial == EstadoHistorial.listo && _historial.isEmpty;

  int cantidadBillete(int denominacion) => _billetes[denominacion] ?? 0;

  int cantidadMoneda(int denominacion) => _monedas[denominacion] ?? 0;

  int? get totalManualCentavos => _centavosDe(_textoManual);

  int get monedasTotalCentavos => _centavosDe(_textoMonedasTotal) ?? 0;

  Conteo get conteo => Conteo(
        fecha: _reloj(),
        billetes: _billetes,
        monedas: _monedas,
        monedasPorDenominacion: _monedasPorDenominacion,
        monedasTotalCentavos: monedasTotalCentavos,
        totalManualCentavos: totalManualCentavos,
        nota: _nota,
      );

  void enfocar(CampoFoco? campo) {
    if (_foco == campo) return;
    _foco = campo;
    notifyListeners();
  }

  void teclear(String tecla) {
    final campo = _foco;
    if (campo == null) return;
    final denominacion = campo.denominacion;
    switch (campo.tipo) {
      case TipoCampo.billete:
        _billetes = _conCantidad(
            _billetes, denominacion!, _teclearCantidad(_billetes[denominacion], tecla));
      case TipoCampo.moneda:
        _monedas = _conCantidad(
            _monedas, denominacion!, _teclearCantidad(_monedas[denominacion], tecla));
      case TipoCampo.monedasTotal:
        _textoMonedasTotal = _teclearImporte(_textoMonedasTotal, tecla);
      case TipoCampo.totalManual:
        _textoManual = _teclearImporte(_textoManual, tecla);
    }
    _editado();
  }

  void sumarBillete(int denominacion) =>
      _cambiarBillete(denominacion, cantidadBillete(denominacion) + 1);

  void restarBillete(int denominacion) =>
      _cambiarBillete(denominacion, cantidadBillete(denominacion) - 1);

  void sumarMoneda(int denominacion) =>
      _cambiarMoneda(denominacion, cantidadMoneda(denominacion) + 1);

  void restarMoneda(int denominacion) =>
      _cambiarMoneda(denominacion, cantidadMoneda(denominacion) - 1);

  void cambiarModoMonedas({required bool porDenominacion}) {
    if (_monedasPorDenominacion == porDenominacion) return;
    _monedasPorDenominacion = porDenominacion;
    _foco = null;
    _editado();
  }

  void cambiarNota(String texto) {
    _nota = texto.length > Conteo.maxNota
        ? texto.substring(0, Conteo.maxNota)
        : texto;
    _editado();
  }

  void limpiarTodo() {
    _billetes = const {};
    _monedas = const {};
    _monedasPorDenominacion = false;
    _textoMonedasTotal = '';
    _textoManual = '';
    _nota = '';
    _foco = null;
    _mensaje = null;
    _tipoMensaje = null;
    notifyListeners();
  }

  Future<void> guardar() async {
    if (_guardando) return;
    final aGuardar = conteo;
    final error = ReglasConteo.validarGuardado(
      totalContado: aGuardar.totalContado,
      totalManualCentavos: aGuardar.totalManualCentavos,
    );
    if (error != null) {
      _poner(error, TipoMensaje.error);
      notifyListeners();
      return;
    }
    _guardando = true;
    _mensaje = null;
    _tipoMensaje = null;
    notifyListeners();
    try {
      final guardado = await _repositorio.guardar(aGuardar);
      if (_estadoHistorial == EstadoHistorial.listo) {
        _historial = [guardado, ..._historial].take(maxHistorial).toList();
      }
      _poner(mensajeGuardado, TipoMensaje.exito);
    } catch (_) {
      _poner(mensajeErrorGuardar, TipoMensaje.error);
    }
    _guardando = false;
    notifyListeners();
  }

  Future<void> cargarHistorial() async {
    _estadoHistorial = EstadoHistorial.cargando;
    notifyListeners();
    try {
      final conteos = await _repositorio.listar();
      _historial = conteos.take(maxHistorial).toList();
      _estadoHistorial = EstadoHistorial.listo;
    } catch (_) {
      _estadoHistorial = EstadoHistorial.error;
    }
    notifyListeners();
  }

  void cargarDeNuevo(Conteo origen) {
    _billetes = _sinCeros(origen.billetes);
    _monedas = _sinCeros(origen.monedas);
    _monedasPorDenominacion = origen.monedasPorDenominacion;
    _textoMonedasTotal =
        origen.monedasTotalCentavos == 0 ? '' : _textoDe(origen.monedasTotalCentavos);
    final manual = origen.totalManualCentavos;
    _textoManual = manual == null ? '' : _textoDe(manual);
    _nota = origen.nota;
    _foco = null;
    _poner(mensajeCargado, TipoMensaje.exito);
    notifyListeners();
  }

  Future<void> eliminar(int id) async {
    try {
      await _repositorio.eliminar(id);
      _historial = _historial.where((c) => c.id != id).toList();
    } catch (_) {
      _poner(mensajeErrorEliminar, TipoMensaje.error);
    }
    notifyListeners();
  }

  void _cambiarBillete(int denominacion, int cantidad) {
    _billetes = _conCantidad(_billetes, denominacion, cantidad);
    _editado();
  }

  void _cambiarMoneda(int denominacion, int cantidad) {
    _monedas = _conCantidad(_monedas, denominacion, cantidad);
    _editado();
  }

  void _editado() {
    if (_tipoMensaje == TipoMensaje.exito) {
      _mensaje = null;
      _tipoMensaje = null;
    }
    notifyListeners();
  }

  void _poner(String texto, TipoMensaje tipo) {
    _mensaje = texto;
    _tipoMensaje = tipo;
  }

  static Map<int, int> _conCantidad(
      Map<int, int> origen, int denominacion, int cantidad) {
    final ajustada = ReglasConteo.ajustarCantidad(cantidad);
    final copia = Map<int, int>.of(origen);
    if (ajustada == 0) {
      copia.remove(denominacion);
    } else {
      copia[denominacion] = ajustada;
    }
    return Map.unmodifiable(copia);
  }

  static Map<int, int> _sinCeros(Map<int, int> origen) => Map.unmodifiable(
      Map.of(origen)..removeWhere((_, cantidad) => cantidad <= 0));

  static int _teclearCantidad(int? actual, String tecla) {
    final texto = actual == null || actual == 0 ? '' : '$actual';
    final nuevo = EntradaNumerica.cantidad.aplicar(texto, tecla);
    return EntradaNumerica.cantidadAEntero(nuevo);
  }

  static String _teclearImporte(String texto, String tecla) {
    final nuevo = EntradaNumerica.importe.aplicar(texto, tecla);
    final centavos = _centavosSinTope(nuevo);
    if (centavos != null && centavos > ReglasConteo.maxImporteCentavos) {
      return _textoDe(ReglasConteo.maxImporteCentavos);
    }
    return nuevo;
  }

  static int? _centavosDe(String texto) {
    final centavos = _centavosSinTope(texto);
    return centavos == null ? null : ReglasConteo.ajustarImporte(centavos);
  }

  static int? _centavosSinTope(String texto) {
    if (texto.isEmpty) return null;
    final punto = texto.indexOf('.');
    final enteros = int.parse(punto < 0 ? texto : texto.substring(0, punto));
    final decimales = punto < 0 ? '' : texto.substring(punto + 1);
    return enteros * 100 + int.parse(decimales.padRight(2, '0'));
  }

  static String _textoDe(int centavos) {
    final enteros = centavos ~/ 100;
    final fraccion = centavos % 100;
    if (fraccion == 0) return '$enteros';
    return '$enteros.${fraccion.toString().padLeft(2, '0')}';
  }
}
