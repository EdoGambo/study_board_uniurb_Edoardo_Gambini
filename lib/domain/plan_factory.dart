import 'models.dart';

// Crea il piano di studi completo in base al curriculum scelto.
class PlanFactory {
  static List<Exam> exams(
    Curriculum curriculum,
    String electiveOne,
    String electiveTwo,
  ) {
    // Unisce esami comuni, di curriculum, opzionali e attività finali.
    final templates = [
      ...first,
      ...second(curriculum),
      ...third(curriculum),
      _elective(electiveOne),
      _elective(electiveTwo),
      const ExamTemplate(
        'Seminari, Tirocini e Stage',
        '-',
        12,
        '-',
        3,
        kind: 'Altre attività',
      ),
      const ExamTemplate(
        'Prova Finale',
        '-',
        6,
        '-',
        3,
        kind: 'Altre attività',
      ),
    ];

    // Converte i template nei veri oggetti Exam.
    return templates.map(_exam).toList();
  }

  // Crea un esame a partire dal relativo template.
  static Exam _exam(ExamTemplate t) {
    return Exam(
      id: slug(t.name),
      name: t.name,
      ssd: t.ssd,
      cfu: t.cfu,
      semester: t.semester,
      year: t.year,
      kind: t.kind,
    );
  }

  // Crea il template di un esame a scelta.
  static ExamTemplate _elective(String name) {
    return ExamTemplate(
      name,
      Electives.ssd(name),
      Electives.cfu(name),
      'A scelta',
      3,
      kind: 'A scelta',
    );
  }

  // Genera un identificatore semplice a partire dal nome.
  static String slug(String value) {
    return value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
  }

  // Esami comuni del primo anno.
  static const first = [
    ExamTemplate('Programmazione Procedurale', 'INF/01', 9, 'I', 1),
    ExamTemplate('Reti Logiche', 'ING-INF/05', 6, 'I', 1),
    ExamTemplate('Logica, Algebra e Geometria', 'MAT/02', 9, 'I', 1),
    ExamTemplate('Algoritmi e Strutture Dati', 'INF/01', 9, 'II', 1),
    ExamTemplate('Architettura degli Elaboratori', 'ING-INF/05', 6, 'II', 1),
    ExamTemplate('Analisi Matematica 1', 'MAT/05', 9, 'II', 1),
    ExamTemplate('Lingua Inglese B1', 'L-LIN/12', 3, 'II', 1),
  ];

  // Esami comuni del secondo anno.
  static const secondCommon = [
    ExamTemplate('Sistemi Operativi', 'ING-INF/05', 12, 'I-II', 2),
    ExamTemplate('Programmazione e Modellazione a Oggetti', 'ING-INF/05', 9, 'I', 2),
    ExamTemplate('Analisi Matematica 2', 'MAT/05', 6, 'I', 2),
    ExamTemplate('Probabilità e Statistica Matematica', 'MAT/06', 6, 'I', 2),
    ExamTemplate('Ingegneria e Architettura del Software', 'INF/01', 6, 'II', 2),
    ExamTemplate('Fisica Generale', 'FIS/01', 6, 'II', 2),
  ];

  // Esami comuni del terzo anno.
  static const thirdCommon = [
    ExamTemplate('Basi di Dati', 'ING-INF/05', 12, 'I-II', 3),
    ExamTemplate(
      'Linguaggi di Programmazione e Verifica del Software',
      'INF/01',
      9,
      'I',
      3,
    ),
    ExamTemplate('Reti di Calcolatori', 'ING-INF/03', 9, 'I-II', 3),
    ExamTemplate('Programmazione Logica e Funzionale', 'INF/01', 6, 'II', 3),
  ];

  // Restituisce gli esami del secondo anno per il curriculum scelto.
  static List<ExamTemplate> second(Curriculum c) {
    return [
      ...secondCommon,
      switch (c) {
        Curriculum.quantum => const ExamTemplate(
            'Elaborazione Numerica dei Segnali',
            'ING-INF/01',
            6,
            'II',
            2,
          ),
        Curriculum.territory => const ExamTemplate(
            'Tecnologie Web per la Gestione del Territorio',
            'ING-INF/05',
            6,
            'II',
            2,
          ),
        Curriculum.law => const ExamTemplate(
            'Informatica Giuridica',
            'IUS/20',
            6,
            'II',
            2,
          ),
        Curriculum.media => const ExamTemplate(
            'Sociologia della Comunicazione e dei Media Digitali',
            'SPS/08',
            6,
            'II',
            2,
          ),
      },
    ];
  }

  // Restituisce gli esami del terzo anno per il curriculum scelto.
  static List<ExamTemplate> third(Curriculum c) {
    return [
      ...thirdCommon,
      ...switch (c) {
        Curriculum.quantum => const [
            ExamTemplate('Fisica e Quantum Computing', 'FIS/01', 6, 'I', 3),
            ExamTemplate('Simulazione Numerica', 'FIS/01', 6, 'II', 3),
          ],
        Curriculum.territory => const [
            ExamTemplate('Sistemi per l’Internet of Things', 'ING-INF/01', 6, 'I', 3),
            ExamTemplate('Geomatica', 'GEO/02', 6, 'II', 3),
          ],
        Curriculum.law => const [
            ExamTemplate('Economia Aziendale', 'SECS-P/07', 6, 'I', 3),
            ExamTemplate('Economia e Gestione delle Imprese', 'SECS-P/08', 6, 'II', 3),
          ],
        Curriculum.media => const [
            ExamTemplate('Internet Studies', 'SPS/08', 6, 'I', 3),
            ExamTemplate('Analisi delle Reti Sociali', 'SPS/07', 6, 'II', 3),
          ],
      },
    ];
  }
}