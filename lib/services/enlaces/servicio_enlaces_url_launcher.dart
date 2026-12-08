import 'package:url_launcher/url_launcher.dart';

import 'servicio_enlaces.dart';

class ServicioEnlacesUrlLauncher implements ServicioEnlaces {
  @override
  Future<bool> abrir(Uri url) async {
    try {
      return await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
