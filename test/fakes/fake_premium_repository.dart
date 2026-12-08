import 'package:puxam/repositories/premium_repository.dart';

class FakePremiumRepository implements PremiumRepository {
  FakePremiumRepository([this.valor = false]);

  bool valor;
  bool falla = false;

  @override
  Future<bool> leer() async {
    if (falla) throw Exception('falla');
    return valor;
  }

  @override
  Future<void> guardar(bool esPremium) async {
    if (falla) throw Exception('falla');
    valor = esPremium;
  }
}
