import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../domain/models.dart';
import '../domain/plan_factory.dart';

// Gestisce il salvataggio e il recupero dei dati locali.
class Repo {
  static const boxName = 'study_board_users_v12';
  static const usersKey = 'users';
  static const currentKey = 'currentUserId';

  late final Box box;

  // Apre il box Hive usato dall'app.
  Future<void> init() async {
    box = await Hive.openBox(boxName);
  }

  // Restituisce tutti i profili salvati.
  List<UserProfile> users() {
    final raw = box.get(usersKey, defaultValue: <dynamic>[]) as List;

    return raw
        .map((e) => UserProfile.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  // Restituisce il profilo attualmente selezionato.
  UserProfile? current() {
    final id = box.get(currentKey) as String?;
    if (id == null) return null;

    return users().where((u) => u.id == id).firstOrNull;
  }

  // Crea un nuovo profilo con il relativo piano di studi.
  Future<UserProfile> create({
    required String name,
    required String pin,
    required Curriculum curriculum,
    required String electiveOne,
    required String electiveTwo,
    required int currentYear,
    required String currentSemester,
  }) async {
    final id = DateTime.now().microsecondsSinceEpoch.toString();

    final profile = UserProfile(
      id: id,
      name: name,
      pinHash: hash(id, pin),
      curriculum: curriculum,
      electiveOne: electiveOne,
      electiveTwo: electiveTwo,
      currentYear: currentYear,
      currentSemester: currentSemester,
      exams: PlanFactory.exams(curriculum, electiveOne, electiveTwo),
    );

    await save(profile);
    await setCurrent(profile);

    return profile;
  }

  // Salva o aggiorna un profilo.
  Future<void> save(UserProfile profile) async {
    final list = users();
    final index = list.indexWhere((u) => u.id == profile.id);

    index >= 0 ? list[index] = profile : list.add(profile);

    await box.put(usersKey, list.map((u) => u.toMap()).toList());
  }

  // Verifica che il PIN inserito sia corretto.
  bool checkPin(UserProfile profile, String pin) {
    return profile.pinHash == hash(profile.id, pin);
  }

  // Imposta il profilo corrente.
  Future<void> setCurrent(UserProfile profile) {
    return box.put(currentKey, profile.id);
  }

  // Rimuove il riferimento al profilo corrente.
  Future<void> logout() {
    return box.delete(currentKey);
  }

  // Calcola l'hash SHA-256 del PIN.
  String hash(String id, String pin) {
    return sha256.convert(utf8.encode('$id:$pin')).toString();
  }
}