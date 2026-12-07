import 'package:flutter/material.dart';

import '../theme/medidas.dart';
import '../theme/puxam_colores.dart';
import '../theme/tipografia.dart';
import '../utils/dinero.dart';

class RenglonTotalContado extends StatelessWidget {
  const RenglonTotalContado({super.key, required this.totalCentavos});

  final int totalCentavos;

  @override
  Widget build(BuildContext context) {
    final colores = PuxamColores.de(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colores.texto, width: 2)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: Espacios.md),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                'Total contado',
                style: Tipografia.estilo(
                  EscalaTexto.sm,
                  peso: FontWeight.w700,
                  color: colores.texto,
                ),
              ),
            ),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  Dinero.formatear(totalCentavos),
                  style: Tipografia.cifras(
                    EscalaTexto.xl,
                    peso: FontWeight.w700,
                    color: colores.texto,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
