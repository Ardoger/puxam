import 'package:puxam/services/enlaces/servicio_enlaces.dart';

class FakeServicioEnlaces implements ServicioEnlaces {
  FakeServicioEnlaces({this.resultado = true});

  final bool resultado;
  final List<Uri> abiertos = [];

  @override
  Future<bool> abrir(Uri url) async {
    abiertos.add(url);
    return resultado;
  }
}
