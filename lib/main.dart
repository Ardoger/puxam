import 'package:flutter/material.dart';

import 'theme/puxam_tema.dart';

void main() {
  runApp(const PuxamApp());
}

class PuxamApp extends StatelessWidget {
  const PuxamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Puxam',
      theme: PuxamTema.claro,
      darkTheme: PuxamTema.oscuro,
      themeMode: ThemeMode.system,
      home: const Scaffold(body: Center(child: Text('Puxam'))),
    );
  }
}
