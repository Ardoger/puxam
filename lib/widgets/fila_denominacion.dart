import 'package:flutter/material.dart';

import '../models/denominacion.dart';
import '../theme/colores_fijos.dart';
import '../theme/medidas.dart';
import '../theme/puxam_colores.dart';
import '../theme/tipografia.dart';
import '../utils/dinero.dart';
import '../utils/reglas_conteo.dart';
import 'boton_accion.dart';
import 'campo_captura.dart';

abstract final class EtiquetasDenominacion {
  static String numero(Denominacion denominacion) =>
      Dinero.aTextoEntrada(denominacion.centavos);

  static String visible(Denominacion denominacion) =>
      Dinero.formatearDenominacion(denominacion.centavos);

  static String importe(int centavos) =>
      centavos == 0 ? '\$0' : Dinero.formatear(centavos);

  static String cantidad(Denominacion denominacion) {
    final texto = numero(denominacion);
    return denominacion.tipo == TipoDenominacion.billete
        ? 'Cantidad de billetes de $texto pesos'
        : 'Cantidad de monedas de $texto pesos';
  }

  static String agregar(Denominacion denominacion) {
    final texto = numero(denominacion);
    return denominacion.tipo == TipoDenominacion.billete
        ? 'Agregar un billete de $texto'
        : 'Agregar una moneda de $texto pesos';
  }

  static String quitar(Denominacion denominacion) {
    final texto = numero(denominacion);
    return denominacion.tipo == TipoDenominacion.billete
        ? 'Quitar un billete de $texto'
        : 'Quitar una moneda de $texto pesos';
  }
}

class RenglonTabla extends StatelessWidget {
  const RenglonTabla({
    super.key,
    required this.inicio,
    required this.centro,
    required this.fin,
  });

  final Widget inicio;
  final Widget centro;
  final Widget fin;

  static const double anchoInicio = 76;
  static const double anchoFin = 88;

  static const double anchoCentro = 196;
  static const double anchoMinimoEnLinea =
      anchoInicio + anchoFin + anchoCentro + 2 * Espacios.sm;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Espacios.smm),
      child: LayoutBuilder(
        builder: (context, restricciones) {
          if (restricciones.maxWidth >= anchoMinimoEnLinea) {
            return _enLinea();
          }
          return _apilado();
        },
      ),
    );
  }

  Widget _enLinea() {
    return Row(
      children: [
        SizedBox(
          width: anchoInicio,
          child: Align(alignment: Alignment.centerLeft, child: inicio),
        ),
        const SizedBox(width: Espacios.sm),
        Expanded(
          child: FittedBox(fit: BoxFit.scaleDown, child: centro),
        ),
        const SizedBox(width: Espacios.sm),
        SizedBox(
          width: anchoFin,
          child: Align(alignment: Alignment.centerRight, child: fin),
        ),
      ],
    );
  }

  Widget _apilado() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Align(alignment: Alignment.centerLeft, child: inicio),
            ),
            const SizedBox(width: Espacios.sm),
            Expanded(
              child: Align(alignment: Alignment.centerRight, child: fin),
            ),
          ],
        ),
        const SizedBox(height: Espacios.xs),
        FittedBox(fit: BoxFit.scaleDown, child: centro),
      ],
    );
  }
}

class ImporteRenglon extends StatelessWidget {
  const ImporteRenglon({super.key, required this.centavos});

  final int centavos;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        EtiquetasDenominacion.importe(centavos),
        style: Tipografia.cifras(
          EscalaTexto.base,
          color: PuxamColores.de(context).texto,
        ),
      ),
    );
  }
}

class FilaDenominacion extends StatelessWidget {
  const FilaDenominacion({
    super.key,
    required this.denominacion,
    required this.cantidad,
    required this.enFoco,
    required this.onTapCampo,
    required this.onCambioCantidad,
  });

  final Denominacion denominacion;
  final int cantidad;
  final bool enFoco;
  final VoidCallback onTapCampo;
  final ValueChanged<int> onCambioCantidad;

  void _cambiar(int delta) {
    final nueva = ReglasConteo.ajustarCantidad(cantidad + delta);
    if (nueva != cantidad) {
      onCambioCantidad(nueva);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colores = PuxamColores.de(context);
    final color = ColoresDenominacion.de(denominacion);
    return RenglonTabla(
      inicio: Row(
        children: [
          ExcludeSemantics(
            child: Container(
              width: 6,
              height: 32,
              decoration: BoxDecoration(
                color: color,
                borderRadius: Radios.circularCompleto,
              ),
            ),
          ),
          const SizedBox(width: Espacios.sm),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                EtiquetasDenominacion.visible(denominacion),
                style: Tipografia.cifras(
                  EscalaTexto.base,
                  peso: FontWeight.w700,
                  color: colores.texto,
                ),
              ),
            ),
          ),
        ],
      ),
      centro: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _BotonPaso(
            etiqueta: EtiquetasDenominacion.quitar(denominacion),
            simbolo: '−',
            fondo: colores.superficieAlterna,
            colorTexto: colores.texto,
            borde: BorderSide(color: colores.borde),
            onTap: () => _cambiar(-1),
          ),
          const SizedBox(width: Espacios.xs),
          SizedBox(
            width: 88,
            child: CampoCaptura(
              etiqueta: EtiquetasDenominacion.cantidad(denominacion),
              valor: cantidad == 0 ? '' : '$cantidad',
              enFoco: enFoco,
              onTap: onTapCampo,
            ),
          ),
          const SizedBox(width: Espacios.xs),
          _BotonPaso(
            etiqueta: EtiquetasDenominacion.agregar(denominacion),
            simbolo: '+',
            fondo: color,
            colorTexto: ColoresTeclado.texto,
            onTap: () => _cambiar(1),
          ),
        ],
      ),
      fin: ImporteRenglon(centavos: cantidad * denominacion.centavos),
    );
  }
}

class _BotonPaso extends StatelessWidget {
  const _BotonPaso({
    required this.etiqueta,
    required this.simbolo,
    required this.fondo,
    required this.colorTexto,
    required this.onTap,
    this.borde,
  });

  final String etiqueta;
  final String simbolo;
  final Color fondo;
  final Color colorTexto;
  final BorderSide? borde;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BotonAccion(
      etiqueta: etiqueta,
      color: fondo,
      alto: Toques.minimo,
      ancho: Toques.minimo,
      radio: Radios.circularMd,
      borde: borde,
      onTap: onTap,
      child: Text(
        simbolo,
        style: Tipografia.estilo(
          EscalaTexto.xl,
          peso: FontWeight.w700,
          color: colorTexto,
        ),
      ),
    );
  }
}
