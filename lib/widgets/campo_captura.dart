import 'package:flutter/material.dart';

import '../theme/medidas.dart';
import '../theme/puxam_colores.dart';
import '../theme/tipografia.dart';

class CampoCaptura extends StatelessWidget {
  const CampoCaptura({
    super.key,
    required this.etiqueta,
    required this.valor,
    required this.enFoco,
    required this.onTap,
    this.placeholder = '0',
    this.prefijo = '',
  });

  final String etiqueta;
  final String valor;
  final bool enFoco;
  final VoidCallback onTap;
  final String placeholder;
  final String prefijo;

  @override
  Widget build(BuildContext context) {
    final colores = PuxamColores.de(context);
    final vacio = valor.isEmpty;
    final texto = vacio ? placeholder : '$prefijo$valor';
    return Semantics(
      container: true,
      textField: true,
      readOnly: true,
      focused: enFoco,
      label: etiqueta,
      value: vacio ? '' : texto,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Material(
          color: enFoco ? colores.acentoSuave : colores.superficie,
          shape: RoundedRectangleBorder(
            borderRadius: Radios.circularMd,
            side: BorderSide(
              color: enFoco ? colores.acento : colores.borde,
              width: enFoco ? 2 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: Radios.circularMd,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: Toques.minimo),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Espacios.md,
                  vertical: Espacios.sm,
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    texto,
                    style: Tipografia.cifras(
                      EscalaTexto.lg,
                      color: vacio ? colores.tenue : colores.texto,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
