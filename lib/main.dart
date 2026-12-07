import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'repositories/conteo_repository.dart';
import 'repositories/conteo_repository_sqlite.dart';
import 'screens/pantalla_conteo.dart';
import 'services/base_datos.dart';
import 'theme/puxam_tema.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(PuxamApp(
    repositorio: ConteoRepositorySqlite(() => BaseDatos.instancia.base),
  ));
}

class PuxamApp extends StatelessWidget {
  const PuxamApp({super.key, required this.repositorio});

  final ConteoRepository repositorio;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Puxam',
      theme: PuxamTema.claro,
      darkTheme: PuxamTema.oscuro,
      themeMode: ThemeMode.system,
      home: PantallaConteo(repositorio: repositorio),
    );
  }
}
