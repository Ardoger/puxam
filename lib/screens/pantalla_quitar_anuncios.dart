import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/monetizacion_estado.dart';
import '../theme/medidas.dart';
import '../theme/puxam_colores.dart';
import '../theme/tipografia.dart';
import '../widgets/aviso_mensaje.dart';
import '../widgets/boton_texto.dart';

class PantallaQuitarAnuncios extends StatefulWidget {
  const PantallaQuitarAnuncios({super.key});

  @override
  State<PantallaQuitarAnuncios> createState() => _PantallaQuitarAnunciosState();
}

class _PantallaQuitarAnunciosState extends State<PantallaQuitarAnuncios> {
  static const String _explicacion =
      'Es un pago único que quita los anuncios para siempre. Funciona sin internet y no necesitas una cuenta.';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final monetizacion = context.read<MonetizacionEstado?>();
      monetizacion?.limpiarMensaje();
      monetizacion?.consultarProducto();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colores = PuxamColores.de(context);
    final monetizacion = context.watch<MonetizacionEstado?>();
    return Scaffold(
      backgroundColor: colores.fondo,
      appBar: AppBar(
        backgroundColor: colores.fondo,
        foregroundColor: colores.texto,
        title: const Text('Puxam sin anuncios'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Espacios.lg),
          children: monetizacion == null
              ? const []
              : _contenido(context, colores, monetizacion),
        ),
      ),
    );
  }

  List<Widget> _contenido(
    BuildContext context,
    PuxamColores colores,
    MonetizacionEstado monetizacion,
  ) {
    final mensaje = monetizacion.mensaje;
    return [
      Text(
        monetizacion.esPremium ? 'Ya eres premium. Gracias.' : _explicacion,
        style: Tipografia.estilo(EscalaTexto.base, color: colores.texto),
      ),
      const SizedBox(height: Espacios.xl),
      if (mensaje != null) AvisoMensaje(texto: mensaje, exito: false),
      if (!monetizacion.esPremium) ...[
        _botonCompra(context, colores, monetizacion),
        const SizedBox(height: Espacios.md),
      ],
      BotonTexto(
        texto: 'Restaurar compra',
        color: colores.superficieAlterna,
        colorTexto: colores.texto,
        estilo: EscalaTexto.base,
        peso: FontWeight.w700,
        borde: BorderSide(color: colores.borde),
        onTap: monetizacion.restaurar,
      ),
    ];
  }

  Widget _botonCompra(
    BuildContext context,
    PuxamColores colores,
    MonetizacionEstado monetizacion,
  ) {
    final disponible = monetizacion.productoDisponible;
    return BotonTexto(
      texto: disponible ? 'Quitar anuncios' : 'Compra no disponible por ahora',
      color: disponible ? colores.acento : colores.tenue,
      colorTexto: Theme.of(context).colorScheme.onPrimary,
      estilo: EscalaTexto.base,
      peso: FontWeight.w700,
      onTap: disponible ? monetizacion.comprar : null,
    );
  }
}
