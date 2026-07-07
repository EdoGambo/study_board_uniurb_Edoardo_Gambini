import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../domain/models.dart';
import '../../shared/widgets.dart';

// Pagina che mostra il calendario di studio salvato.
class CalendarPage extends StatelessWidget {
  const CalendarPage({
    super.key,
    required this.profile,
  });

  final UserProfile profile;

  // Spaziatura usata dalla lista principale.
  static const _padding = EdgeInsets.fromLTRB(16, 16, 16, 100);

  @override
  Widget build(BuildContext context) {
    // Recupera gli slot generati dal planner.
    final slots = profile.studyPlan;

    return ListView(
      padding: _padding,
      children: slots.isEmpty
          ? const [
              // Mostra un messaggio se il calendario non esiste.
              EmptyState(
                icon: Icons.calendar_month_outlined,
                title: 'Calendario vuoto',
                subtitle:
                    'Compila il questionario nella sezione Planner per generare il piano settimanale.',
              ),
            ]
          : [
              const GradientHeader(
                icon: Icons.calendar_month,
                title: 'Calendario di studio',
                subtitle: 'Distribuzione settimanale generata dal planner.',
              ),
              const SizedBox(height: 18),

              // Mostra una card per ogni sessione di studio.
              ...slots.map((slot) => _StudySlotCard(slot: slot)),
            ],
    );
  }
}

// Card che rappresenta una singola sessione di studio.
class _StudySlotCard extends StatelessWidget {
  const _StudySlotCard({
    required this.slot,
  });

  final StudySlot slot;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.zero,
      child: ListTile(
        isThreeLine: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withValues(alpha: 0.12),
          child: Text(
            slot.day[0],
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        title: Text(
          slot.day,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        subtitle: Text(
          '${slot.examName}\n${slot.activity}',
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: _HourBadge(hours: slot.hours),
      ),
    );
  }
}

// Etichetta che mostra la durata dello slot.
class _HourBadge extends StatelessWidget {
  const _HourBadge({
    required this.hours,
  });

  final double hours;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '${hours}h',
        style: const TextStyle(
          fontWeight: FontWeight.w900,
          color: AppColors.primary,
        ),
      ),
    );
  }
}