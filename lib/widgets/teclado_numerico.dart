import 'package:flutter/material.dart';

import '../theme/colores_fijos.dart';
import '../theme/medidas.dart';
import '../theme/tipografia.dart';
import '../utils/entrada_numerica.dart';
import 'boton_accion.dart';

final TextStyle _estiloEtiqueta = Tipografia.estilo(
  EscalaTexto.sm,
  peso: FontWeight.w700,
  color: ColoresTeclado.texto,
);

class TecladoNumerico extends StatelessWidget {
  const TecladoNumerico({
    super.key,
    required this.titulo,
    required this.valor,
    required this.entrada,
    required this.onCambio,
    required this.onListo,
    this.alturaMaxima = double.infinity,
  });

  final String titulo;
  final String valor;
  final EntradaNumerica entrada;
  final ValueChanged<String> onCambio;
  final VoidCallback onListo;
  final double alturaMaxima;

  static const double _altoCompacto = 32;
  static const double _altoTeclaCompacta = 16;
  static const double _altoTeclaMaximo = 56;
  static const double _filasTeclas = 4;
  static const double _espaciadoTeclas = 1;
  static const double _margenGrid = 2 * _espaciadoTeclas;

  static const List<String> _digitos = [
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
  ];

  static double _alturaFija(double altoBoton, double margen, bool esImporte) =>
      altoBoton +
      2 * margen +
      _margenGrid +
      (_filasTeclas - 1) * _espaciadoTeclas +
      (esImporte ? altoBoton : 0);

  void _presionar(String tecla) => onCambio(entrada.aplicar(valor, tecla));

  @override
  Widget build(BuildContext context) {
    final esImporte = entrada.permitePunto;
    final alturaNormal =
        _alturaFija(Toques.minimo, Espacios.xxs, esImporte) +
            _filasTeclas * Toques.minimo;
    final compacto = alturaMaxima < alturaNormal;
    final altoBoton = compacto ? _altoCompacto : Toques.minimo;
    final margenEncabezado = compacto ? Espacios.xxs / 2 : Espacios.xxs;
    final fijo = _alturaFija(altoBoton, margenEncabezado, esImporte);
    final altoTecla = ((alturaMaxima - fijo) / _filasTeclas)
        .clamp(compacto ? _altoTeclaCompacta : Toques.minimo, _altoTeclaMaximo)
        .toDouble();
    return Semantics(
      container: true,
      label: 'Teclado numérico',
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: alturaMaxima),
        child: ClipRRect(
          borderRadius: Radios.circularLg,
          child: ColoredBox(
            color: ColoresTeclado.fondo,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Encabezado(
                  titulo: titulo,
                  valor: valor.isEmpty ? '0' : valor,
                  onListo: onListo,
                  altoBoton: altoBoton,
                  margenVertical: margenEncabezado,
                ),
                Flexible(
                  child: ColoredBox(
                    color: ColoresTeclado.barra,
                    child: GridView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(_espaciadoTeclas),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: _espaciadoTeclas,
                        crossAxisSpacing: _espaciadoTeclas,
                        mainAxisExtent: altoTecla,
                      ),
                      children: [
                        for (final d in _digitos)
                          _Tecla(
                            clave: 'tecla-$d',
                            etiqueta: 'Tecla $d',
                            onTap: () => _presionar(d),
                            child: Text(d),
                          ),
                        _Tecla(
                          clave: 'tecla-borrar',
                          etiqueta: 'Borrar dígito',
                          onTap: () =>
                              _presionar(EntradaNumerica.teclaBorrarDigito),
                          child: const Icon(Icons.backspace_outlined),
                        ),
                        _Tecla(
                          clave: 'tecla-0',
                          etiqueta: 'Tecla 0',
                          onTap: () => _presionar('0'),
                          child: const Text('0'),
                        ),
                        if (esImporte)
                          _Tecla(
                            clave: 'tecla-punto',
                            etiqueta: 'Punto decimal',
                            onTap: () => _presionar(EntradaNumerica.teclaPunto),
                            child: const Text('.'),
                          )
                        else
                          _Tecla(
                            clave: 'tecla-limpiar',
                            etiqueta: 'Borrar todo el campo',
                            onTap: () =>
                                _presionar(EntradaNumerica.teclaBorrarTodo),
                            child: const Text('X'),
                          ),
                      ],
                    ),
                  ),
                ),
                if (esImporte)
                  BotonAccion(
                    clave: 'teclado-borrar-todo',
                    etiqueta: 'Borrar todo el campo (X)',
                    color: ColoresTeclado.barra,
                    alto: altoBoton,
                    onTap: () => _presionar(EntradaNumerica.teclaBorrarTodo),
                    child: Text(
                      'Borrar todo el campo (X)',
                      style: _estiloEtiqueta,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado({
    required this.titulo,
    required this.valor,
    required this.onListo,
    required this.altoBoton,
    required this.margenVertical,
  });

  final String titulo;
  final String valor;
  final VoidCallback onListo;
  final double altoBoton;
  final double margenVertical;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Espacios.lg,
        vertical: margenVertical,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              container: true,
              label: titulo,
              value: valor,
              excludeSemantics: true,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '$titulo: '),
                    TextSpan(
                      text: valor,
                      style: Tipografia.cifras(
                        EscalaTexto.sm,
                        peso: FontWeight.w700,
                        color: ColoresTeclado.texto,
                      ),
                    ),
                  ],
                ),
                style: Tipografia.estilo(
                  EscalaTexto.sm,
                  peso: FontWeight.w600,
                  color: ColoresTeclado.texto,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          BotonAccion(
            clave: 'teclado-listo',
            etiqueta: 'Cerrar teclado',
            color: ColoresTeclado.texto.withValues(alpha: 0.2),
            alto: altoBoton,
            ancho: Toques.minimo,
            radio: Radios.circularMd,
            onTap: onListo,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Espacios.md),
              child: Text('Listo', style: _estiloEtiqueta),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tecla extends StatelessWidget {
  const _Tecla({
    required this.clave,
    required this.etiqueta,
    required this.onTap,
    required this.child,
  });

  final String clave;
  final String etiqueta;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BotonAccion(
      clave: clave,
      etiqueta: etiqueta,
      color: ColoresTeclado.tecla,
      onTap: onTap,
      child: DefaultTextStyle(
        style: Tipografia.cifras(
          EscalaTexto.x2l,
          peso: FontWeight.w700,
          color: ColoresTeclado.texto,
        ),
        child: IconTheme(
          data: const IconThemeData(color: ColoresTeclado.texto),
          child: FittedBox(fit: BoxFit.scaleDown, child: child),
        ),
      ),
    );
  }
}
