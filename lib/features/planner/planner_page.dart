import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../domain/models.dart';
import '../../domain/planner_service.dart';
import '../../shared/widgets.dart';

// Pagina che configura e genera il piano di studio.
class PlannerPage extends StatefulWidget {
  const PlannerPage({
    super.key,
    required this.profile,
    required this.onUpdate,
  });

  final UserProfile profile;
  final ValueChanged<UserProfile> onUpdate;

  @override
  State<PlannerPage> createState() => _PlannerPageState();
}

class _PlannerPageState extends State<PlannerPage> {
  final customExamCount = TextEditingController();

  String session = 'Invernale / Gennaio';
  String examCountMode = '2';
  int weeklyHours = 20;

  // Contiene gli ID degli esami selezionati.
  final selectedExamIds = <String>{};

  // Disponibilità settimanale iniziale.
  final availability = {
    for (final day in [
      'Lunedì',
      'Martedì',
      'Mercoledì',
      'Giovedì',
      'Venerdì',
    ])
      day: {'Mattina': false, 'Pomeriggio': true, 'Sera': false},
    'Sabato': {'Mattina': true, 'Pomeriggio': false, 'Sera': false},
    'Domenica': {'Mattina': false, 'Pomeriggio': false, 'Sera': false},
  };

  @override
  void dispose() {
    customExamCount.dispose();
    super.dispose();
  }

  // Restituisce gli esami mancanti compatibili con anno e semestre.
  List<Exam> get missingExams {
    return PlannerService.reachableMissingExams(widget.profile);
  }

  // Calcola il numero massimo di esami selezionabili.
  int get examLimit {
    if (examCountMode != 'Personalizzato') return int.parse(examCountMode);

    final value = int.tryParse(customExamCount.text.trim());
    return value == null || value < 1 ? 1 : value;
  }

  // Restituisce gli esami attualmente selezionati.
  List<Exam> get selectedExams {
    return missingExams
        .where((exam) => selectedExamIds.contains(exam.id))
        .toList();
  }

  // Genera un'anteprima aggiornata del piano.
  PlannerResult get result {
    return PlannerService.generate(
      selectedExams: selectedExams,
      session: session,
      weeklyHours: weeklyHours,
      availability: availability,
    );
  }

  // Associa un colore al livello di carico.
  Color workloadColor(WorkloadResult workload) {
    return switch (workload.label) {
      'Sostenibile' => AppColors.success,
      'Impegnativo' => AppColors.warning,
      'Alto' || 'Critico' || 'Incoerente' => AppColors.danger,
      _ => AppColors.muted,
    };
  }

