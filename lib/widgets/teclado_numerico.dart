import 'package:flutter/material.dart';

import '../theme/colores_fijos.dart';
import '../theme/medidas.dart';
import '../theme/tipografia.dart';
import '../utils/entrada_numerica.dart';

class TecladoNumerico extends StatelessWidget {
  const TecladoNumerico({
    super.key,
    required this.titulo,
    required this.valor,
    required this.entrada,
    required this.onCambio,
    required this.onListo,
  });

  final String titulo;
  final String valor;
  final EntradaNumerica entrada;
  final ValueChanged<String> onCambio;
  final VoidCallback onListo;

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

  void _presionar(String tecla) => onCambio(entrada.aplicar(valor, tecla));

  @override
  Widget build(BuildContext context) {
    final esImporte = entrada.permitePunto;
    return Semantics(
      container: true,
      label: 'Teclado numérico',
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
              ),
              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.all(1),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 1,
                  crossAxisSpacing: 1,
                  mainAxisExtent: 56,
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
                    onTap: () => _presionar(EntradaNumerica.teclaBorrarDigito),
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
                      onTap: () => _presionar(EntradaNumerica.teclaBorrarTodo),
                      child: const Text('X'),
                    ),
                ],
              ),
              if (esImporte)
                _BarraBorrarTodo(
                  onTap: () => _presionar(EntradaNumerica.teclaBorrarTodo),
                ),
            ],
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
  });

  final String titulo;
  final String valor;
  final VoidCallback onListo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Espacios.lg,
        vertical: Espacios.sm,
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
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          Semantics(
            button: true,
            label: 'Listo',
            excludeSemantics: true,
            onTap: onListo,
            child: Material(
              color: ColoresTeclado.texto.withValues(alpha: 0.2),
              borderRadius: Radios.circularMd,
              child: InkWell(
                key: const Key('teclado-listo'),
                borderRadius: Radios.circularMd,
                onTap: onListo,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: Toques.minimo,
                    minHeight: Toques.minimo,
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Espacios.md,
                      ),
                      child: Text(
                        'Listo',
                        style: Tipografia.estilo(
                          EscalaTexto.sm,
                          peso: FontWeight.w700,
                          color: ColoresTeclado.texto,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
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
    return Semantics(
      button: true,
      label: etiqueta,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: ColoresTeclado.tecla,
        child: InkWell(
          key: Key(clave),
          onTap: onTap,
          child: Center(
            child: DefaultTextStyle(
              style: Tipografia.cifras(
                EscalaTexto.x2l,
                peso: FontWeight.w700,
                color: ColoresTeclado.texto,
              ),
              child: IconTheme(
                data: const IconThemeData(color: ColoresTeclado.texto),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BarraBorrarTodo extends StatelessWidget {
  const _BarraBorrarTodo({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Borrar todo el campo (X)',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: ColoresTeclado.barra,
        child: InkWell(
          key: const Key('teclado-borrar-todo'),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Toques.minimo),
            child: Center(
              child: Text(
                'Borrar todo el campo (X)',
                style: Tipografia.estilo(
                  EscalaTexto.sm,
                  peso: FontWeight.w700,
                  color: ColoresTeclado.texto,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
