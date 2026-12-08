abstract class ServicioConsentimiento {
  Future<void> solicitar();

  bool get puedeSolicitarAnuncios;

  bool get requiereOpcionesPrivacidad;

  Future<void> mostrarOpcionesPrivacidad();
}
