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
  });

  final String etiqueta;
  final Color color;
  final VoidCallback onTap;
  final Widget child;
  final String? clave;
  final double alto;
  final double ancho;
  final BorderRadius? radio;
  final BorderSide? borde;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: etiqueta,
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
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
