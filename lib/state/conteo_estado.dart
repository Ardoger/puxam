import 'package:flutter/foundation.dart';

import '../models/conteo.dart';
import '../repositories/conteo_repository.dart';
import '../utils/dinero.dart';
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

  String get textoFoco {
    final campo = _foco;
    if (campo == null) return '';
    return switch (campo.tipo) {
      TipoCampo.billete => _textoCantidad(_billetes[campo.denominacion]),
      TipoCampo.moneda => _textoCantidad(_monedas[campo.denominacion]),
      TipoCampo.monedasTotal => _textoMonedasTotal,
      TipoCampo.totalManual => _textoManual,
    };
  }

  EntradaNumerica get entradaFoco {
    final tipo = _foco?.tipo;
    return tipo == TipoCampo.monedasTotal || tipo == TipoCampo.totalManual
        ? EntradaNumerica.importe
        : EntradaNumerica.cantidad;
  }

  void teclear(String tecla) =>
      escribirFoco(entradaFoco.aplicar(textoFoco, tecla));

  void escribirFoco(String texto) {
    final campo = _foco;
    if (campo == null) return;
    final denominacion = campo.denominacion;
    switch (campo.tipo) {
      case TipoCampo.billete:
        _billetes = _conCantidad(
            _billetes, denominacion!, EntradaNumerica.cantidadAEntero(texto));
      case TipoCampo.moneda:
        _monedas = _conCantidad(
            _monedas, denominacion!, EntradaNumerica.cantidadAEntero(texto));
      case TipoCampo.monedasTotal:
        _textoMonedasTotal = _limitarImporte(texto);
      case TipoCampo.totalManual:
        _textoManual = _limitarImporte(texto);
    }
    _editado();
  }

  void fijarBillete(int denominacion, int cantidad) =>
      _cambiarBillete(denominacion, cantidad);

  void fijarMoneda(int denominacion, int cantidad) =>
      _cambiarMoneda(denominacion, cantidad);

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
    final porDenominacion = origen.monedasPorDenominacion;
    _billetes = _sinCeros(origen.billetes);
    _monedas = porDenominacion ? _sinCeros(origen.monedas) : const {};
    _monedasPorDenominacion = porDenominacion;
    _textoMonedasTotal = porDenominacion || origen.monedasTotalCentavos == 0
        ? ''
        : Dinero.aTextoEntrada(origen.monedasTotalCentavos);
    final manual = origen.totalManualCentavos;
    _textoManual = manual == null ? '' : Dinero.aTextoEntrada(manual);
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

  static String _textoCantidad(int? cantidad) =>
      cantidad == null || cantidad == 0 ? '' : '$cantidad';

  static String _limitarImporte(String texto) {
    final centavos = Dinero.aCentavos(texto);
    if (centavos != null && centavos > ReglasConteo.maxImporteCentavos) {
      return Dinero.aTextoEntrada(ReglasConteo.maxImporteCentavos);
    }
    return texto;
  }

  static int? _centavosDe(String texto) {
    final centavos = Dinero.aCentavos(texto);
    return centavos == null ? null : ReglasConteo.ajustarImporte(centavos);
  }
}
