import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'repositories/conteo_repository.dart';
import 'repositories/conteo_repository_sqlite.dart';
import 'repositories/premium_repository_sqlite.dart';
import 'screens/pantalla_conteo.dart';
import 'services/anuncios/servicio_anuncios.dart';
import 'services/anuncios/servicio_anuncios_admob.dart';
import 'services/anuncios/servicio_consentimiento.dart';
import 'services/anuncios/servicio_consentimiento_ump.dart';
import 'services/base_datos.dart';
import 'services/compras/servicio_compras_play.dart';
import 'services/enlaces/servicio_enlaces.dart';
import 'services/enlaces/servicio_enlaces_url_launcher.dart';
import 'state/monetizacion_estado.dart';
import 'theme/puxam_tema.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final consentimiento = ServicioConsentimientoUmp();
  final anuncios = ServicioAnunciosAdmob(consentimiento);
  final monetizacion = MonetizacionEstado(
    PremiumRepositorySqlite(() => BaseDatos.instancia.base),
    ServicioComprasPlay(),
  );
  await monetizacion.cargar();
  runApp(PuxamApp(
    repositorio: ConteoRepositorySqlite(() => BaseDatos.instancia.base),
    anuncios: anuncios,
    monetizacion: monetizacion,
    consentimiento: consentimiento,
    enlaces: ServicioEnlacesUrlLauncher(),
  ));
  if (!monetizacion.esPremium) {
    await anuncios.inicializar();
    monetizacion.refrescar();
  }
}

class PuxamApp extends StatelessWidget {
  const PuxamApp({
    super.key,
    required this.repositorio,
    this.anuncios,
    this.monetizacion,
    this.consentimiento,
    this.enlaces,
  });

  final ConteoRepository repositorio;
  final ServicioAnuncios? anuncios;
  final MonetizacionEstado? monetizacion;
  final ServicioConsentimiento? consentimiento;
  final ServicioEnlaces? enlaces;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<MonetizacionEstado?>.value(value: monetizacion),
      ],
      child: MaterialApp(
        title: 'Puxam',
        theme: PuxamTema.claro,
        darkTheme: PuxamTema.oscuro,
        themeMode: ThemeMode.system,
        home: PantallaConteo(
          repositorio: repositorio,
          anuncios: anuncios,
          consentimiento: consentimiento,
          enlaces: enlaces,
        ),
      ),
    );
  }
}
