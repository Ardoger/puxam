import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ids_anuncios.dart';
import 'servicio_anuncios.dart';

class ServicioAnunciosAdmob implements ServicioAnuncios {
  bool _inicializado = false;

  @override
  Future<void> inicializar() async {
    await MobileAds.instance.initialize();
    _inicializado = true;
  }

  @override
  bool get puedeSolicitarAnuncios => _inicializado;

  @override
  Widget construirBanner(double anchoDisponible) =>
      _BannerAdmob(ancho: anchoDisponible);
}

class _BannerAdmob extends StatefulWidget {
  const _BannerAdmob({required this.ancho});

  final double ancho;

  @override
  State<_BannerAdmob> createState() => _BannerAdmobState();
}

class _BannerAdmobState extends State<_BannerAdmob> {
  BannerAd? _anuncio;
  bool _cargado = false;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final tamano =
        await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
      widget.ancho.truncate(),
    );
    if (!mounted || tamano == null) return;
    final anuncio = BannerAd(
      adUnitId: IdsAnuncios.banner,
      size: tamano,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _cargado = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          if (mounted) {
            setState(() {
              _anuncio = null;
              _cargado = false;
            });
          }
        },
      ),
    );
    _anuncio = anuncio;
    await anuncio.load();
  }

  @override
  void dispose() {
    _anuncio?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final anuncio = _anuncio;
    if (!_cargado || anuncio == null) {
      return const SizedBox(
        width: double.infinity,
        height: ServicioAnuncios.alturaReservada,
      );
    }
    return SizedBox(
      width: double.infinity,
      height: max(
        ServicioAnuncios.alturaReservada,
        anuncio.size.height.toDouble(),
      ),
      child: Center(
        child: SizedBox(
          width: anuncio.size.width.toDouble(),
          height: anuncio.size.height.toDouble(),
          child: AdWidget(ad: anuncio),
        ),
      ),
    );
  }
}
