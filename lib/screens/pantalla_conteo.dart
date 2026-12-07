import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/conteo.dart';
import '../models/denominacion.dart';
import '../repositories/conteo_repository.dart';
import '../state/conteo_estado.dart';
import '../theme/colores_fijos.dart';
import '../theme/medidas.dart';
import '../theme/puxam_colores.dart';
import '../theme/tipografia.dart';
import '../utils/dinero.dart';
import '../widgets/banda_diferencia.dart';
import '../widgets/boton_accion.dart';
import '../widgets/campo_nota.dart';
import '../widgets/fila_denominacion.dart';
import '../widgets/historial_conteos.dart';
import '../widgets/renglon_total_contado.dart';
import '../widgets/seccion_monedas.dart';
import '../widgets/tarjetas_totales.dart';
import '../widgets/teclado_numerico.dart';

class PantallaConteo extends StatelessWidget {
  const PantallaConteo({super.key, required this.repositorio});

  final ConteoRepository repositorio;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ConteoEstado(repositorio)..cargarHistorial(),
      child: const _VistaConteo(),
    );
  }
}

class _VistaConteo extends StatefulWidget {
  const _VistaConteo();

  @override
  State<_VistaConteo> createState() => _VistaConteoState();
}

class _VistaConteoState extends State<_VistaConteo> {
  static const List<String> _pasosAyuda = [
    '1. Toca una cantidad y usa el teclado azul de la app (o los botones − y +) para poner cuántos billetes tienes de cada denominación.',
    '2. En Monedas escribe directo el importe total, o activa Monedas por denominación para contar por pieza las de \$10, \$5, \$2, \$1 y \$0.50 con importe automático.',
    '3. Escribe el Total manual: lo que debería haber según tu registro. La diferencia se calcula sola.',
    '4. Guarda el conteo para llevar tu seguimiento en el historial.',
  ];

