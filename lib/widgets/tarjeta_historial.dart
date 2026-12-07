import 'package:flutter/material.dart';

import '../models/conteo.dart';
import '../models/estado_diferencia.dart';
import '../theme/medidas.dart';
import '../theme/puxam_colores.dart';
import '../theme/tipografia.dart';
import '../utils/dinero.dart';
import '../utils/formato_fecha.dart';
import '../utils/resumen_conteo.dart';
import 'boton_accion.dart';

class TarjetaHistorial extends StatelessWidget {
  const TarjetaHistorial({
    super.key,
    required this.conteo,
    required this.onCargar,
    required this.onEliminar,
  });

  final Conteo conteo;
  final VoidCallback onCargar;
  final VoidCallback onEliminar;

  @override
  Widget build(BuildContext context) {
    final colores = PuxamColores.de(context);
    final manual = conteo.totalManualCentavos;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colores.superficie,
        borderRadius: Radios.circularLg,
        border: Border.all(color: colores.borde),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Espacios.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _encabezado(colores)),
                _etiqueta(colores),
              ],
            ),
            const SizedBox(height: Espacios.sm),
            Row(
              children: [
                _columna(colores, 'Contado',
                    Dinero.formatear(conteo.totalContado)),
                _columna(colores, 'Manual',
                    manual == null ? '—' : Dinero.formatear(manual)),
                _columna(colores, 'Billetes', '${conteo.cantidadBilletes}'),
              ],
            ),
            const SizedBox(height: Espacios.sm),
            Text(
              ResumenConteo.de(conteo),
              style: Tipografia.estilo(EscalaTexto.xs, color: colores.tenue),
            ),
            const SizedBox(height: Espacios.md),
            Row(
              children: [
                _boton(
                  texto: 'Cargar de nuevo',
                  color: colores.superficieAlterna,
                  colorTexto: colores.texto,
                  borde: BorderSide(color: colores.borde),
                  onTap: onCargar,
                ),
                const SizedBox(width: Espacios.sm),
                _boton(
                  texto: 'Eliminar',
                  color: colores.maloFondo,
                  colorTexto: colores.malo,
                  onTap: onEliminar,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _encabezado(PuxamColores colores) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          FormatoFecha.formatear(conteo.fecha),
          style: Tipografia.estilo(
            EscalaTexto.sm,
            peso: FontWeight.w700,
            color: colores.texto,
          ),
        ),
        if (conteo.nota.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: Espacios.xxs),
            child: Text(
              conteo.nota,
              style: Tipografia.estilo(EscalaTexto.sm, color: colores.tenue),
            ),
          ),
      ],
    );
  }

  Widget _etiqueta(PuxamColores colores) {
    final diferencia = conteo.diferenciaCentavos ?? 0;
    final (texto, color, fondo) = switch (conteo.estado) {
      EstadoDiferencia.sinComparar => (null, colores.tenue, colores.superficie),
      EstadoDiferencia.cuadra => ('Cuadró', colores.ok, colores.okFondo),
      EstadoDiferencia.sobrante => (
          'Sobrante +${Dinero.formatear(diferencia)}',
          colores.aviso,
          colores.avisoFondo,
        ),
      EstadoDiferencia.faltante => (
          'Faltante -${Dinero.formatear(diferencia.abs())}',
          colores.malo,
          colores.maloFondo,
        ),
    };
    if (texto == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(left: Espacios.md),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fondo,
          borderRadius: Radios.circularCompleto,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Espacios.smm,
            vertical: Espacios.xxs,
          ),
          child: Text(
            texto,
            style: Tipografia.estilo(
              EscalaTexto.xs,
              peso: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ),
    );
  }

  Widget _columna(PuxamColores colores, String titulo, String valor) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: Tipografia.estilo(EscalaTexto.xs, color: colores.tenue),
          ),
          Text(
            valor,
            style: Tipografia.cifras(
              EscalaTexto.sm,
              peso: FontWeight.w700,
              color: colores.texto,
            ),
          ),
        ],
      ),
    );
  }

  Widget _boton({
    required String texto,
    required Color color,
    required Color colorTexto,
    required VoidCallback onTap,
    BorderSide? borde,
  }) {
    return BotonAccion(
      etiqueta: texto,
      color: color,
      alto: Toques.minimo,
      radio: Radios.circularSm,
      borde: borde,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Espacios.md),
        child: Text(
          texto,
          style: Tipografia.estilo(
            EscalaTexto.sm,
            peso: FontWeight.w600,
            color: colorTexto,
          ),
        ),
      ),
    );
  }
}
