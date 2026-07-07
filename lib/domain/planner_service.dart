import 'dart:math';

import 'models.dart';

// Rappresenta un periodo disponibile per lo studio.
class AvailabilityBlock {
  const AvailabilityBlock(this.day, this.period, this.capacity);

  final String day;
  final String period;
  final double capacity;
}

// Descrive il livello di carico del piano.
class WorkloadResult {
  const WorkloadResult(this.label, this.advice, this.index, this.isRisky);

  final String label;
  final String advice;
  final double index;
  final bool isRisky;
}

// Associa un esame alle ore settimanali assegnate.
class ExamStudyAllocation {
  const ExamStudyAllocation(this.exam, this.weeklyHours, this.priorityReason);

  final Exam exam;
  final double weeklyHours;
  final String priorityReason;
}

// Contiene il risultato completo del planner.
class PlannerResult {
  const PlannerResult({
    required this.orderedExams,
    required this.allocations,
    required this.calendar,
    required this.workload,
    required this.totalCfu,
    required this.totalExams,
  });

  final List<Exam> orderedExams;
  final List<ExamStudyAllocation> allocations;
  final List<StudySlot> calendar;
  final WorkloadResult workload;
  final int totalCfu;
  final int totalExams;
}

// Gestisce la generazione del piano di studio.
class PlannerService {
  // Ore associate a ogni fascia della giornata.
  static const periodHours = {
    'Mattina': 2.5,
    'Pomeriggio': 2.5,
    'Sera': 1.5,
  };

  // Tipologie di attività alternate nel calendario.
  static const _activities = [
    'Teoria attiva',
    'Esercizi / pratica',
    'Ripasso guidato',
    'Simulazione / autoverifica',
  ];

  // Verifica se un esame è raggiungibile dalla posizione corrente.
  static bool isReachableByCurrentStudyPosition({
    required Exam exam,
    required UserProfile profile,
  }) {
    if (exam.year < profile.currentYear) return true;
    if (exam.year > profile.currentYear) return false;

    final allowed = profile.currentSemester == 'I'
        ? ['I', 'I-II']
        : ['I', 'II', 'I-II', 'A scelta'];

    return allowed.contains(exam.semester);
  }

  // Restituisce gli esami mancanti che possono essere preparati.
  static List<Exam> reachableMissingExams(UserProfile profile) {
    return profile.exams
        .where((e) => !e.passed && e.kind != 'Altre attività')
        .where((e) => isReachableByCurrentStudyPosition(exam: e, profile: profile))
        .toList();
  }

  // Ricava il semestre associato alla sessione scelta.
  static String targetSemesterFromSession(String session) {
    if (session.startsWith('Invernale')) return 'I';
    if (session.startsWith('Estiva')) return 'II';
    return 'Tutti';
  }

  // Verifica se l'esame è coerente con la sessione.
  static bool isSameSessionExam({
    required Exam exam,
    required String session,
  }) {
    final target = targetSemesterFromSession(session);
    return target == 'Tutti' || exam.semester == target || exam.semester == 'I-II';
  }

  // Restituisce la motivazione della priorità assegnata.
  static String priorityReason({
    required Exam exam,
    required String session,
  }) {
    final sameSession = isSameSessionExam(exam: exam, session: session);

    if (sameSession && exam.cfu >= 9) {
      return 'Priorità alta: coerente con la sessione scelta e con carico CFU elevato.';
    }

    if (sameSession) {
      return 'Priorità media: coerente con la sessione scelta.';
    }

    if (exam.cfu >= 9) {
      return 'Priorità secondaria: non è della sessione scelta, ma ha molti CFU.';
    }

    return 'Priorità secondaria: esame non direttamente allineato alla sessione target.';
  }

  // Ordina gli esami per sessione e numero di CFU.
  static List<Exam> orderSelectedExams({
    required List<Exam> selectedExams,
    required String session,
  }) {
    int score(Exam exam) {
      final sessionScore = isSameSessionExam(exam: exam, session: session) ? 1000 : 0;
      return sessionScore + exam.cfu;
    }

    return [...selectedExams]..sort((a, b) => score(b).compareTo(score(a)));
  }

  // Converte le disponibilità selezionate in blocchi di studio.
  static List<AvailabilityBlock> availabilityBlocks(
    Map<String, Map<String, bool>> availability,
  ) {
    return [
      for (final day in availability.entries)
        for (final period in day.value.entries)
          if (period.value)
            AvailabilityBlock(
              day.key,
              period.key,
              periodHours[period.key] ?? 1.5,
            ),
    ];
  }

  // Calcola le ore totali disponibili negli slot.
  static double availableHoursFromSlots(
    Map<String, Map<String, bool>> availability,
  ) {
    return availabilityBlocks(availability).fold(
      0,
      (sum, block) => sum + block.capacity,
    );
  }

