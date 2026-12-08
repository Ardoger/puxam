import 'dart:async';

import 'package:flutter/foundation.dart';

import '../repositories/premium_repository.dart';
import '../services/compras/servicio_compras.dart';

class MonetizacionEstado extends ChangeNotifier {
  MonetizacionEstado(this._repositorio, this._compras) {
    _suscripcion = _compras.resultados.listen(_alResultado);
  }

  static const String mensajeCancelado = 'La compra fue cancelada.';
  static const String mensajePendiente =
      'La compra está pendiente de confirmación.';
  static const String mensajeError =
      'No se pudo completar la compra: inténtalo de nuevo.';
  static const String mensajeErrorGuardar =
      'No se pudo guardar la compra en este dispositivo.';

  final PremiumRepository _repositorio;
  final ServicioCompras _compras;
  late final StreamSubscription<ResultadoCompra> _suscripcion;

  bool _liberado = false;
  bool _esPremium = false;
  bool _productoDisponible = false;
  String? _mensaje;

  bool get esPremium => _esPremium;
  bool get anunciosVisibles => !_esPremium;
  bool get productoDisponible => _productoDisponible;
  String? get mensaje => _mensaje;

  void refrescar() {
    if (!_liberado) notifyListeners();
  }

  Future<void> consultarProducto() async {
    var disponible = false;
    try {
      disponible = await _compras.productoDisponible();
    } catch (_) {}
    if (_liberado) return;
    _productoDisponible = disponible;
    notifyListeners();
  }

  Future<void> comprar() => _ejecutar(_compras.comprar);

  Future<void> restaurar() => _ejecutar(_compras.restaurar);

  Future<void> _ejecutar(Future<void> Function() accion) async {
    limpiarMensaje();
    try {
      await accion();
    } catch (_) {
      if (!_liberado) _publicarMensaje(mensajeError);
    }
  }

  Future<void> cargar() async {
    try {
      _esPremium = await _repositorio.leer();
    } catch (_) {
      _esPremium = false;
    }
    notifyListeners();
  }

  void limpiarMensaje() {
    if (_mensaje == null) return;
    _mensaje = null;
    notifyListeners();
  }

  Future<void> _alResultado(ResultadoCompra resultado) async {
    switch (resultado) {
      case ResultadoCompra.comprado:
      case ResultadoCompra.restaurado:
        await _activarPremium();
      case ResultadoCompra.cancelado:
        _publicarMensaje(mensajeCancelado);
      case ResultadoCompra.pendiente:
        _publicarMensaje(mensajePendiente);
      case ResultadoCompra.error:
        _publicarMensaje(mensajeError);
    }
  }

  Future<void> _activarPremium() async {
    try {
      await _repositorio.guardar(true);
      if (_liberado) return;
      _esPremium = true;
      _mensaje = null;
    } catch (_) {
      if (_liberado) return;
      _mensaje = mensajeErrorGuardar;
    }
    notifyListeners();
  }

  void _publicarMensaje(String mensaje) {
    _mensaje = mensaje;
    notifyListeners();
  }

  @override
  void dispose() {
    _liberado = true;
    _suscripcion.cancel();
    super.dispose();
  }
}
