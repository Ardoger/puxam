import 'package:flutter/material.dart';

import '../theme/medidas.dart';
import '../theme/puxam_colores.dart';
import '../theme/tipografia.dart';

class AvisoMensaje extends StatelessWidget {
  const AvisoMensaje({super.key, required this.texto, required this.exito});

  final String texto;
  final bool exito;

  @override
  Widget build(BuildContext context) {
    final colores = PuxamColores.de(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: Espacios.md),
      child: Semantics(
        liveRegion: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: exito ? colores.okFondo : colores.maloFondo,
            borderRadius: Radios.circularMd,
            border: Border.all(color: exito ? colores.ok : colores.malo),
          ),
          child: Padding(
            padding: const EdgeInsets.all(Espacios.md),
            child: SizedBox(
              width: double.infinity,
              child: Text(
                texto,
                style: Tipografia.estilo(
                  EscalaTexto.sm,
                  peso: FontWeight.w600,
                  color: colores.texto,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
