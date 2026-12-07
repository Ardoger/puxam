import 'package:flutter/material.dart';

import '../models/denominacion.dart';
import '../theme/medidas.dart';
import '../theme/puxam_colores.dart';
import '../theme/tipografia.dart';
import 'campo_captura.dart';
import 'fila_denominacion.dart';

class SeccionMonedas extends StatelessWidget {
  const SeccionMonedas({
    super.key,
    required this.porPieza,
    required this.onCambioModo,
    required this.onCerrarTeclado,
    required this.importeCentavos,
    required this.importeTotal,
    required this.totalEnFoco,
    required this.onTapTotal,
    required this.cantidades,
    required this.centavosEnFoco,
    required this.onTapDenominacion,
    required this.onCambioCantidad,
    required this.totalPiezas,
  });

  final bool porPieza;
  final ValueChanged<bool> onCambioModo;
  final VoidCallback onCerrarTeclado;
  final int importeCentavos;
  final String importeTotal;
  final bool totalEnFoco;
  final VoidCallback onTapTotal;
  final Map<int, int> cantidades;
  final int? centavosEnFoco;
  final ValueChanged<Denominacion> onTapDenominacion;
  final void Function(Denominacion denominacion, int cantidad)
      onCambioCantidad;
  final int totalPiezas;

  static const String leyendaTotal =
      'Sin activar: escribe un solo importe total de monedas.';
  static const String leyendaPorPieza =
      'Cuenta por pieza: \$10, \$5, \$2, \$1 y \$0.50. El total se suma solo.';
  static const String etiquetaCheck = 'Monedas por denominación';

  void _cambiarModo() {
    onCambioModo(!porPieza);
    onCerrarTeclado();
  }

  @override
  Widget build(BuildContext context) {
    final colores = PuxamColores.de(context);
    final estiloTenue = Tipografia.estilo(EscalaTexto.xs, color: colores.tenue);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: Espacios.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                container: true,
                checked: porPieza,
                label: etiquetaCheck,
                onTap: _cambiarModo,
                excludeSemantics: true,
                child: InkWell(
                  onTap: _cambiarModo,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: Toques.minimo),
                    child: Row(
                      children: [
                        Checkbox(
                          value: porPieza,
                          onChanged: (_) => _cambiarModo(),
                        ),
                        const SizedBox(width: Espacios.xs),
                        Expanded(
                          child: Text(
                            etiquetaCheck,
                            style: Tipografia.estilo(
                              EscalaTexto.sm,
                              peso: FontWeight.w700,
                              color: colores.texto,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: Espacios.xxl + Espacios.sm),
                child: Text(
                  porPieza ? leyendaPorPieza : leyendaTotal,
                  style: estiloTenue,
                ),
              ),
            ],
          ),
        ),
        if (porPieza)
          ..._filasPorPieza(colores, estiloTenue)
        else
          _filaTotal(colores, estiloTenue),
      ],
    );
  }

  Widget _filaTotal(PuxamColores colores, TextStyle estiloTenue) {
    return RenglonTabla(
      inicio: _tituloMonedas(colores),
      centro: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Importe total \$', style: estiloTenue),
          const SizedBox(width: Espacios.xs),
          SizedBox(
            width: 112,
            child: CampoCaptura(
              etiqueta: 'Importe total de monedas en pesos',
              valor: importeTotal,
              enFoco: totalEnFoco,
              onTap: onTapTotal,
              placeholder: '0.00',
            ),
          ),
        ],
      ),
      fin: ImporteRenglon(centavos: importeCentavos),
    );
  }

  List<Widget> _filasPorPieza(PuxamColores colores, TextStyle estiloTenue) {
    return [
      for (final moneda in Denominacion.monedas)
        FilaDenominacion(
          denominacion: moneda,
          cantidad: cantidades[moneda.centavos] ?? 0,
          enFoco: centavosEnFoco == moneda.centavos,
          onTapCampo: () => onTapDenominacion(moneda),
          onCambioCantidad: (cantidad) => onCambioCantidad(moneda, cantidad),
        ),
      RenglonTabla(
        inicio: _tituloMonedas(colores),
        centro: Text(
          '$totalPiezas ${totalPiezas == 1 ? 'moneda' : 'monedas'} en total',
          style: estiloTenue,
        ),
        fin: ImporteRenglon(centavos: importeCentavos),
      ),
    ];
  }

  Widget _tituloMonedas(PuxamColores colores) => Text(
        'Monedas',
        style: Tipografia.estilo(
          EscalaTexto.sm,
          peso: FontWeight.w700,
          color: colores.texto,
        ),
      );
}