  final ScrollController _scroll = ScrollController();
  bool _ayudaVisible = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _cargarDeNuevo(ConteoEstado estado, Conteo conteo) {
    estado.cargarDeNuevo(conteo);
    if (_scroll.hasClients) {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  String _tituloTeclado(CampoFoco campo) {
    final centavos = campo.denominacion ?? 0;
    final valor = Dinero.formatearDenominacion(centavos);
    return switch (campo.tipo) {
      TipoCampo.billete => 'Billetes de $valor',
      TipoCampo.moneda => 'Monedas de $valor',
      TipoCampo.monedasTotal => 'Importe total de monedas',
      TipoCampo.totalManual => 'Total manual',
    };
  }

  @override
  Widget build(BuildContext context) {
    final estado = context.watch<ConteoEstado>();
    final colores = PuxamColores.de(context);
    final foco = estado.foco;
    return Scaffold(
      backgroundColor: colores.fondo,
      body: SafeArea(
        child: Column(
          children: [
            const _EspacioBanner(),
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.all(Espacios.lg),
                children: [
                  _encabezadoLista(colores),
                  if (_ayudaVisible) _ayuda(colores),
                  ..._billetes(estado),
                  const SizedBox(height: Espacios.sm),
                  _monedas(estado),
                  RenglonTotalContado(totalCentavos: estado.conteo.totalContado),
                  const SizedBox(height: Espacios.lg),
                  _tarjetas(estado),
                  const SizedBox(height: Espacios.md),
                  _banda(estado),
                  const SizedBox(height: Espacios.lg),
                  CampoNota(
                    valor: estado.nota,
                    onCambio: estado.cambiarNota,
                    onFoco: () => estado.enfocar(null),
                  ),
                  const SizedBox(height: Espacios.md),
                  _mensaje(estado, colores),
                  _botones(estado, colores),
                  const SizedBox(height: Espacios.xxl),
                  HistorialConteos(
                    estado: estado.estadoHistorial,
                    conteos: estado.historial,
                    onCargar: (conteo) => _cargarDeNuevo(estado, conteo),
                    onEliminar: (conteo) => estado.eliminar(conteo.id!),
                  ),
                  const SizedBox(height: Espacios.lg),
                ],
              ),
            ),
            if (foco != null)
              Padding(
                padding: const EdgeInsets.all(Espacios.sm),
                child: TecladoNumerico(
                  titulo: _tituloTeclado(foco),
                  valor: estado.textoFoco,
                  entrada: estado.entradaFoco,
                  onCambio: estado.escribirFoco,
                  onListo: () => estado.enfocar(null),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _encabezadoLista(PuxamColores colores) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Pesos — conteo',
            style: Tipografia.estilo(
              EscalaTexto.lg,
              peso: FontWeight.w700,
              color: colores.texto,
            ),
          ),
        ),
        _botonTexto(
          texto: _ayudaVisible ? 'Ocultar ayuda' : 'Mostrar ayuda',
          color: colores.acentoOscuro,
          colorTexto: ColoresTeclado.texto,
          estilo: EscalaTexto.sm,
          peso: FontWeight.w600,
          onTap: () => setState(() => _ayudaVisible = !_ayudaVisible),
          relleno: const EdgeInsets.symmetric(horizontal: Espacios.md),
        ),
      ],
    );
  }

  Widget _botonTexto({
    required String texto,
    required Color color,
    required Color colorTexto,
    required EscalaTexto estilo,
    required FontWeight peso,
    required VoidCallback onTap,
    BorderSide? borde,
    EdgeInsets relleno = EdgeInsets.zero,
  }) {
    return BotonAccion(
      etiqueta: texto,
      color: color,
      alto: Toques.minimo,
      radio: Radios.circularMd,
      borde: borde,
      onTap: onTap,
      child: Padding(
        padding: relleno,
        child: Text(
          texto,
          style: Tipografia.estilo(estilo, peso: peso, color: colorTexto),
        ),
      ),
    );
  }

  void _enfocar(ConteoEstado estado, CampoFoco campo) {
    FocusManager.instance.primaryFocus?.unfocus();
    estado.enfocar(campo);
  }

  Widget _ayuda(PuxamColores colores) {
    return Padding(
      padding: const EdgeInsets.only(top: Espacios.md),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colores.superficieAlterna,
          borderRadius: Radios.circularMd,
        ),
        child: Padding(
          padding: const EdgeInsets.all(Espacios.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final paso in _pasosAyuda)
                Padding(
                  padding: const EdgeInsets.only(bottom: Espacios.xxs),
                  child: Text(
                    paso,
                    style: Tipografia.estilo(
                      EscalaTexto.sm,
                      color: colores.texto,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _billetes(ConteoEstado estado) {
    return [
      for (final billete in Denominacion.billetes)
        _filaBillete(estado, billete),
    ];
  }

  Widget _filaBillete(ConteoEstado estado, Denominacion billete) {
    final campo = CampoFoco(TipoCampo.billete, billete.centavos);
    return FilaDenominacion(
      denominacion: billete,
      cantidad: estado.cantidadBillete(billete.centavos),
      enFoco: estado.foco == campo,
      onTapCampo: () => _enfocar(estado, campo),
      onCambioCantidad: (cantidad) =>
          estado.fijarBillete(billete.centavos, cantidad),
    );
  }

  Widget _monedas(ConteoEstado estado) {
    final foco = estado.foco;
    return SeccionMonedas(
      porPieza: estado.monedasPorDenominacion,
      onCambioModo: (porPieza) =>
          estado.cambiarModoMonedas(porDenominacion: porPieza),
      onCerrarTeclado: () => estado.enfocar(null),
      importeCentavos: estado.conteo.totalMonedas,
      importeTotal: estado.textoMonedasTotal,
      totalEnFoco: foco?.tipo == TipoCampo.monedasTotal,
      onTapTotal: () =>
          _enfocar(estado, const CampoFoco(TipoCampo.monedasTotal)),
      cantidades: estado.monedas,
      centavosEnFoco: foco?.tipo == TipoCampo.moneda ? foco!.denominacion : null,
      onTapDenominacion: (moneda) =>
          _enfocar(estado, CampoFoco(TipoCampo.moneda, moneda.centavos)),
      onCambioCantidad: (moneda, cantidad) =>
          estado.fijarMoneda(moneda.centavos, cantidad),
      totalPiezas:
          estado.monedas.values.fold(0, (suma, cantidad) => suma + cantidad),
    );
  }

  Widget _tarjetas(ConteoEstado estado) {
    final conteo = estado.conteo;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: TarjetaTotalContado(
              totalCentavos: conteo.totalContado,
              totalPiezas: conteo.cantidadBilletes,
              monedasCentavos: conteo.totalMonedas,
            ),
          ),
          const SizedBox(width: Espacios.md),
          Expanded(
            child: TarjetaTotalManual(
              valor: estado.textoManual,
              enFoco: estado.foco?.tipo == TipoCampo.totalManual,
              onTap: () =>
                  _enfocar(estado, const CampoFoco(TipoCampo.totalManual)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _banda(ConteoEstado estado) {
    final conteo = estado.conteo;
    return BandaDiferencia(
      contadoCentavos: conteo.totalContado,
      manualCentavos: conteo.totalManualCentavos,
      diferenciaCentavos: conteo.diferenciaCentavos,
    );
  }

  Widget _mensaje(ConteoEstado estado, PuxamColores colores) {
    final texto = estado.mensaje;
    if (texto == null) return const SizedBox.shrink();
    final exito = estado.tipoMensaje == TipoMensaje.exito;
    return Padding(
      padding: const EdgeInsets.only(bottom: Espacios.md),
      child: Semantics(
        liveRegion: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: exito ? colores.okFondo : colores.maloFondo,
            borderRadius: Radios.circularMd,
            border: Border.all(color: exito ? colores.ok : colores.malo),
          ),
          child: Padding(
            padding: const EdgeInsets.all(Espacios.md),
            child: SizedBox(
              width: double.infinity,
              child: Text(
                texto,
                style: Tipografia.estilo(
                  EscalaTexto.sm,
                  peso: FontWeight.w600,
                  color: colores.texto,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _botones(ConteoEstado estado, PuxamColores colores) {
    final guardando = estado.guardando;
    return Row(
      children: [
        Expanded(
          child: _botonTexto(
            texto: 'Limpiar todo',
            color: colores.superficieAlterna,
            colorTexto: colores.texto,
            estilo: EscalaTexto.base,
            peso: FontWeight.w700,
            borde: BorderSide(color: colores.borde),
            onTap: estado.limpiarTodo,
          ),
        ),
        const SizedBox(width: Espacios.md),
        Expanded(
          child: _botonTexto(
            texto: guardando ? 'Guardando...' : 'Guardar conteo',
            color: guardando ? colores.tenue : colores.acento,
            colorTexto: ColoresTeclado.texto,
            estilo: EscalaTexto.base,
            peso: FontWeight.w700,
            onTap: guardando ? () {} : estado.guardar,
          ),
        ),
      ],
    );
  }
}

class _EspacioBanner extends StatelessWidget {
  const _EspacioBanner();

  static const double alto = 50;

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      key: Key('espacio-banner'),
      height: alto,
      width: double.infinity,
    );
  }
}
