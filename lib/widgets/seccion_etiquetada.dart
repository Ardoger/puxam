import 'package:flutter/material.dart';

class SeccionEtiquetada extends StatelessWidget {
  const SeccionEtiquetada({
    super.key,
    required this.etiqueta,
    required this.child,
  });

  final String etiqueta;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: etiqueta,
      child: child,
    );
  }
}
