import 'package:sqflite/sqflite.dart';

class TablaConteos {
  TablaConteos._();

  static const String nombre = 'conteos';
  static const String id = 'id';
  static const String fecha = 'fecha';
}

class TablaAjustes {
  TablaAjustes._();

  static const String nombre = 'ajustes';
  static const String clave = 'clave';
  static const String valor = 'valor';
}

class BaseDatos {
  BaseDatos._();

  static final BaseDatos instancia = BaseDatos._();

  static const String _archivo = 'puxam.db';
  static const int version = 2;

  Database? _base;

  Future<Database> get base async => _base ??= await _abrir();

  Future<Database> _abrir() async {
    final ruta = '${await getDatabasesPath()}/$_archivo';
    return openDatabase(
      ruta,
      version: version,
      onCreate: crearEsquema,
      onUpgrade: actualizarEsquema,
    );
  }

  static Future<void> crearEsquema(Database base, int version) async {
    await _crearConteos(base);
    await _crearAjustes(base);
  }

  static Future<void> actualizarEsquema(
    Database base,
    int versionAnterior,
    int versionNueva,
  ) async {
    if (versionAnterior < 2) await _crearAjustes(base);
  }

  static Future<void> _crearAjustes(Database base) {
    return base.execute('''
CREATE TABLE ${TablaAjustes.nombre} (
  ${TablaAjustes.clave} TEXT PRIMARY KEY,
  ${TablaAjustes.valor} TEXT NOT NULL
)
''');
  }

  static Future<void> _crearConteos(Database base) {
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
