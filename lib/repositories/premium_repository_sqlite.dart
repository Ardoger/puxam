import 'package:sqflite/sqflite.dart';

import '../services/base_datos.dart';
import 'premium_repository.dart';

class PremiumRepositorySqlite implements PremiumRepository {
  PremiumRepositorySqlite(this._abrirBase);

  static const String clavePremium = 'premium';

  final Future<Database> Function() _abrirBase;

  @override
  Future<bool> leer() async {
    final base = await _abrirBase();
    final filas = await base.query(
      TablaAjustes.nombre,
      where: '${TablaAjustes.clave} = ?',
      whereArgs: [clavePremium],
      limit: 1,
    );
    return filas.isNotEmpty && filas.first[TablaAjustes.valor] == 'true';
  }

  @override
  Future<void> guardar(bool esPremium) async {
    final base = await _abrirBase();
    await base.insert(
      TablaAjustes.nombre,
      {
        TablaAjustes.clave: clavePremium,
        TablaAjustes.valor: esPremium ? 'true' : 'false',
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
