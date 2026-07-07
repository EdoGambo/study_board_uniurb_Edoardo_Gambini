import 'package:flutter/material.dart';

import '../core/app_colors.dart';

// Percorsi curriculari disponibili nell'app.
enum Curriculum {
  quantum(
    'quantum',
    'Segnali, Simulazione e Quantum Computing',
    'Quantum Computing',
    'Percorso orientato a segnali, simulazione numerica, fisica applicata e quantum computing.',
    Icons.blur_on,
    ['Segnali', 'Fisica applicata', 'Quantum computing'],
  ),
  territory(
    'territory',
    'Piattaforme Digitali per il Monitoraggio del Territorio',
    'Territorio',
    'Percorso orientato a piattaforme digitali, territorio, IoT e geomatica.',
    Icons.public,
    ['IoT', 'Web territoriale', 'Geomatica'],
  ),
  law(
    'law',
    'Economia e Diritto dell’Informatica',
    'Economia e Diritto',
    'Percorso orientato al rapporto tra informatica, diritto, economia e gestione d’impresa.',
    Icons.account_balance,
    ['Diritto', 'Impresa', 'Management'],
  ),
  media(
    'media',
    'Comunicazione e Media Digitali',
    'Media Digitali',
    'Percorso orientato a comunicazione digitale, social network e Internet studies.',
    Icons.groups,
    ['Media digitali', 'Social network', 'Internet studies'],
  );

  const Curriculum(
    this.key,
    this.title,
    this.short,
    this.desc,
    this.icon,
    this.focus,
  );

  final String key;
  final String title;
  final String short;
  final String desc;
  final IconData icon;
  final List<String> focus;
}

// Converte una chiave salvata nel relativo curriculum.
extension CurriculumX on Curriculum {
  static Curriculum from(String key) {
    return Curriculum.values.firstWhere(
      (c) => c.key == key,
      orElse: () => Curriculum.quantum,
    );
  }
}

// Stati possibili della preparazione di un esame.
enum ExamStatus {
  todo(
    'todo',
    'Da iniziare',
    AppColors.muted,
    Icons.radio_button_unchecked,
  ),
  studying(
    'studying',
    'In studio',
    AppColors.primary,
    Icons.edit_note,
  ),
  review(
    'review',
    'Ripasso',
    AppColors.violet,
    Icons.loop,
  ),
  ready(
    'ready',
    'Pronto',
    AppColors.warning,
    Icons.rocket_launch,
  ),
  passed(
    'passed',
    'Superato',
    AppColors.success,
    Icons.verified,
  );

  const ExamStatus(
    this.key,
    this.label,
    this.color,
    this.icon,
  );

  final String key;
  final String label;
  final Color color;
  final IconData icon;
}

// Converte una chiave salvata nel relativo stato.
extension ExamStatusX on ExamStatus {
  static ExamStatus from(String key) {
    return ExamStatus.values.firstWhere(
      (s) => s.key == key,
      orElse: () => ExamStatus.todo,
    );
  }
}

// Rappresenta un esame opzionale.
class Elective {
  const Elective(this.name, this.cfu);

  final String name;
  final int cfu;
}

// Contiene gli esami opzionali disponibili.
class Electives {
  static const recommendedOne = 'Pensiero Computazionale in Classe';
  static const recommendedTwo = 'Umano Digitale';

  static const list = [
    Elective(recommendedOne, 6),
    Elective(recommendedTwo, 6),
    Elective('Etica della Comunicazione Digitale', 6),
    Elective('Analisi delle Reti Sociali', 6),
    Elective('Gestione d’Impresa e Marketing', 6),
    Elective('Tecnologie Didattiche', 6),
    Elective('Altro insegnamento UniUrb da 6 CFU', 6),
  ];

  // Restituisce i CFU associati a un opzionale.
  static int cfu(String name) {
    return list
        .firstWhere((e) => e.name == name, orElse: () => const Elective('', 6))
        .cfu;
  }

  // Restituisce il settore scientifico-disciplinare.
  static String ssd(String name) {
    return name == recommendedOne || name == recommendedTwo
        ? 'ING-INF/05'
        : 'Da verificare';
  }
}

// Modello base usato per creare gli esami.
class ExamTemplate {
  const ExamTemplate(
    this.name,
    this.ssd,
    this.cfu,
    this.semester,
    this.year, {
    this.kind = 'Obbligatorio',
  });

  final String name;
  final String ssd;
  final int cfu;
  final String semester;
  final int year;
  final String kind;
}

// Modello che rappresenta un esame dello studente.
class Exam {
  const Exam({
    required this.id,
    required this.name,
    required this.ssd,
    required this.cfu,
    required this.semester,
    required this.year,
    required this.kind,
    this.status = ExamStatus.todo,
    this.grade,
    this.passedDate,
  });

  final String id;
  final String name;
  final String ssd;
  final int cfu;
  final String semester;
  final int year;
  final String kind;
  final ExamStatus status;
  final int? grade;
  final String? passedDate;

  // Indica se l'esame è stato superato.
  bool get passed => status == ExamStatus.passed;

