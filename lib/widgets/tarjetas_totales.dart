import 'package:flutter/material.dart';

import '../theme/medidas.dart';
import '../theme/puxam_colores.dart';
import '../theme/tipografia.dart';
import '../utils/dinero.dart';
import 'campo_captura.dart';

class _TarjetaTotal extends StatelessWidget {
  const _TarjetaTotal({
    required this.titulo,
    required this.colorTitulo,
    required this.cuerpo,
    required this.pie,
    this.colorBorde,
    this.anchoBorde = 1,
  });

  final String titulo;
  final Color colorTitulo;
  final Widget cuerpo;
  final String pie;
  final Color? colorBorde;
  final double anchoBorde;

  @override
  Widget build(BuildContext context) {
    final colores = PuxamColores.de(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colores.superficie,
        borderRadius: Radios.circularLg,
        border: Border.all(
          color: colorBorde ?? colores.borde,
          width: anchoBorde,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Espacios.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              titulo,
              style: Tipografia.estilo(
                EscalaTexto.xs,
                peso: FontWeight.w600,
                color: colorTitulo,
              ),
            ),
            const SizedBox(height: Espacios.xxs),
            cuerpo,
            const SizedBox(height: Espacios.xxs),
            Text(
              pie,
              style: Tipografia.estilo(EscalaTexto.xs, color: colores.tenue),
            ),
          ],
        ),
      ),
    );
  }
}

class TarjetaTotalContado extends StatelessWidget {
  const TarjetaTotalContado({
    super.key,
    required this.totalCentavos,
    required this.totalPiezas,
    required this.monedasCentavos,
  });

  final int totalCentavos;
  final int totalPiezas;
  final int monedasCentavos;

  static String detalle(int piezas, int monedasCentavos) {
    final billetes = '$piezas ${piezas == 1 ? 'billete' : 'billetes'}';
    if (monedasCentavos <= 0) return billetes;
    return '$billetes + ${Dinero.formatear(monedasCentavos)} en monedas';
  }

  @override
  Widget build(BuildContext context) {
    final colores = PuxamColores.de(context);
    return _TarjetaTotal(
      titulo: 'Total contado',
      colorTitulo: colores.tenue,
      cuerpo: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(
          Dinero.formatear(totalCentavos),
          style: Tipografia.cifras(
            EscalaTexto.x2l,
            peso: FontWeight.w700,
            color: colores.texto,
          ),
        ),
      ),
      pie: detalle(totalPiezas, monedasCentavos),
    );
  }
}

class TarjetaTotalManual extends StatelessWidget {
  const TarjetaTotalManual({
    super.key,
    required this.valor,
    required this.enFoco,
    required this.onTap,
  });

  final String valor;
  final bool enFoco;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colores = PuxamColores.de(context);
    return _TarjetaTotal(
      titulo: 'Total manual',
      colorTitulo: colores.acento,
      colorBorde: colores.acento,
      anchoBorde: 2,
      cuerpo: CampoCaptura(
        etiqueta: 'Total manual en pesos',
        valor: valor,
        enFoco: enFoco,
        onTap: onTap,
        placeholder: '0.00',
        prefijo: '\$',
      ),
      pie: 'Lo que debería haber, según tu registro',
    );
  }
}
