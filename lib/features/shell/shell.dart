import 'package:flutter/material.dart';

import '../../domain/models.dart';
import '../calendar/calendar_page.dart';
import '../dashboard/dashboard.dart';
import '../exams/exams_page.dart';
import '../planner/planner_page.dart';
import '../settings/settings_page.dart';

// Contenitore principale dell'app dopo l'accesso.
class Shell extends StatefulWidget {
  const Shell({
    super.key,
    required this.profile,
    required this.onUpdate,
    required this.onLogout,
  });

  final UserProfile profile;
  final ValueChanged<UserProfile> onUpdate;
  final Future<void> Function() onLogout;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  // Indice della sezione attualmente selezionata.
  int index = 0;

  // Titoli mostrati nella AppBar.
  static const titles = [
    'Dashboard',
    'Esami',
    'Planner',
    'Calendario',
    'Impostazioni',
  ];

  // Elementi della barra di navigazione inferiore.
  static const destinations = [
    NavigationDestination(
      icon: Icon(Icons.dashboard_outlined),
      selectedIcon: Icon(Icons.dashboard),
      label: 'Dashboard',
    ),
    NavigationDestination(
      icon: Icon(Icons.school_outlined),
      selectedIcon: Icon(Icons.school),
      label: 'Esami',
    ),
    NavigationDestination(
      icon: Icon(Icons.auto_graph),
      selectedIcon: Icon(Icons.auto_graph),
      label: 'Planner',
    ),
    NavigationDestination(
      icon: Icon(Icons.calendar_month_outlined),
      selectedIcon: Icon(Icons.calendar_month),
      label: 'Calendario',
    ),
    NavigationDestination(
      icon: Icon(Icons.settings_outlined),
      selectedIcon: Icon(Icons.settings),
      label: 'Impostazioni',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // Schermate associate alle sezioni della navigazione.
    final screens = [
      Dashboard(profile: widget.profile),
      ExamsPage(
        profile: widget.profile,
        onUpdate: widget.onUpdate,
      ),
      PlannerPage(
        profile: widget.profile,
        onUpdate: widget.onUpdate,
      ),
      CalendarPage(profile: widget.profile),
      SettingsPage(
        profile: widget.profile,
        onUpdate: widget.onUpdate,
        onLogout: widget.onLogout,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        // Mostra il titolo della sezione corrente.
        title: Text(
          titles[index],
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
      ),

      // Mostra la schermata selezionata.
      body: screens[index],

      // Gestisce la navigazione tra le sezioni principali.
      bottomNavigationBar: NavigationBar(
        height: 72,
        selectedIndex: index,
        destinations: destinations,
        onDestinationSelected: (value) {
          setState(() => index = value);
        },
      ),
    );
  }
}