import 'package:puxam/services/anuncios/servicio_consentimiento.dart';

class FakeServicioConsentimiento implements ServicioConsentimiento {
  FakeServicioConsentimiento({
    this.permiso = true,
    this.requiereOpciones = false,
    this.falla = false,
    this.fallaOpciones = false,
  });

  final bool fallaOpciones;
  final bool permiso;
  final bool requiereOpciones;
  final bool falla;
  int solicitudes = 0;
  int opcionesMostradas = 0;
  bool _consultado = false;

  @override
  Future<void> solicitar() async {
    solicitudes++;
    if (falla) throw StateError('sin internet');
    _consultado = true;
  }

  @override
  bool get puedeSolicitarAnuncios => _consultado && permiso;

  @override
  bool get requiereOpcionesPrivacidad => _consultado && requiereOpciones;

  @override
  Future<void> mostrarOpcionesPrivacidad() async {
    opcionesMostradas++;
    if (fallaOpciones) throw StateError('formulario');
  }
}
