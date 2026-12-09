// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/widgets/index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class NavBarRol extends StatefulWidget {
  const NavBarRol(
      {super.key, this.width, this.height, this.rol, this.paginaActual});
  final double? width;
  final double? height;
  final String? rol;
  final String? paginaActual;
  @override
  State<NavBarRol> createState() => _NavBarRolState();
}

class _NavBarRolState extends State<NavBarRol> {
  @override
  Widget build(BuildContext context) {
    final admin = esAdmin(widget.rol ?? '');
    final rutas = <String>[
      'Catalogo',
      'MisCitas',
      'fidelidad',
      'Inicio',
      'Perfil',
      if (admin) 'AdminDashboard',
      if (admin) 'gestionCatalogoAdmin'
    ];
    final items = <BottomNavigationBarItem>[
      BottomNavigationBarItem(
          icon: Icon(Icons.discount_outlined, size: 24.0),
          label: 'Catalogo',
          tooltip: ''),
      BottomNavigationBarItem(
          icon: FaIcon(FontAwesomeIcons.calendar, size: 24.0),
          label: 'Citas',
          tooltip: ''),
      BottomNavigationBarItem(
          icon: FaIcon(FontAwesomeIcons.dollarSign, size: 24.0),
          label: 'Premios',
          tooltip: ''),
      BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined, size: 24.0),
          label: 'Home',
          tooltip: ''),
      BottomNavigationBarItem(
          icon: Icon(Icons.person_outline, size: 24.0),
          label: 'Perfil',
          tooltip: ''),
      if (admin)
        BottomNavigationBarItem(
            icon: Icon(Icons.terminal, size: 24.0),
            label: 'Admin',
            tooltip: ''),
      if (admin)
        BottomNavigationBarItem(
            icon: Icon(Icons.discount, size: 24.0),
            label: 'Catalogo Admin',
            tooltip: ''),
    ];
    final indice = rutas.indexOf(widget.paginaActual ?? '');
    return SizedBox(
      width: widget.width,
      child: BottomNavigationBar(
        currentIndex: indice < 0 ? 0 : indice,
        onTap: (i) {
          if (i != indice) {
            context.goNamed(rutas[i]);
          }
        },
        backgroundColor: Color(0xFF201F1F),
        selectedItemColor:
            indice < 0 ? Colors.white : FlutterFlowTheme.of(context).warning,
        unselectedItemColor: Colors.white,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        items: items,
      ),
    );
  }
}
