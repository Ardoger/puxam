import 'package:flutter/material.dart';

import '../models/conteo.dart';
import '../state/conteo_estado.dart';
import '../theme/medidas.dart';
import '../theme/puxam_colores.dart';
import '../theme/tipografia.dart';
import 'tarjeta_historial.dart';

class HistorialConteos extends StatelessWidget {
  const HistorialConteos({
    super.key,
    required this.estado,
    required this.conteos,
    required this.onCargar,
    required this.onEliminar,
  });

  final EstadoHistorial estado;
  final List<Conteo> conteos;
  final ValueChanged<Conteo> onCargar;
  final ValueChanged<Conteo> onEliminar;

  @override
  Widget build(BuildContext context) {
    final colores = PuxamColores.de(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Seguimiento — conteos guardados',
          style: Tipografia.estilo(
            EscalaTexto.lg,
            peso: FontWeight.w700,
            color: colores.texto,
          ),
        ),
        const SizedBox(height: Espacios.md),
        ..._contenido(context, colores),
      ],
    );
  }

  List<Widget> _contenido(BuildContext context, PuxamColores colores) {
    switch (estado) {
      case EstadoHistorial.cargando:
        return [_texto('Cargando historial...', colores.tenue)];
      case EstadoHistorial.error:
        return [_texto('No se pudo cargar el historial.', colores.malo)];
      case EstadoHistorial.listo:
        if (conteos.isEmpty) return [_vacio(colores)];
        return [
          for (final conteo in conteos)
            Padding(
              padding: const EdgeInsets.only(bottom: Espacios.md),
              child: TarjetaHistorial(
                key: ValueKey(conteo.id),
                conteo: conteo,
                onCargar: () => onCargar(conteo),
                onEliminar: () => _confirmar(context, conteo),
              ),
            ),
        ];
    }
  }

  Widget _texto(String texto, Color color) {
    return Text(texto, style: Tipografia.estilo(EscalaTexto.sm, color: color));
  }

  Widget _vacio(PuxamColores colores) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colores.superficie,
        borderRadius: Radios.circularLg,
        border: Border.all(color: colores.borde),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Espacios.xl),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              Text(
                'Todavía no guardas ningún conteo',
                textAlign: TextAlign.center,
                style: Tipografia.estilo(
                  EscalaTexto.base,
                  peso: FontWeight.w600,
                  color: colores.texto,
                ),
              ),
              const SizedBox(height: Espacios.xxs),
              Text(
                'Cuenta tus billetes arriba y toca «Guardar conteo». Aquí '
                'quedará tu seguimiento con fecha, total manual y diferencia.',
                textAlign: TextAlign.center,
                style: Tipografia.estilo(EscalaTexto.sm, color: colores.tenue),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmar(BuildContext context, Conteo conteo) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Eliminar conteo'),
        content: const Text(
            '¿Seguro que quieres eliminar este conteo? No se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmado == true) onEliminar(conteo);
  }
}
