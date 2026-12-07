import '../models/conteo.dart';

abstract class ConteoRepository {
  Future<List<Conteo>> listar();

  Future<Conteo?> obtener(int id);

  Future<Conteo> guardar(Conteo conteo);

  Future<void> eliminar(int id);
}