  // Mostra un messaggio temporaneo.
  void msg(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  // Aggiunge o rimuove un esame dalla selezione.
  void toggleExam(Exam exam, bool selected) {
    setState(() {
      if (!selected) {
        selectedExamIds.remove(exam.id);
        return;
      }

      if (selectedExamIds.length >= examLimit) {
        msg('Hai già selezionato il numero massimo di esami.');
        return;
      }

      selectedExamIds.add(exam.id);
    });
  }

  // Valida i dati e salva il calendario generato.
  Future<void> generatePlan() async {
    if (selectedExams.isEmpty) return msg('Seleziona almeno un esame.');

    if (selectedExams.length > examLimit) {
      return msg('Hai selezionato più esami del numero indicato.');
    }

    final generated = result;

    if (generated.calendar.isEmpty) {
      return msg('Seleziona almeno un periodo di studio valido.');
    }

    if (generated.workload.isRisky) {
      final proceed = await _confirmRisk(generated.workload);
      if (proceed != true) return;
    }

    widget.onUpdate(
      widget.profile.copy(studyPlan: generated.calendar),
    );

    msg('Calendario di studio generato.');
  }

  // Chiede conferma in caso di carico rischioso.
  Future<bool?> _confirmRisk(WorkloadResult workload) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Carico ${workload.label}'),
        content: Text(
          '${workload.advice}\n\nVuoi generare comunque il calendario?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Modifica piano'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Continua comunque'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final preview = result;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const GradientHeader(
          icon: Icons.auto_graph,
          title: 'Planner intelligente',
          subtitle:
              'Costruisce un piano pesato su CFU, sessione target, anno e semestre corrente.',
        ),
        const SizedBox(height: 18),
        _objectiveCard(),
        const SizedBox(height: 16),
        _examsCard(),
        const SizedBox(height: 16),
        _availabilityCard(),
        const SizedBox(height: 16),
        _summaryCard(preview),
        const SizedBox(height: 18),
        BigButton(
          icon: Icons.calendar_month,
          label: 'Genera calendario di studio',
          onPressed: generatePlan,
        ),
      ],
    );
  }

  // Sezione per impostare sessione, numero esami e ore.
  Widget _objectiveCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle(
            '1. Obiettivo sessione',
            'Scegli sessione, numero di esami e carico settimanale.',
          ),
          _sessionDropdown(),
          const SizedBox(height: 16),
          _examCountDropdown(),
          if (examCountMode == 'Personalizzato') ...[
            const SizedBox(height: 16),
            AppInput(
              controller: customExamCount,
              label: 'Numero personalizzato',
              hint: 'Es. 6',
              number: true,
              onChanged: (_) => setState(() {}),
            ),
          ],
          const SizedBox(height: 16),
          _weeklyHoursDropdown(),
        ],
      ),
    );
  }

  // Menu per scegliere la sessione target.
  Widget _sessionDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: session,
      decoration: const InputDecoration(labelText: 'Sessione target'),
      items: const [
        DropdownMenuItem(
          value: 'Invernale / Gennaio',
          child: Text('Invernale / Gennaio'),
        ),
        DropdownMenuItem(
          value: 'Estiva / Giugno-Luglio',
          child: Text('Estiva / Giugno-Luglio'),
        ),
        DropdownMenuItem(
          value: 'Autunnale / Settembre',
          child: Text('Autunnale / Settembre'),
        ),
      ],
      onChanged: (value) {
        if (value != null) setState(() => session = value);
      },
    );
  }

  // Menu per scegliere quanti esami preparare.
  Widget _examCountDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: examCountMode,
      decoration: const InputDecoration(
        labelText: 'Numero esami da preparare',
      ),
      items: const [
        DropdownMenuItem(value: '1', child: Text('1 esame')),
        DropdownMenuItem(value: '2', child: Text('2 esami')),
        DropdownMenuItem(value: '3', child: Text('3 esami')),
        DropdownMenuItem(value: '4', child: Text('4 esami')),
        DropdownMenuItem(value: '5', child: Text('5 esami')),
        DropdownMenuItem(
          value: 'Personalizzato',
          child: Text('Personalizzato'),
        ),
      ],
      onChanged: (value) {
        if (value == null) return;

        setState(() {
          examCountMode = value;
          selectedExamIds.clear();
        });
      },
    );
  }

  // Menu per impostare le ore settimanali.
  Widget _weeklyHoursDropdown() {
    return DropdownButtonFormField<int>(
      initialValue: weeklyHours,
      decoration: const InputDecoration(
        labelText: 'Ore disponibili a settimana',
      ),
      items: const [5, 10, 15, 20, 25, 30, 35, 40]
          .map(
            (hours) => DropdownMenuItem(
              value: hours,
              child: Text('$hours ore'),
            ),
          )
          .toList(),
      onChanged: (value) {
        if (value != null) setState(() => weeklyHours = value);
      },
    );
  }

  // Sezione per selezionare gli esami da preparare.
  Widget _examsCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle(
            '2. Esami disponibili',
            'Sono visibili solo gli esami compatibili con anno e semestre attuali.',
          ),
          if (missingExams.isEmpty)
            const EmptyState(
              icon: Icons.verified,
              title: 'Nessun esame disponibile',
              subtitle:
                  'Non risultano esami mancanti compatibili con anno e semestre attuali.',
            )
          else
            ...missingExams.map(
              (exam) => _ExamCheckbox(
                exam: exam,
                session: session,
                selected: selectedExamIds.contains(exam.id),
                onChanged: (value) => toggleExam(exam, value),
              ),
            ),
        ],
      ),
    );
  }

  // Sezione per impostare i periodi disponibili.
  Widget _availabilityCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle(
            '3. Periodi disponibili',
            'Seleziona i blocchi settimanali realmente utilizzabili.',
          ),
          ...availability.entries.map((day) {
            return _DayAvailability(
              day: day.key,
              periods: day.value,
              onChanged: (period, value) {
                setState(() {
                  availability[day.key]![period] = value;
                });
              },
            );
          }),
        ],
      ),
    );
  }

  // Mostra riepilogo, carico e distribuzione delle ore.
  Widget _summaryCard(PlannerResult preview) {
    final color = workloadColor(preview.workload);
    final selectedCfu = selectedExams.fold(
      0,
      (sum, exam) => sum + exam.cfu,
    );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle(
            '4. Riepilogo piano',
            'Valutazione automatica del carico e distribuzione delle ore.',
          ),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _SummaryPill(
                icon: Icons.school,
                label: 'Esami',
                value: '${selectedExams.length}/$examLimit',
              ),
              _SummaryPill(
                icon: Icons.workspace_premium,
                label: 'CFU',
                value: '$selectedCfu',
              ),
              _SummaryPill(
                icon: Icons.schedule,
                label: 'Ore',
                value: '${weeklyHours}h',
              ),
              _SummaryPill(
                icon: Icons.monitor_heart,
                label: 'Carico',
                value: preview.workload.label,
                color: color,
              ),
            ],
          ),
          const SizedBox(height: 18),
          _WorkloadAdvice(
            workload: preview.workload,
            color: color,
          ),
          if (preview.allocations.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text(
              'Priorità e ore assegnate',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),
            ...preview.allocations.map(
              (allocation) => _AllocationTile(
                allocation: allocation,
              ),
            ),
          ],
          const SizedBox(height: 12),
          const Text(
            'Algoritmo: prima gli esami coerenti con la sessione target, ordinati per CFU decrescenti; poi gli altri. Le ore vengono distribuite in modo proporzionale ai CFU, con bonus agli esami della sessione scelta.',
            style: TextStyle(
              color: AppColors.muted,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

// Checkbox che rappresenta un esame selezionabile.
class _ExamCheckbox extends StatelessWidget {
  const _ExamCheckbox({
    required this.exam,
    required this.session,
    required this.selected,
    required this.onChanged,
  });

  final Exam exam;
  final String session;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final sameSession = PlannerService.isSameSessionExam(
      exam: exam,
      session: session,
    );

    final color = sameSession ? AppColors.primary : AppColors.muted;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: selected
            ? const Color(0xFFEFF6FF)
            : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: selected ? AppColors.primary : AppColors.border,
        ),
      ),
      child: CheckboxListTile(
        value: selected,
        onChanged: (value) => onChanged(value ?? false),
        title: Text(
          exam.name,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '${exam.cfu} CFU · ${exam.year}° anno · Semestre ${exam.semester} · ${sameSession ? 'prioritario' : 'secondario'}',
        ),
        secondary: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Text(
            '${exam.cfu}',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

// Mostra i periodi selezionabili di una giornata.
class _DayAvailability extends StatelessWidget {
  const _DayAvailability({
    required this.day,
    required this.periods,
    required this.onChanged,
  });

  final String day;
  final Map<String, bool> periods;
  final void Function(String period, bool value) onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            day,
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: periods.entries.map((period) {
              return FilterChip(
                selected: period.value,
                label: Text(
                  '${period.key} (${PlannerService.periodHours[period.key]}h)',
                ),
                onSelected: (value) {
                  onChanged(period.key, value);
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// Mostra il consiglio relativo al carico calcolato.
class _WorkloadAdvice extends StatelessWidget {
  const _WorkloadAdvice({
    required this.workload,
    required this.color,
  });

  final WorkloadResult workload;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: color.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            workload.isRisky
                ? Icons.warning_amber
                : Icons.check_circle_outline,
            color: color,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              workload.advice,
              style: TextStyle(
                color: color,
                height: 1.35,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Mostra ore e priorità assegnate a un esame.
class _AllocationTile extends StatelessWidget {
  const _AllocationTile({
    required this.allocation,
  });

  final ExamStudyAllocation allocation;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor:
                AppColors.primary.withValues(alpha: 0.12),
            child: Text(
              '${allocation.exam.cfu}',
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  allocation.exam.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  allocation.priorityReason,
                  style: const TextStyle(
                    color: AppColors.muted,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${allocation.weeklyHours}h',
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

// Riquadro sintetico usato nel riepilogo.
class _SummaryPill extends StatelessWidget {
  const _SummaryPill({
    required this.icon,
    required this.label,
    required this.value,
    this.color = AppColors.primary,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 148,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: color.withValues(alpha: 0.22),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}