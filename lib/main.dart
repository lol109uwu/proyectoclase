import 'package:flutter/material.dart';
import 'tsp_interface.dart';

void main() {
  runApp(const TSPApp());
}

class TSPApp extends StatelessWidget {
  const TSPApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Problema del Viajante - Algoritmos Genéticos',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const TSPInterface(),
      debugShowCheckedModeBanner: false,
    );
  }
}