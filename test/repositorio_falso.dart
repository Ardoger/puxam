import 'dart:async';

import 'package:puxam/models/conteo.dart';
import 'package:puxam/repositories/conteo_repository.dart';

class RepositorioFalso implements ConteoRepository {
  final List<Conteo> guardados = [];
  int _siguienteId = 1;
  bool falla = false;
  Completer<void>? pausa;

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
    await pausa?.future;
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