  // Crea una copia aggiornata dell'esame.
  Exam update({
    ExamStatus? status,
    int? grade,
    String? passedDate,
  }) {
    return Exam(
      id: id,
      name: name,
      ssd: ssd,
      cfu: cfu,
      semester: semester,
      year: year,
      kind: kind,
      status: status ?? this.status,
      grade: grade,
      passedDate: passedDate,
    );
  }

  // Converte l'esame in una mappa salvabile.
  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'ssd': ssd,
        'cfu': cfu,
        'semester': semester,
        'year': year,
        'kind': kind,
        'status': status.key,
        'grade': grade,
        'passedDate': passedDate,
      };

  // Ricostruisce un esame dai dati salvati.
  factory Exam.fromMap(Map<String, dynamic> map) {
    return Exam(
      id: map['id'],
      name: map['name'],
      ssd: map['ssd'],
      cfu: map['cfu'],
      semester: map['semester'],
      year: map['year'],
      kind: map['kind'],
      status: ExamStatusX.from(map['status']),
      grade: map['grade'],
      passedDate: map['passedDate'],
    );
  }
}

// Rappresenta una sessione di studio nel calendario.
class StudySlot {
  const StudySlot(this.day, this.examName, this.activity, this.hours);

  final String day;
  final String examName;
  final String activity;
  final double hours;

  // Converte lo slot in una mappa salvabile.
  Map<String, dynamic> toMap() => {
        'day': day,
        'examName': examName,
        'activity': activity,
        'hours': hours,
      };

  // Ricostruisce uno slot dai dati salvati.
  factory StudySlot.fromMap(Map<String, dynamic> map) {
    return StudySlot(
      map['day'],
      map['examName'],
      map['activity'],
      (map['hours'] as num).toDouble(),
    );
  }
}

// Profilo completo dello studente.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.pinHash,
    required this.curriculum,
    required this.electiveOne,
    required this.electiveTwo,
    required this.currentYear,
    required this.currentSemester,
    required this.exams,
    this.studyPlan = const [],
  });

  final String id;
  final String name;
  final String pinHash;
  final Curriculum curriculum;
  final String electiveOne;
  final String electiveTwo;
  final int currentYear;
  final String currentSemester;
  final List<Exam> exams;
  final List<StudySlot> studyPlan;

  // Calcola i CFU totali del piano.
  int get totalCfu => exams.fold(0, (sum, e) => sum + e.cfu);

  // Calcola i CFU già superati.
  int get passedCfu {
    return exams.where((e) => e.passed).fold(0, (sum, e) => sum + e.cfu);
  }

  // Calcola i CFU ancora mancanti.
  int get missingCfu => totalCfu - passedCfu;

  // Conta gli esami superati.
  int get passedCount => exams.where((e) => e.passed).length;

  // Calcola il progresso complessivo.
  double get progress => totalCfu == 0 ? 0 : passedCfu / totalCfu;

  // Calcola la media ponderata in base ai CFU.
  double? get average {
    final graded = exams.where((e) => e.passed && e.grade != null);
    final weightedCfu = graded.fold(0, (sum, e) => sum + e.cfu);

    if (weightedCfu == 0) return null;

    return graded.fold<double>(0, (sum, e) => sum + e.grade! * e.cfu) /
        weightedCfu;
  }

  // Crea una copia aggiornata del profilo.
  UserProfile copy({
    List<Exam>? exams,
    List<StudySlot>? studyPlan,
    int? currentYear,
    String? currentSemester,
  }) {
    return UserProfile(
      id: id,
      name: name,
      pinHash: pinHash,
      curriculum: curriculum,
      electiveOne: electiveOne,
      electiveTwo: electiveTwo,
      currentYear: currentYear ?? this.currentYear,
      currentSemester: currentSemester ?? this.currentSemester,
      exams: exams ?? this.exams,
      studyPlan: studyPlan ?? this.studyPlan,
    );
  }

  // Converte il profilo in una mappa salvabile.
  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'pinHash': pinHash,
        'curriculum': curriculum.key,
        'electiveOne': electiveOne,
        'electiveTwo': electiveTwo,
        'currentYear': currentYear,
        'currentSemester': currentSemester,
        'exams': exams.map((e) => e.toMap()).toList(),
        'studyPlan': studyPlan.map((s) => s.toMap()).toList(),
      };

  // Ricostruisce il profilo dai dati salvati.
  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'],
      name: map['name'],
      pinHash: map['pinHash'],
      curriculum: CurriculumX.from(map['curriculum']),
      electiveOne: map['electiveOne'],
      electiveTwo: map['electiveTwo'],
      currentYear: map['currentYear'] ?? 1,
      currentSemester: map['currentSemester'] ?? 'I',
      exams: _list(map['exams'], Exam.fromMap),
      studyPlan: _list(map['studyPlan'], StudySlot.fromMap),
    );
  }
}

// Converte una lista di mappe in una lista di oggetti.
List<T> _list<T>(
  dynamic value,
  T Function(Map<String, dynamic>) fromMap,
) {
  return ((value ?? []) as List)
      .map((e) => fromMap(Map<String, dynamic>.from(e)))
      .toList();
}