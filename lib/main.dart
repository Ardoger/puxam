import 'package:flutter/material.dart';

void main() {
  runApp(const PuxamApp());
}

class PuxamApp extends StatelessWidget {
  const PuxamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Puxam',
      home: Scaffold(body: Center(child: Text('Puxam'))),
    );
  }
}
