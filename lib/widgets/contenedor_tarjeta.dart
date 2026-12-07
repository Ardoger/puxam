import 'package:flutter/material.dart';

import '../theme/medidas.dart';
import '../theme/puxam_colores.dart';

class ContenedorTarjeta extends StatelessWidget {
  const ContenedorTarjeta({
    super.key,
    required this.padding,
    required this.child,
  });

  final double padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colores = PuxamColores.de(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colores.superficie,
        borderRadius: Radios.circularLg,
        border: Border.all(color: colores.borde),
      ),
      child: Padding(padding: EdgeInsets.all(padding), child: child),
    );
  }
}
