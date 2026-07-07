import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../domain/models.dart';
import '../../shared/widgets.dart';

// Dashboard con riepilogo del percorso accademico.
class Dashboard extends StatelessWidget {
  const Dashboard({
    super.key,
    required this.profile,
  });

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    // Recupera gli esami già superati.
    final passedExams = profile.exams.where((e) => e.passed).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        HeroDashboard(profile: profile),
        const SizedBox(height: 18),
        _MetricsGrid(profile: profile),
        const SizedBox(height: 20),
        const SectionHeader(
          title: 'Esami superati',
          subtitle: 'Voto, data e CFU acquisiti',
        ),
        const SizedBox(height: 10),

        // Mostra uno stato vuoto oppure la lista degli esami superati.
        if (passedExams.isEmpty)
          const EmptyState(
            icon: Icons.school_outlined,
            title: 'Nessun esame registrato',
            subtitle: 'Vai nella sezione Esami e segna un esame come superato.',
          )
        else
          ...passedExams.map((exam) => _PassedExamTile(exam: exam)),
      ],
    );
  }
}

// Griglia responsive con le principali metriche.
class _MetricsGrid extends StatelessWidget {
  const _MetricsGrid({
    required this.profile,
  });

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final average = profile.average;

    final metrics = [
      MetricCard(
        title: 'CFU superati',
        value: '${profile.passedCfu}',
        icon: Icons.check_circle,
        color: AppColors.success,
      ),
      MetricCard(
        title: 'CFU mancanti',
        value: '${profile.missingCfu}',
        icon: Icons.pending_actions,
        color: AppColors.warning,
      ),
      MetricCard(
        title: 'Esami superati',
        value: '${profile.passedCount}',
        icon: Icons.school,
        color: AppColors.primary,
      ),
      MetricCard(
        title: 'Media voti',
        value: average == null ? '-' : average.toStringAsFixed(2),
        icon: Icons.bar_chart,
        color: AppColors.violet,
      ),
    ];

    return LayoutBuilder(
      builder: (_, constraints) {
        final width = constraints.maxWidth;

        // Adatta il numero di colonne alla larghezza disponibile.
        final columns = width >= 1000 ? 4 : width >= 650 ? 2 : 1;

        return GridView.count(
          crossAxisCount: columns,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          mainAxisExtent: 175,
          children: metrics,
        );
      },
    );
  }
}

// Mostra i dati principali di un esame superato.
class _PassedExamTile extends StatelessWidget {
  const _PassedExamTile({
    required this.exam,
  });

  final Exam exam;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: CircleAvatar(child: Text('${exam.cfu}')),
        title: Text(
          exam.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          'Voto: ${exam.grade ?? '-'} • Data: ${exam.passedDate ?? '-'}',
        ),
        trailing: const Icon(
          Icons.verified,
          color: AppColors.success,
        ),
      ),
    );
  }
}

// Sezione principale con saluto e avanzamento CFU.
class HeroDashboard extends StatelessWidget {
  const HeroDashboard({
    super.key,
    required this.profile,
  });

  final UserProfile profile;

  Color white(double alpha) => Colors.white.withValues(alpha: alpha);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            AppColors.primaryDark,
            AppColors.violet,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.28),
            blurRadius: 30,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ciao, ${profile.name}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            profile.curriculum.title,
            style: TextStyle(color: white(0.85), height: 1.3),
          ),
          const SizedBox(height: 8),
          Text(
            '${profile.currentYear}° anno · ${profile.currentSemester}° semestre',
            style: TextStyle(
              color: white(0.92),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Avanzamento CFU',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '${profile.passedCfu}/${profile.totalCfu} CFU',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Barra che rappresenta il progresso complessivo.
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: profile.progress,
              minHeight: 12,
              color: Colors.white,
              backgroundColor: white(0.2),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${(profile.progress * 100).toStringAsFixed(1)}% completato',
            style: TextStyle(color: white(0.9)),
          ),
        ],
      ),
    );
  }
}

// Card riutilizzabile per mostrare una singola metrica.
class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, color: color),
          ),
          const Spacer(),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.muted,
              fontWeight: FontWeight.w600,
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }
}