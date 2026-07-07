import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'data/repo.dart';
import 'study_board_app.dart';

void main() async {
  // Inizializza Flutter prima di usare plugin asincroni.
  WidgetsFlutterBinding.ensureInitialized();

  // Inizializza Hive per la persistenza locale.
  await Hive.initFlutter();

  // Crea e inizializza il repository dei dati.
  final repo = Repo();
  await repo.init();

  // Avvia l'app passando il repository principale.
  runApp(StudyBoardApp(repo: repo));
}