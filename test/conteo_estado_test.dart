import 'package:flutter_test/flutter_test.dart';
import 'package:puxam/models/conteo.dart';
import 'package:puxam/models/estado_diferencia.dart';
import 'package:puxam/repositories/conteo_repository.dart';
import 'package:puxam/state/conteo_estado.dart';
import 'package:puxam/utils/reglas_conteo.dart';

class RepositorioFalso implements ConteoRepository {
  final List<Conteo> guardados = [];
  int _siguienteId = 1;
  bool falla = false;

  void _revisar() {
    if (falla) throw Exception('falla');
  }

  @override
  Future<List<Conteo>> listar() async {
    _revisar();
    return guardados.reversed.toList();
  }

  @override
  Future<Conteo?> obtener(int id) async {
    _revisar();
    for (final c in guardados) {
      if (c.id == id) return c;
    }
    return null;
  }

  @override
  Future<Conteo> guardar(Conteo conteo) async {
    _revisar();
    final nuevo = conteo.copiarCon(id: conteo.id ?? _siguienteId++);
    guardados.add(nuevo);
    return nuevo;
  }

  @override
  Future<void> eliminar(int id) async {
    _revisar();
    guardados.removeWhere((c) => c.id == id);
  }
}

void main() {
  late RepositorioFalso repositorio;
  late ConteoEstado estado;
  late DateTime ahora;

  setUp(() {
    repositorio = RepositorioFalso();
    ahora = DateTime(2026, 12, 5, 14, 30);
    estado = ConteoEstado(repositorio, reloj: () => ahora);
  });

  void teclas(String secuencia) {
    for (final t in secuencia.split('')) {
      estado.teclear(t);
    }
  }

  group('captura', () {
    test('estado inicial vacio sin foco ni mensajes', () {
      expect(estado.foco, isNull);
      expect(estado.billetes, isEmpty);
      expect(estado.monedas, isEmpty);
      expect(estado.monedasPorDenominacion, isFalse);
      expect(estado.totalManualCentavos, isNull);
      expect(estado.nota, '');
      expect(estado.mensaje, isNull);
      expect(estado.guardando, isFalse);
      expect(estado.conteo.totalContado, 0);
      expect(estado.conteo.estado, EstadoDiferencia.sinComparar);
    });

    test('enfocar notifica solo cuando cambia', () {
      var avisos = 0;
      estado.addListener(() => avisos++);
      estado.enfocar(const CampoFoco(TipoCampo.billete, 50000));
      estado.enfocar(const CampoFoco(TipoCampo.billete, 50000));
      estado.enfocar(null);
      expect(avisos, 2);
      expect(estado.foco, isNull);
    });

    test('teclear sin foco no hace nada', () {
      var avisos = 0;
      estado.addListener(() => avisos++);
      estado.teclear('5');
      expect(avisos, 0);
      expect(estado.billetes, isEmpty);
    });

    test('teclear cantidad de billete', () {
      estado.enfocar(const CampoFoco(TipoCampo.billete, 50000));
      teclas('12');
      expect(estado.cantidadBillete(50000), 12);
      estado.teclear('<');
      expect(estado.cantidadBillete(50000), 1);
      estado.teclear('X');
      expect(estado.cantidadBillete(50000), 0);
      expect(estado.billetes, isEmpty);
    });

    test('teclear cantidad de moneda', () {
      estado.enfocar(const CampoFoco(TipoCampo.moneda, 500));
      teclas('7');
      expect(estado.cantidadMoneda(500), 7);
    });

    test('cantidad se acota a 100000 por denominacion', () {
      estado.enfocar(const CampoFoco(TipoCampo.billete, 100000));
      teclas('999999');
      expect(estado.cantidadBillete(100000), ReglasConteo.maxCantidadPorDenominacion);
    });

    test('cantidad acepta como maximo 6 digitos', () {
      estado.enfocar(const CampoFoco(TipoCampo.moneda, 100));
      teclas('1234567');
      expect(estado.cantidadMoneda(100), 100000);
    });

    test('cero inicial se reemplaza por el digito', () {
      estado.enfocar(const CampoFoco(TipoCampo.billete, 2000));
      teclas('05');
      expect(estado.cantidadBillete(2000), 5);
    });

    test('punto se ignora en cantidades', () {
      estado.enfocar(const CampoFoco(TipoCampo.billete, 2000));
      teclas('3.4');
      expect(estado.cantidadBillete(2000), 34);
    });

    test('teclear total manual con decimales', () {
      estado.enfocar(const CampoFoco(TipoCampo.totalManual));
      teclas('1036.5');
      expect(estado.textoManual, '1036.5');
      expect(estado.totalManualCentavos, 103650);
      teclas('0');
      expect(estado.totalManualCentavos, 103650);
      teclas('7');
      expect(estado.textoManual, '1036.50');
    });

    test('total manual vacio es nulo y cero escrito no lo es', () {
      estado.enfocar(const CampoFoco(TipoCampo.totalManual));
      expect(estado.totalManualCentavos, isNull);
      teclas('0');
      expect(estado.totalManualCentavos, 0);
      estado.teclear('<');
      expect(estado.totalManualCentavos, isNull);
    });

    test('punto en importe vacio da 0. y solo se acepta uno', () {
      estado.enfocar(const CampoFoco(TipoCampo.totalManual));
      teclas('.');
      expect(estado.textoManual, '0.');
      teclas('.5');
      expect(estado.textoManual, '0.5');
      expect(estado.totalManualCentavos, 50);
    });

    test('importe se acota a 999999999 centavos', () {
      estado.enfocar(const CampoFoco(TipoCampo.totalManual));
      teclas('99999999999');
      expect(estado.totalManualCentavos, ReglasConteo.maxImporteCentavos);
      expect(estado.textoManual, '9999999.99');
      teclas('9');
      expect(estado.totalManualCentavos, ReglasConteo.maxImporteCentavos);
    });

    test('importe borrar todo vacia el campo', () {
      estado.enfocar(const CampoFoco(TipoCampo.monedasTotal));
      teclas('250');
      expect(estado.monedasTotalCentavos, 25000);
      estado.teclear('X');
      expect(estado.textoMonedasTotal, '');
      expect(estado.monedasTotalCentavos, 0);
    });

    test('mas y menos por fila sin bajar de cero', () {
      estado.sumarBillete(50000);
      estado.sumarBillete(50000);
      expect(estado.cantidadBillete(50000), 2);
      estado.restarBillete(50000);
      estado.restarBillete(50000);
      estado.restarBillete(50000);
      expect(estado.cantidadBillete(50000), 0);
      expect(estado.billetes, isEmpty);
      estado.sumarMoneda(100);
      estado.restarMoneda(100);
      estado.restarMoneda(100);
      expect(estado.cantidadMoneda(100), 0);
    });

    test('mas se detiene en el tope', () {
      estado.enfocar(const CampoFoco(TipoCampo.billete, 2000));
      teclas('100000');
      estado.sumarBillete(2000);
      expect(estado.cantidadBillete(2000), 100000);
    });

    test('nota se recorta a Conteo.maxNota', () {
      estado.cambiarNota('a' * 200);
      expect(estado.nota.length, Conteo.maxNota);
      estado.cambiarNota('Cierre');
      expect(estado.nota, 'Cierre');
    });

    test('cambiar modo limpia el foco y respeta el modo', () {
      estado.enfocar(const CampoFoco(TipoCampo.moneda, 500));
      estado.cambiarModoMonedas(porDenominacion: true);
      expect(estado.monedasPorDenominacion, isTrue);
      expect(estado.foco, isNull);
      estado.cambiarModoMonedas(porDenominacion: true);
      expect(estado.monedasPorDenominacion, isTrue);
    });
  });

  group('conteo derivado', () {
    test('totales y diferencia salen del modelo', () {
      estado.sumarBillete(100000);
      estado.sumarBillete(2000);
      estado.enfocar(const CampoFoco(TipoCampo.monedasTotal));
      teclas('16');
      estado.enfocar(const CampoFoco(TipoCampo.totalManual));
      teclas('1000');
      final c = estado.conteo;
      expect(c.totalBilletes, 102000);
      expect(c.totalMonedas, 1600);
      expect(c.totalContado, 103600);
      expect(c.diferenciaCentavos, 3600);
      expect(c.estado, EstadoDiferencia.sobrante);
      expect(c.fecha, ahora);
      expect(c.id, isNull);
    });

    test('monedas por denominacion usan el mapa y no el importe', () {
      estado.enfocar(const CampoFoco(TipoCampo.monedasTotal));
      teclas('99');
      estado.cambiarModoMonedas(porDenominacion: true);
      estado.sumarMoneda(1000);
      estado.sumarMoneda(50);
      expect(estado.conteo.totalMonedas, 1050);
      estado.cambiarModoMonedas(porDenominacion: false);
      expect(estado.conteo.totalMonedas, 9900);
    });

    test('faltante y cuadra', () {
      estado.sumarBillete(100000);
      estado.enfocar(const CampoFoco(TipoCampo.totalManual));
      teclas('1000');
      expect(estado.conteo.estado, EstadoDiferencia.cuadra);
      teclas('5');
      expect(estado.conteo.estado, EstadoDiferencia.faltante);
    });

    test('usa el reloj inyectado', () {
      ahora = DateTime(2027, 1, 2);
      expect(estado.conteo.fecha, DateTime(2027, 1, 2));
    });

    test('reloj por defecto es DateTime.now', () {
      final real = ConteoEstado(repositorio);
      final antes = DateTime.now();
      final fecha = real.conteo.fecha;
      expect(fecha.isBefore(antes), isFalse);
    });
  });

  group('limpiar', () {
    test('borra todo, incluidas nota, foco y mensajes', () async {
      estado.sumarBillete(100000);
      estado.cambiarNota('hola');
      estado.cambiarModoMonedas(porDenominacion: true);
      estado.sumarMoneda(100);
      estado.enfocar(const CampoFoco(TipoCampo.totalManual));
      teclas('5');
      await estado.guardar();
      expect(estado.mensaje, isNotNull);
      estado.limpiarTodo();
      expect(estado.billetes, isEmpty);
      expect(estado.monedas, isEmpty);
      expect(estado.monedasPorDenominacion, isFalse);
      expect(estado.totalManualCentavos, isNull);
      expect(estado.monedasTotalCentavos, 0);
      expect(estado.nota, '');
      expect(estado.foco, isNull);
      expect(estado.mensaje, isNull);
      expect(estado.tipoMensaje, isNull);
    });

    test('limpia tambien un mensaje de error', () async {
      await estado.guardar();
      expect(estado.mensaje, ReglasConteo.mensajeGuardadoVacio);
      estado.limpiarTodo();
      expect(estado.mensaje, isNull);
    });
  });

  group('guardar', () {
    test('conteo vacio sin total manual muestra validacion', () async {
      await estado.guardar();
      expect(estado.mensaje, ReglasConteo.mensajeGuardadoVacio);
      expect(estado.tipoMensaje, TipoMensaje.error);
      expect(repositorio.guardados, isEmpty);
      expect(estado.guardando, isFalse);
    });

    test('total manual solo permite guardar', () async {
      estado.enfocar(const CampoFoco(TipoCampo.totalManual));
      teclas('0');
      await estado.guardar();
      expect(estado.mensaje, ConteoEstado.mensajeGuardado);
      expect(repositorio.guardados.single.totalManualCentavos, 0);
    });

    test('guarda con exito y publica el mensaje exacto', () async {
      estado.sumarBillete(50000);
      estado.cambiarNota('Caja 39');
      await estado.guardar();
      expect(estado.mensaje, 'Conteo guardado en el historial.');
      expect(estado.tipoMensaje, TipoMensaje.exito);
      final guardado = repositorio.guardados.single;
      expect(guardado.billetes, {50000: 1});
      expect(guardado.nota, 'Caja 39');
      expect(guardado.fecha, ahora);
      expect(estado.guardando, isFalse);
    });

    test('estado guardando durante la operacion', () async {
      estado.sumarBillete(50000);
      final observados = <bool>[];
      estado.addListener(() => observados.add(estado.guardando));
      await estado.guardar();
      expect(observados.first, isTrue);
      expect(observados.last, isFalse);
    });

    test('error del repositorio muestra mensaje exacto', () async {
      estado.sumarBillete(50000);
      repositorio.falla = true;
      await estado.guardar();
      expect(estado.mensaje, 'No se pudo guardar: inténtalo de nuevo.');
      expect(estado.tipoMensaje, TipoMensaje.error);
      expect(estado.guardando, isFalse);
      expect(estado.billetes, {50000: 1});
    });

    test('cualquier edicion borra el mensaje de exito', () async {
      estado.sumarBillete(50000);
      await estado.guardar();
      estado.sumarBillete(50000);
      expect(estado.mensaje, isNull);

      await estado.guardar();
      estado.cambiarNota('x');
      expect(estado.mensaje, isNull);

      await estado.guardar();
      estado.enfocar(const CampoFoco(TipoCampo.totalManual));
      estado.teclear('1');
      expect(estado.mensaje, isNull);

      await estado.guardar();
      estado.cambiarModoMonedas(porDenominacion: true);
      expect(estado.mensaje, isNull);
    });

    test('un mensaje de error no se borra al editar', () async {
      await estado.guardar();
      estado.sumarBillete(50000);
      expect(estado.mensaje, ReglasConteo.mensajeGuardadoVacio);
    });

    test('guardar agrega el conteo al inicio del historial listo', () async {
      await estado.cargarHistorial();
      estado.sumarBillete(50000);
      await estado.guardar();
      expect(estado.historial.single.id, 1);
      expect(estado.historialVacio, isFalse);
    });

    test('guardar dos veces crea dos registros', () async {
      estado.sumarBillete(50000);
      await estado.guardar();
      await estado.guardar();
      expect(repositorio.guardados.map((c) => c.id), [1, 2]);
    });
  });

  group('historial', () {
    test('estado inicial cargando', () {
      expect(estado.estadoHistorial, EstadoHistorial.cargando);
      expect(estado.historialVacio, isFalse);
    });

    test('vacio', () async {
      await estado.cargarHistorial();
      expect(estado.estadoHistorial, EstadoHistorial.listo);
      expect(estado.historialVacio, isTrue);
    });

    test('pasa por cargando y termina listo', () async {
      final estados = <EstadoHistorial>[];
      estado.addListener(() => estados.add(estado.estadoHistorial));
      await estado.cargarHistorial();
      expect(estados, [EstadoHistorial.cargando, EstadoHistorial.listo]);
    });

    test('del mas reciente al mas antiguo', () async {
      for (var i = 1; i <= 3; i++) {
        estado.cambiarNota('n$i');
        estado.sumarBillete(2000);
        await estado.guardar();
      }
      await estado.cargarHistorial();
      expect(estado.historial.map((c) => c.nota), ['n3', 'n2', 'n1']);
    });

    test('limita a 50 conteos', () async {
      for (var i = 0; i < 60; i++) {
        repositorio.guardados.add(Conteo(
          id: i + 1,
          fecha: DateTime(2026, 1, 1).add(Duration(minutes: i)),
          billetes: const {2000: 1},
        ));
      }
      await estado.cargarHistorial();
      expect(estado.historial.length, 50);
      expect(estado.historial.first.id, 60);
    });

    test('guardar mantiene el tope de 50', () async {
      for (var i = 0; i < 50; i++) {
        repositorio.guardados.add(Conteo(
          id: 100 + i,
          fecha: DateTime(2026, 1, 1),
          billetes: const {2000: 1},
        ));
      }
      await estado.cargarHistorial();
      estado.sumarBillete(2000);
      await estado.guardar();
      expect(estado.historial.length, 50);
      expect(estado.historial.first.id, 1);
    });

    test('error al cargar', () async {
      repositorio.falla = true;
      await estado.cargarHistorial();
      expect(estado.estadoHistorial, EstadoHistorial.error);
      expect(ConteoEstado.mensajeErrorHistorial, 'No se pudo cargar el historial.');
      expect(estado.historialVacio, isFalse);
    });

    test('reintentar tras error recupera', () async {
      repositorio.falla = true;
      await estado.cargarHistorial();
      repositorio.falla = false;
      await estado.cargarHistorial();
      expect(estado.estadoHistorial, EstadoHistorial.listo);
    });
  });

  group('cargar de nuevo', () {
    final origen = Conteo(
      id: 9,
      fecha: DateTime(2026, 11, 1),
      billetes: const {50000: 3, 2000: 0},
      monedas: const {500: 2},
      monedasPorDenominacion: true,
      monedasTotalCentavos: 777,
      totalManualCentavos: 151050,
      nota: 'Turno noche',
    );

    test('rellena formulario y avisa', () {
      estado.enfocar(const CampoFoco(TipoCampo.totalManual));
      estado.cargarDeNuevo(origen);
      expect(estado.billetes, {50000: 3});
      expect(estado.monedas, {500: 2});
      expect(estado.monedasPorDenominacion, isTrue);
      expect(estado.totalManualCentavos, 151050);
      expect(estado.textoManual, '1510.50');
      expect(estado.nota, 'Turno noche');
      expect(estado.foco, isNull);
      expect(estado.mensaje, 'Conteo cargado. Puedes corregirlo y guardarlo de nuevo.');
      expect(estado.conteo.totalMonedas, 1000);
    });

    test('modo por importe conserva el importe y vacia el mapa', () {
      estado.cargarDeNuevo(origen.copiarCon(monedasPorDenominacion: false));
      expect(estado.monedasPorDenominacion, isFalse);
      expect(estado.monedasTotalCentavos, 777);
      expect(estado.conteo.totalMonedas, 777);
      expect(estado.monedas, isEmpty);
      estado.cambiarModoMonedas(porDenominacion: true);
      expect(estado.conteo.totalMonedas, 0);
    });

    test('modo por denominacion vacia el importe total', () {
      estado.cargarDeNuevo(origen);
      expect(estado.monedasTotalCentavos, 0);
      expect(estado.textoMonedasTotal, '');
      estado.cambiarModoMonedas(porDenominacion: false);
      expect(estado.conteo.totalMonedas, 0);
    });

    test('guardar tras cargar no arrastra datos del modo inactivo', () async {
      estado.cargarDeNuevo(origen);
      await estado.guardar();
      final guardado = repositorio.guardados.single;
      expect(guardado.monedas, {500: 2});
      expect(guardado.monedasTotalCentavos, 0);
    });

    test('manual nulo queda vacio y manual cero se conserva', () {
      estado.cargarDeNuevo(origen.copiarCon(totalManualCentavos: () => null));
      expect(estado.totalManualCentavos, isNull);
      estado.cargarDeNuevo(origen.copiarCon(totalManualCentavos: () => 0));
      expect(estado.totalManualCentavos, 0);
    });

    test('al guardar crea un registro nuevo sin id', () async {
      repositorio.guardados.add(origen);
      estado.cargarDeNuevo(origen);
      expect(estado.conteo.id, isNull);
      await estado.guardar();
      expect(repositorio.guardados.length, 2);
      expect(repositorio.guardados.last.id, 1);
      expect(repositorio.guardados.first.id, 9);
      expect(estado.mensaje, ConteoEstado.mensajeGuardado);
    });

    test('editar tras cargar borra el aviso', () {
      estado.cargarDeNuevo(origen);
      estado.sumarBillete(2000);
      expect(estado.mensaje, isNull);
    });
  });

  group('eliminar', () {
    test('quita el conteo del historial y del repositorio', () async {
      estado.sumarBillete(2000);
      await estado.guardar();
      await estado.guardar();
      await estado.cargarHistorial();
      await estado.eliminar(1);
      expect(estado.historial.map((c) => c.id), [2]);
      expect(repositorio.guardados.map((c) => c.id), [2]);
      expect(estado.mensaje, isNot(ConteoEstado.mensajeErrorEliminar));
    });

    test('error del repositorio muestra mensaje exacto y conserva lista', () async {
      estado.sumarBillete(2000);
      await estado.guardar();
      await estado.cargarHistorial();
      repositorio.falla = true;
      await estado.eliminar(1);
      expect(estado.mensaje, 'No se pudo eliminar ese conteo.');
      expect(estado.tipoMensaje, TipoMensaje.error);
      expect(estado.historial.length, 1);
    });
  });
}
