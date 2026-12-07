import 'package:flutter/material.dart';

import '../models/estado_diferencia.dart';
import '../theme/medidas.dart';
import '../theme/puxam_colores.dart';
import '../theme/tipografia.dart';
import '../utils/dinero.dart';

class BandaDiferencia extends StatelessWidget {
  const BandaDiferencia({
    super.key,
    required this.contadoCentavos,
    required this.manualCentavos,
    required this.diferenciaCentavos,
  });

  final int contadoCentavos;
  final int? manualCentavos;
  final int? diferenciaCentavos;

  @override
  Widget build(BuildContext context) {
    final colores = PuxamColores.de(context);
    final estado = EstadoDiferencia.desde(diferenciaCentavos);
    final fondo = switch (estado) {
      EstadoDiferencia.sinComparar => colores.superficie,
      EstadoDiferencia.cuadra => colores.okFondo,
      EstadoDiferencia.sobrante => colores.avisoFondo,
      EstadoDiferencia.faltante => colores.maloFondo,
    };
    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fondo,
          borderRadius: Radios.circularLg,
          border: Border.all(color: colores.borde),
        ),
        child: Padding(
          padding: const EdgeInsets.all(Espacios.lg),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: _contenido(colores, estado),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _contenido(PuxamColores colores, EstadoDiferencia estado) {
    if (estado == EstadoDiferencia.sinComparar) {
      return [
        Text(
          'Escribe el total manual para comparar',
          textAlign: TextAlign.center,
          style: Tipografia.estilo(
            EscalaTexto.base,
            peso: FontWeight.w600,
            color: colores.texto,
          ),
        ),
        const SizedBox(height: Espacios.xxs),
        Text(
          'Al escribirlo verás aquí si te falta, te sobra o cuadra exacto.',
          textAlign: TextAlign.center,
          style: Tipografia.estilo(EscalaTexto.sm, color: colores.tenue),
        ),
      ];
    }
    final diferencia = diferenciaCentavos!;
    final manual = manualCentavos ?? contadoCentavos - diferencia;
    final (etiqueta, color, importe, detalle) = switch (estado) {
      EstadoDiferencia.cuadra => (
          'Cuadra exacto',
          colores.ok,
          Dinero.formatear(0),
          'Contado ${Dinero.formatear(contadoCentavos)} = '
              'Manual ${Dinero.formatear(manual)}',
        ),
      EstadoDiferencia.sobrante => (
          'Sobrante',
          colores.aviso,
          '+${Dinero.formatear(diferencia)}',
          _contasteEsperabas(manual),
        ),
      _ => (
          'Faltante',
          colores.malo,
          '-${Dinero.formatear(diferencia.abs())}',
          _contasteEsperabas(manual),
        ),
    };
    return [
      Text(
        etiqueta,
        textAlign: TextAlign.center,
        style: Tipografia.estilo(
          EscalaTexto.sm,
          peso: FontWeight.w700,
          color: color,
        ).copyWith(letterSpacing: 1.5),
      ),
      const SizedBox(height: Espacios.xxs),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          importe,
          style: Tipografia.cifras(
            EscalaTexto.x4l,
            peso: FontWeight.w700,
            color: colores.texto,
          ),
        ),
      ),
      const SizedBox(height: Espacios.xxs),
      Text(
        detalle,
        textAlign: TextAlign.center,
        style: Tipografia.estilo(EscalaTexto.sm, color: colores.texto),
      ),
    ];
  }

  String _contasteEsperabas(int manual) =>
      'Contaste ${Dinero.formatear(contadoCentavos)} y esperabas '
      '${Dinero.formatear(manual)}';
}
