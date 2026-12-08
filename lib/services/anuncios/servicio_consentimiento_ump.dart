import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'servicio_consentimiento.dart';

class ServicioConsentimientoUmp implements ServicioConsentimiento {
  bool _puedeSolicitar = false;
  bool _requiereOpciones = false;

  @override
  bool get puedeSolicitarAnuncios => _puedeSolicitar;

  @override
  bool get requiereOpcionesPrivacidad => _requiereOpciones;

  @override
  Future<void> solicitar() async {
    _puedeSolicitar = false;
    _requiereOpciones = false;
    await _actualizarInformacion();
    await _mostrarFormularioSiHaceFalta();
    await _leerEstado();
  }

  @override
  Future<void> mostrarOpcionesPrivacidad() async {
    await _esperarCallback(ConsentForm.showPrivacyOptionsForm);
    await _leerEstado();
  }

  Future<void> _actualizarInformacion() {
    final terminado = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      terminado.complete,
      (error) => terminado.completeError(
        StateError('Consentimiento: ${error.message}'),
      ),
    );
    return terminado.future;
  }

  Future<void> _mostrarFormularioSiHaceFalta() =>
      _esperarCallback(ConsentForm.loadAndShowConsentFormIfRequired);

  Future<void> _esperarCallback(
    void Function(OnConsentFormDismissedListener) iniciar,
  ) {
    final terminado = Completer<void>();
    iniciar((_) => terminado.complete());
    return terminado.future;
  }

  Future<void> _leerEstado() async {
    final informacion = ConsentInformation.instance;
    _puedeSolicitar = await informacion.canRequestAds();
    _requiereOpciones = await informacion.getPrivacyOptionsRequirementStatus() ==
        PrivacyOptionsRequirementStatus.required;
  }
}
