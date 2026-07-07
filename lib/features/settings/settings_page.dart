import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../domain/models.dart';
import '../../shared/widgets.dart';

// Pagina per gestire profilo, posizione accademica e logout.
class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.profile,
    required this.onUpdate,
    required this.onLogout,
  });

  final UserProfile profile;
  final ValueChanged<UserProfile> onUpdate;
  final Future<void> Function() onLogout;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // Valori modificabili inizializzati dal profilo.
  late int selectedYear = widget.profile.currentYear;
  late String selectedSemester = widget.profile.currentSemester;

  // Verifica se anno o semestre sono stati modificati.
  bool get hasChanges {
    return selectedYear != widget.profile.currentYear ||
        selectedSemester != widget.profile.currentSemester;
  }

  // Mostra un messaggio temporaneo.
  void msg(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  // Salva la nuova posizione accademica.
  void saveAcademicPosition() {
    widget.onUpdate(
      widget.profile.copy(
        currentYear: selectedYear,
        currentSemester: selectedSemester,
      ),
    );

    msg('Posizione accademica aggiornata.');
  }

  // Chiede conferma prima di uscire dal profilo.
  Future<void> confirmLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Uscire dal profilo?'),
        content: const Text(
          'Tornerai alla schermata di accesso. I dati salvati resteranno disponibili sul dispositivo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annulla'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Esci'),
          ),
        ],
      ),
    );

    if (ok == true) await widget.onLogout();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const GradientHeader(
          icon: Icons.settings,
          title: 'Impostazioni',
          subtitle: 'Gestisci profilo, percorso e dati locali.',
        ),
        const SizedBox(height: 18),
        _profileCard(),
        const SizedBox(height: 12),
        _academicPositionCard(),
        const SizedBox(height: 12),
        _electivesCard(),
        const SizedBox(height: 12),
        _privacyCard(),
        const SizedBox(height: 24),
        BigButton(
          icon: Icons.logout,
          label: 'Esci dal profilo',
          onPressed: confirmLogout,
        ),
      ],
    );
  }

  // Mostra nome e curriculum del profilo.
  Widget _profileCard() {
    return AppCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.person)),
        title: Text(
          widget.profile.name,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(widget.profile.curriculum.title),
      ),
    );
  }

  // Sezione per modificare anno e semestre.
  Widget _academicPositionCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle(
            'Posizione accademica',
            'Aggiorna anno e semestre corrente. Il Planner userà questi dati per mostrare solo gli esami realmente affrontabili.',
          ),
          _yearDropdown(),
          const SizedBox(height: 14),
          _semesterDropdown(),
          const SizedBox(height: 18),
          _currentPositionInfo(),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: hasChanges ? saveAcademicPosition : null,
              icon: const Icon(Icons.save),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Salva posizione accademica',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Menu per scegliere l'anno corrente.
  Widget _yearDropdown() {
    return DropdownButtonFormField<int>(
      initialValue: selectedYear,
      decoration: const InputDecoration(labelText: 'Anno di corso attuale'),
      items: const [
        DropdownMenuItem(value: 1, child: Text('1° anno')),
        DropdownMenuItem(value: 2, child: Text('2° anno')),
        DropdownMenuItem(value: 3, child: Text('3° anno')),
      ],
      onChanged: (value) {
        if (value != null) setState(() => selectedYear = value);
      },
    );
  }

  // Menu per scegliere il semestre corrente.
  Widget _semesterDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: selectedSemester,
      decoration: const InputDecoration(labelText: 'Semestre attuale'),
      items: const [
        DropdownMenuItem(value: 'I', child: Text('1° semestre')),
        DropdownMenuItem(value: 'II', child: Text('2° semestre')),
      ],
      onChanged: (value) {
        if (value != null) setState(() => selectedSemester = value);
      },
    );
  }

  // Mostra la posizione accademica attualmente salvata.
  Widget _currentPositionInfo() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Attuale: ${widget.profile.currentYear}° anno · ${widget.profile.currentSemester}° semestre',
              style: const TextStyle(
                color: AppColors.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Mostra gli esami opzionali scelti.
  Widget _electivesCard() {
    return AppCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.menu_book)),
        title: const Text(
          'Esami a scelta',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          '${widget.profile.electiveOne}\n${widget.profile.electiveTwo}',
        ),
      ),
    );
  }

  // Mostra le informazioni sulla persistenza locale.
  Widget _privacyCard() {
    return const AppCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: CircleAvatar(child: Icon(Icons.privacy_tip_outlined)),
        title: Text(
          'Privacy locale',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          'Profilo salvato con Hive. PIN non salvato in chiaro.',
        ),
      ),
    );
  }
}