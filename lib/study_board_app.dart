import 'package:flutter/material.dart';

import 'core/app_theme.dart';
import 'data/repo.dart';
import 'features/auth/entry.dart';

// Widget principale dell'applicazione.
class StudyBoardApp extends StatelessWidget {
  const StudyBoardApp({
    super.key,
    required this.repo,
  });

  // Repository condiviso per l'accesso ai dati.
  final Repo repo;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StudyBoard UniUrb',

      // Nasconde il banner di debug.
      debugShowCheckedModeBanner: false,

      // Applica il tema grafico globale.
      theme: AppTheme.light,

      // Entry gestisce il flusso iniziale dell'app.
      home: Entry(repo: repo),
    );
  }
}