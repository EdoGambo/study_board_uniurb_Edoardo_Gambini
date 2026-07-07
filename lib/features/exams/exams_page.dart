import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_colors.dart';
import '../../domain/exam_details.dart';
import '../../domain/models.dart';
import '../../shared/widgets.dart';

// Pagina che mostra e gestisce gli esami del profilo.
class ExamsPage extends StatefulWidget {
  const ExamsPage({
    super.key,
    required this.profile,
    required this.onUpdate,
  });

  final UserProfile profile;
  final ValueChanged<UserProfile> onUpdate;

  @override
  State<ExamsPage> createState() => _ExamsPageState();
}

class _ExamsPageState extends State<ExamsPage> {
  // Anno accademico attualmente selezionato.
  int selectedYear = 1;

  @override
  Widget build(BuildContext context) {
    // Filtra gli esami in base all'anno scelto.
    final exams = widget.profile.exams
        .where((exam) => exam.year == selectedYear)
        .toList();

    // Calcola i CFU complessivi dell'anno.
    final totalCfu = exams.fold(0, (sum, exam) => sum + exam.cfu);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      children: [
        _YearSelector(
          selectedYear: selectedYear,
          onChanged: (year) => setState(() => selectedYear = year),
        ),
        const SizedBox(height: 16),
        SectionHeader(
          title: '$selectedYear° anno',
          subtitle: '$totalCfu CFU complessivi',
        ),
        const SizedBox(height: 14),

        // Mostra uno stato vuoto oppure la lista degli esami.
        if (exams.isEmpty)
          const EmptyState(
            icon: Icons.school_outlined,
            title: 'Nessun esame disponibile',
            subtitle: 'Non risultano esami associati a questo anno.',
          )
        else
          ...exams.map(
            (exam) => ExamTile(
              exam: exam,
              onTap: () => editExam(
                context,
                widget.profile,
                exam,
                widget.onUpdate,
              ),
            ),
          ),
      ],
    );
  }
}

// Selettore per passare tra i tre anni di corso.
class _YearSelector extends StatelessWidget {
  const _YearSelector({
    required this.selectedYear,
    required this.onChanged,
  });

  final int selectedYear;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(6),
      radius: 22,
      child: Row(
        children: [1, 2, 3].map((year) {
          final selected = selectedYear == year;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => onChanged(year),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 8,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFFEFF6FF)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '$year° anno',
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selected
                          ? AppColors.primaryDark
                          : AppColors.muted,
                      fontWeight:
                          selected ? FontWeight.w900 : FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// Card che mostra i dati principali di un esame.
class ExamTile extends StatelessWidget {
  const ExamTile({
    super.key,
    required this.exam,
    required this.onTap,
  });

  final Exam exam;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.zero,
      radius: 22,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: CircleAvatar(
          backgroundColor: exam.status.color.withValues(alpha: 0.12),
          child: Text(
            '${exam.cfu}',
            style: TextStyle(
              color: exam.status.color,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        title: Text(
          exam.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          '${exam.status.label} • SSD: ${exam.ssd} • Semestre: ${exam.semester}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Colors.grey.shade400,
        ),
      ),
    );
  }
}

// Apre il pannello per modificare un esame.
Future<void> editExam(
  BuildContext context,
  UserProfile profile,
  Exam exam,
  ValueChanged<UserProfile> onUpdate,
) async {
  final grade = TextEditingController(text: exam.grade?.toString() ?? '');
  final date = TextEditingController(text: exam.passedDate ?? '');

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return _EditExamSheet(
        profile: profile,
        exam: exam,
        grade: grade,
        date: date,
        onUpdate: onUpdate,
      );
    },
  );

  // Libera i controller dopo la chiusura del pannello.
  grade.dispose();
  date.dispose();
}

// Pannello inferiore per modificare stato, voto e data.
class _EditExamSheet extends StatefulWidget {
  const _EditExamSheet({
    required this.profile,
    required this.exam,
    required this.grade,
    required this.date,
    required this.onUpdate,
  });

  final UserProfile profile;
  final Exam exam;
  final TextEditingController grade;
  final TextEditingController date;
  final ValueChanged<UserProfile> onUpdate;

  @override
  State<_EditExamSheet> createState() => _EditExamSheetState();
}

class _EditExamSheetState extends State<_EditExamSheet> {
  // Stato modificabile dell'esame.
  late ExamStatus status = widget.exam.status;

  Exam get exam => widget.exam;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        12,
        12,
        12,
        MediaQuery.viewInsetsOf(context).bottom + 12,
      ),
      child: FractionallySizedBox(
        heightFactor: 0.92,
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
          ),
          child: ListView(
            children: [
              _ExamSheetHeader(exam: exam),
              const SizedBox(height: 18),
              AppCard(
                padding: const EdgeInsets.all(16),
                radius: 18,
                child: Text(
                  ExamDetails.description(exam),
                  style: const TextStyle(
                    color: AppColors.text,
                    height: 1.42,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: openExamUrl,
                icon: const Icon(Icons.open_in_new),
                label: const Text('Apri scheda insegnamento UniUrb'),
              ),
              const SizedBox(height: 18),
              DropdownButtonFormField<ExamStatus>(
                initialValue: status,
                decoration: const InputDecoration(labelText: 'Stato'),
                items: ExamStatus.values
                    .map(
                      (status) => DropdownMenuItem(
                        value: status,
                        child: Text(status.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => status = value);
                },
              ),
              const SizedBox(height: 14),
              AppInput(
                controller: widget.grade,
                label: 'Voto',
                hint: 'Es. 28',
                number: true,
              ),
              const SizedBox(height: 14),
              AppInput(
                controller: widget.date,
                label: 'Data superamento',
                hint: 'Es. 2026-07-15',
              ),
              const SizedBox(height: 18),
              BigButton(
                icon: Icons.save,
                label: 'Salva esame',
                onPressed: saveExam,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Apre la pagina ufficiale dell'esame.
  Future<void> openExamUrl() async {
    final opened = await launchUrl(
      ExamDetails.url(exam),
      mode: LaunchMode.externalApplication,
      webOnlyWindowName: '_blank',
    );

    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossibile aprire il link UniUrb.')),
      );
    }
  }

  // Salva le modifiche dell'esame nel profilo.
  void saveExam() {
    final updatedExam = exam.update(
      status: status,
      grade: status == ExamStatus.passed
          ? int.tryParse(widget.grade.text.trim())
          : null,
      passedDate: status == ExamStatus.passed
          ? _nullableText(widget.date.text)
          : null,
    );

    // Sostituisce l'esame modificato nella lista.
    final nextExams = widget.profile.exams
        .map((e) => e.id == exam.id ? updatedExam : e)
        .toList();

    widget.onUpdate(widget.profile.copy(exams: nextExams));
    Navigator.pop(context);
  }

  // Converte una stringa vuota in null.
  String? _nullableText(String value) {
    final text = value.trim();
    return text.isEmpty ? null : text;
  }
}

// Intestazione del pannello di modifica.
class _ExamSheetHeader extends StatelessWidget {
  const _ExamSheetHeader({
    required this.exam,
  });

  final Exam exam;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: exam.status.color.withValues(alpha: 0.12),
              child: Icon(
                exam.status.icon,
                color: exam.status.color,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                exam.name,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '${exam.cfu} CFU • ${exam.kind} • ${exam.ssd} • Semestre ${exam.semester}',
          style: const TextStyle(color: AppColors.muted),
        ),
      ],
    );
  }
}