import 'package:flutter/material.dart';

import '../../data/repo.dart';
import '../../domain/models.dart';
import '../shell/shell.dart';
import 'auth_page.dart';

// Gestisce il passaggio tra autenticazione e area principale.
class Entry extends StatefulWidget {
  const Entry({
    super.key,
    required this.repo,
  });

  final Repo repo;

  @override
  State<Entry> createState() => _EntryState();
}

class _EntryState extends State<Entry> {
  UserProfile? profile;
  late List<UserProfile> profiles;

  @override
  void initState() {
    super.initState();

    // Carica il profilo corrente e tutti i profili salvati.
    _refresh();
  }

  // Aggiorna i dati letti dal repository.
  void _refresh([UserProfile? next]) {
    profile = next ?? widget.repo.current();
    profiles = widget.repo.users();
  }

  // Salva le modifiche al profilo corrente.
  Future<void> update(UserProfile next) async {
    await widget.repo.save(next);
    setState(() => _refresh(next));
  }

  // Crea un nuovo profilo e lo imposta come corrente.
  Future<void> create({
    required String name,
    required String pin,
    required Curriculum curriculum,
    required String electiveOne,
    required String electiveTwo,
    required int currentYear,
    required String currentSemester,
  }) async {
    final next = await widget.repo.create(
      name: name,
      pin: pin,
      curriculum: curriculum,
      electiveOne: electiveOne,
      electiveTwo: electiveTwo,
      currentYear: currentYear,
      currentSemester: currentSemester,
    );

    setState(() => _refresh(next));
  }

  // Imposta il profilo selezionato come utente corrente.
  Future<void> signIn(UserProfile next) async {
    await widget.repo.setCurrent(next);
    setState(() => profile = next);
  }

  // Chiude la sessione corrente.
  Future<void> logout() async {
    await widget.repo.logout();
    setState(() => _refresh(null));
  }

  @override
  Widget build(BuildContext context) {
    final current = profile;

    // Se non c'è un profilo attivo mostra l'autenticazione.
    if (current == null) {
      return AuthPage(
        profiles: profiles,
        repo: widget.repo,
        onCreate: create,
        onSignIn: signIn,
      );
    }

    // Altrimenti mostra l'area principale dell'app.
    return Shell(
      profile: current,
      onUpdate: update,
      onLogout: logout,
    );
  }
}