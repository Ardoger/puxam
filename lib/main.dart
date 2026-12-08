import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'repositories/conteo_repository.dart';
import 'repositories/conteo_repository_sqlite.dart';
import 'screens/pantalla_conteo.dart';
import 'services/anuncios/servicio_anuncios.dart';
import 'services/anuncios/servicio_anuncios_admob.dart';
import 'services/base_datos.dart';
import 'state/monetizacion_estado.dart';
import 'theme/puxam_tema.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final anuncios = ServicioAnunciosAdmob();
  await anuncios.inicializar();
  runApp(PuxamApp(
    repositorio: ConteoRepositorySqlite(() => BaseDatos.instancia.base),
    anuncios: anuncios,
  ));
}

class PuxamApp extends StatelessWidget {
  const PuxamApp({
    super.key,
    required this.repositorio,
    this.anuncios,
    this.monetizacion,
  });

  final ConteoRepository repositorio;
  final ServicioAnuncios? anuncios;
  final MonetizacionEstado? monetizacion;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Puxam',
      theme: PuxamTema.claro,
      darkTheme: PuxamTema.oscuro,
      themeMode: ThemeMode.system,
      home: PantallaConteo(
        repositorio: repositorio,
        anuncios: anuncios,
        monetizacion: monetizacion,
      ),
    );
  }
}
