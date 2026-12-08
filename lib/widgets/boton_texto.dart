import 'package:flutter/material.dart';

import '../theme/medidas.dart';
import '../theme/tipografia.dart';
import 'boton_accion.dart';

class BotonTexto extends StatelessWidget {
  const BotonTexto({
    super.key,
    required this.texto,
    required this.color,
    required this.colorTexto,
    required this.estilo,
    required this.peso,
    required this.onTap,
    this.radio = Radios.circularMd,
    this.borde,
    this.relleno = EdgeInsets.zero,
    this.etiqueta,
    this.expandido,
  });

  final String texto;
  final Color color;
  final Color colorTexto;
  final EscalaTexto estilo;
  final FontWeight peso;
  final VoidCallback? onTap;
  final BorderRadius radio;
  final BorderSide? borde;
  final EdgeInsets relleno;
  final String? etiqueta;
  final bool? expandido;

  @override
  Widget build(BuildContext context) {
    return BotonAccion(
      etiqueta: etiqueta ?? texto,
      expandido: expandido,
      color: color,
      alto: Toques.minimo,
      radio: radio,
      borde: borde,
      onTap: onTap,
      child: Padding(
        padding: relleno,
        child: Text(
          texto,
          style: Tipografia.estilo(estilo, peso: peso, color: colorTexto),
        ),
      ),
    );
  }
}