  // Valuta la sostenibilità del carico di studio.
  static WorkloadResult evaluateWorkload({
    required List<Exam> selectedExams,
    required int weeklyHours,
    required Map<String, Map<String, bool>> availability,
  }) {
    if (selectedExams.isEmpty || weeklyHours <= 0) {
      return const WorkloadResult(
        'Nessun carico',
        'Seleziona almeno un esame da preparare.',
        0,
        false,
      );
    }

    final slotHours = availableHoursFromSlots(availability);

    if (slotHours == 0) {
      return const WorkloadResult(
        'Nessun periodo',
        'Non hai selezionato periodi di studio.',
        0,
        false,
      );
    }

    if (slotHours < weeklyHours) {
      return WorkloadResult(
        'Incoerente',
        'Hai indicato $weeklyHours ore/settimana, ma gli slot coprono circa ${slotHours.toStringAsFixed(1)} ore. Aggiungi periodi o riduci le ore.',
        0,
        true,
      );
    }

    final totalCfu = _totalCfu(selectedExams);
    final index = (totalCfu * 0.8 + selectedExams.length * 4) / weeklyHours;

    if (index <= 0.9) {
      return WorkloadResult(
        'Sostenibile',
        'Carico sostenibile: ${selectedExams.length} esami e $totalCfu CFU sono coerenti con le ore disponibili.',
        index,
        false,
      );
    }

    if (index <= 1.4) {
      return WorkloadResult(
        'Impegnativo',
        'Carico impegnativo: serve continuità. Il piano è possibile, ma richiede disciplina.',
        index,
        false,
      );
    }

    if (index <= 2.0) {
      return WorkloadResult(
        'Alto',
        'Carico alto: il piano è rischioso. Valuta di ridurre gli esami o aumentare le ore settimanali.',
        index,
        true,
      );
    }

    return WorkloadResult(
      'Critico',
      'Carico critico: ${selectedExams.length} esami e $totalCfu CFU con $weeklyHours ore/settimana sono probabilmente troppi.',
      index,
      true,
    );
  }

  // Distribuisce le ore settimanali tra gli esami.
  static List<ExamStudyAllocation> allocateHours({
    required List<Exam> orderedExams,
    required String session,
    required int weeklyHours,
  }) {
    if (orderedExams.isEmpty || weeklyHours <= 0) return [];

    double weight(Exam exam) {
      return exam.cfu * (isSameSessionExam(exam: exam, session: session) ? 1.35 : 1);
    }

    final totalWeight = orderedExams.fold<double>(0, (sum, e) => sum + weight(e));

    return orderedExams.map((exam) {
      final hours = max(
        1.0,
        double.parse((weeklyHours * weight(exam) / totalWeight).toStringAsFixed(1)),
      );

      return ExamStudyAllocation(
        exam,
        hours,
        priorityReason(exam: exam, session: session),
      );
    }).toList();
  }

  // Costruisce gli slot settimanali del calendario.
  static List<StudySlot> buildCalendar({
    required List<ExamStudyAllocation> allocations,
    required int weeklyHours,
    required Map<String, Map<String, bool>> availability,
  }) {
    final blocks = availabilityBlocks(availability);
    if (allocations.isEmpty || blocks.isEmpty) return [];

    var remaining = min(
      weeklyHours.toDouble(),
      blocks.fold<double>(0, (sum, b) => sum + b.capacity),
    );

    final remainingByExam = {
      for (final a in allocations) a.exam.id: a.weeklyHours,
    };

    final result = <StudySlot>[];
    final counters = <String, int>{};
    var allocationIndex = 0;

    for (final block in blocks) {
      if (remaining <= 0) break;

      final available = allocations
          .where((a) => (remainingByExam[a.exam.id] ?? 0) > 0)
          .toList();

      if (available.isEmpty) break;

      final allocation = available[allocationIndex % available.length];
      final exam = allocation.exam;
      final examRemaining = remainingByExam[exam.id] ?? 0;
      final hours = min(block.capacity, min(remaining, examRemaining));

      if (hours <= 0) {
        allocationIndex++;
        continue;
      }

      final count = counters[exam.id] ?? 0;
      counters[exam.id] = count + 1;

      result.add(
        StudySlot(
          block.day,
          exam.name,
          '${block.period} · ${_activities[count % _activities.length]}',
          double.parse(hours.toStringAsFixed(1)),
        ),
      );

      remainingByExam[exam.id] = examRemaining - hours;
      remaining -= hours;
      allocationIndex++;
    }

    return result;
  }

  // Coordina tutte le fasi e genera il piano completo.
  static PlannerResult generate({
    required List<Exam> selectedExams,
    required String session,
    required int weeklyHours,
    required Map<String, Map<String, bool>> availability,
  }) {
    final orderedExams = orderSelectedExams(
      selectedExams: selectedExams,
      session: session,
    );

    final workload = evaluateWorkload(
      selectedExams: orderedExams,
      weeklyHours: weeklyHours,
      availability: availability,
    );

    final allocations = allocateHours(
      orderedExams: orderedExams,
      session: session,
      weeklyHours: weeklyHours,
    );

    return PlannerResult(
      orderedExams: orderedExams,
      allocations: allocations,
      calendar: buildCalendar(
        allocations: allocations,
        weeklyHours: weeklyHours,
        availability: availability,
      ),
      workload: workload,
      totalCfu: _totalCfu(orderedExams),
      totalExams: orderedExams.length,
    );
  }

  // Calcola i CFU totali degli esami selezionati.
  static int _totalCfu(List<Exam> exams) {
    return exams.fold(0, (sum, exam) => sum + exam.cfu);
  }
}