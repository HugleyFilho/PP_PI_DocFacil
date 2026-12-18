import 'package:flutter/material.dart';

import 'screens/documentos_screen.dart';
import 'screens/resumo_screen.dart';
import 'screens/trilhas_screen.dart';
import 'theme.dart';

void main() => runApp(const DocFacilApp());

class DocFacilApp extends StatelessWidget {
  const DocFacilApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DocFácil',
      debugShowCheckedModeBanner: false,
      theme: criarTema(),
      home: const InicioScreen(),
    );
  }
}

class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  int _aba = 0;

  @override
  Widget build(BuildContext context) {
    // Cada aba é recriada ao ser selecionada, então sempre carrega dados atuais.
    final telas = <Widget>[
      const DocumentosScreen(),
      const TrilhasScreen(),
      const ResumoScreen(),
    ];
    return Scaffold(
      body: SafeArea(child: telas[_aba]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _aba,
        onDestinationSelected: (i) => setState(() => _aba = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'Documentos'),
          NavigationDestination(icon: Icon(Icons.route_outlined), label: 'Trilhas'),
          NavigationDestination(icon: Icon(Icons.bar_chart_outlined), label: 'Resumo'),
        ],
      ),
    );
  }
}
