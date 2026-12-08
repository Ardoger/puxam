import 'package:flutter/material.dart';

class BotonAccion extends StatelessWidget {
  const BotonAccion({
    super.key,
    required this.etiqueta,
    required this.color,
    required this.onTap,
    required this.child,
    this.clave,
    this.alto = 0,
    this.ancho = 0,
    this.radio,
    this.borde,
    this.expandido,
  });

  final String etiqueta;
  final Color color;
  final VoidCallback? onTap;
  final Widget child;
  final String? clave;
  final double alto;
  final double ancho;
  final BorderRadius? radio;
  final BorderSide? borde;
  final bool? expandido;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: etiqueta,
      enabled: onTap != null,
      expanded: expandido,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: color,
        shape: RoundedRectangleBorder(
          borderRadius: radio ?? BorderRadius.zero,
          side: borde ?? BorderSide.none,
        ),
        child: InkWell(
          key: clave == null ? null : Key(clave!),
          borderRadius: radio,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: alto, minWidth: ancho),
            child: Center(widthFactor: 1, child: child),
          ),
        ),
      ),
    );
  }
}
