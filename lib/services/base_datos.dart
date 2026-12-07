import 'package:sqflite/sqflite.dart';

class TablaConteos {
  TablaConteos._();

  static const String nombre = 'conteos';
  static const String id = 'id';
  static const String fecha = 'fecha';
}

class BaseDatos {
  BaseDatos._();

  static final BaseDatos instancia = BaseDatos._();

  static const String _archivo = 'puxam.db';
  static const int version = 1;

  Database? _base;

  Future<Database> get base async => _base ??= await _abrir();

  Future<Database> _abrir() async {
    final ruta = '${await getDatabasesPath()}/$_archivo';
    return openDatabase(ruta, version: version, onCreate: crearEsquema);
  }

  static Future<void> crearEsquema(Database base, int version) {
    return base.execute('''
CREATE TABLE ${TablaConteos.nombre} (
  ${TablaConteos.id} INTEGER PRIMARY KEY AUTOINCREMENT,
  ${TablaConteos.fecha} INTEGER NOT NULL,
  billetes TEXT NOT NULL,
  monedas TEXT NOT NULL,
  monedas_por_denominacion INTEGER NOT NULL,
  monedas_total INTEGER NOT NULL,
  total_manual INTEGER,
  nota TEXT NOT NULL
)
''');
  }
}
