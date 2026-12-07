import 'package:sqflite/sqflite.dart';

import '../models/conteo.dart';
import '../services/base_datos.dart';
import 'conteo_repository.dart';

class ConteoRepositorySqlite implements ConteoRepository {
  ConteoRepositorySqlite(this._abrirBase);

  final Future<Database> Function() _abrirBase;

  @override
  Future<List<Conteo>> listar() async {
    final base = await _abrirBase();
    final filas = await base.query(
      TablaConteos.nombre,
      orderBy: '${TablaConteos.fecha} DESC, ${TablaConteos.id} DESC',
    );
    return filas.map(Conteo.desdeMapa).toList();
  }

  @override
  Future<Conteo?> obtener(int id) async {
    final base = await _abrirBase();
    final filas = await base.query(
      TablaConteos.nombre,
      where: '${TablaConteos.id} = ?',
      whereArgs: [id],
      limit: 1,
    );
    return filas.isEmpty ? null : Conteo.desdeMapa(filas.first);
  }

  @override
  Future<Conteo> guardar(Conteo conteo) async {
    final base = await _abrirBase();
    final id = conteo.id;
    if (id == null) {
      final datos = conteo.aMapa()..remove(TablaConteos.id);
      final nuevoId = await base.insert(TablaConteos.nombre, datos);
      return conteo.copiarCon(id: nuevoId);
    }
    await base.update(
      TablaConteos.nombre,
      conteo.aMapa(),
      where: '${TablaConteos.id} = ?',
      whereArgs: [id],
    );
    return conteo;
  }

  @override
  Future<void> eliminar(int id) async {
    final base = await _abrirBase();
    await base.delete(
      TablaConteos.nombre,
      where: '${TablaConteos.id} = ?',
      whereArgs: [id],
    );
  }
}
