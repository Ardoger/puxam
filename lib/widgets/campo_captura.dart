import 'package:flutter/material.dart';

import '../theme/medidas.dart';
import '../theme/puxam_colores.dart';
import '../theme/tipografia.dart';

class CampoCaptura extends StatefulWidget {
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
  State<CampoCaptura> createState() => _CampoCapturaState();
}

class _CampoCapturaState extends State<CampoCaptura> {
  @override
  void initState() {
    super.initState();
    if (widget.enFoco) _mostrar();
  }

  @override
  void didUpdateWidget(CampoCaptura anterior) {
    super.didUpdateWidget(anterior);
    if (widget.enFoco && !anterior.enFoco) _mostrar();
  }

  void _mostrar() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.enFoco) return;
      Scrollable.maybeOf(context)?.position.ensureVisible(
            context.findRenderObject()!,
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOut,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final enFoco = widget.enFoco;
    final onTap = widget.onTap;
    final colores = PuxamColores.de(context);
    final vacio = widget.valor.isEmpty;
    final texto =
        vacio ? widget.placeholder : '${widget.prefijo}${widget.valor}';
    return Semantics(
      container: true,
      textField: true,
      readOnly: true,
      focused: enFoco,
      label: widget.etiqueta,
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
