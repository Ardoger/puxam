import 'package:flutter/foundation.dart';

class IdsAnuncios {
  const IdsAnuncios._();

  static const String bannerPrueba = 'ca-app-pub-3940256099942544/9214589741';
  static const String _bannerConfigurado =
      String.fromEnvironment('ADMOB_BANNER_ID');

  static String get banner =>
      bannerPara(release: kReleaseMode, configurado: _bannerConfigurado);

  static String bannerPara({
    required bool release,
    required String configurado,
  }) {
    if (release && configurado.isNotEmpty) return configurado;
    return bannerPrueba;
  }
}
