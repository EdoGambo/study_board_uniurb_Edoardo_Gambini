import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_colors.dart';
import '../../core/app_links.dart';
import '../../domain/models.dart';
import '../../shared/widgets.dart';

// Firma della funzione usata per creare il profilo.
typedef RegisterCreateProfile = Future<void> Function({
  required String name,
  required String pin,
  required Curriculum curriculum,
  required String electiveOne,
  required String electiveTwo,
  required int currentYear,
  required String currentSemester,
});

// Form di registrazione guidato in più passaggi.
class RegisterForm extends StatefulWidget {
  const RegisterForm({
    super.key,
    required this.onCreate,
  });

  final RegisterCreateProfile onCreate;

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final name = TextEditingController();
  final pin = TextEditingController();
  final confirm = TextEditingController();

  int step = 0;
  int currentYear = 1;
  String currentSemester = 'I';
  Curriculum curriculum = Curriculum.quantum;

  bool recommended = true;
  String electiveOne = Electives.recommendedOne;
  String electiveTwo = Electives.recommendedTwo;

  @override
  void dispose() {
    // Libera i controller quando il form viene chiuso.
    name.dispose();
    pin.dispose();
    confirm.dispose();
    super.dispose();
  }

  // Mostra un messaggio temporaneo.
  void msg(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  // Controlla nome e PIN inseriti.
  bool validCredentials() {
    final cleanName = name.text.trim();
    final cleanPin = pin.text.trim();

    if (cleanName.isEmpty) return _fail('Inserisci il nome.');
    if (cleanPin.length < 4) return _fail('PIN minimo 4 caratteri.');
    if (cleanPin != confirm.text.trim()) return _fail('I PIN non coincidono.');

    return true;
  }

  // Mostra un errore e interrompe la validazione.
  bool _fail(String text) {
    msg(text);
    return false;
  }

  // Passa allo step successivo.
  void next() {
    if (step == 0 && !validCredentials()) return;
    setState(() => step++);
  }

  // Crea il profilo dopo i controlli finali.
  Future<void> submit() async {
    if (!validCredentials()) return;

    if (electiveOne == electiveTwo) {
      msg('Scegli due esami a scelta diversi.');
      return;
    }

    await widget.onCreate(
      name: name.text.trim(),
      pin: pin.text.trim(),
      curriculum: curriculum,
      electiveOne: electiveOne,
      electiveTwo: electiveTwo,
      currentYear: currentYear,
      currentSemester: currentSemester,
    );
  }

  // Apre un link esterno nel browser.
  Future<void> open(String url) {
    return launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(top: 22, bottom: 28),
      children: [
        StepIndicator(step: step),
        const SizedBox(height: 20),

        // Mostra il contenuto dello step corrente.
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: switch (step) {
            0 => _profileStep(),
            1 => _curriculumStep(),
            _ => _electivesStep(),
          },
        ),
        const SizedBox(height: 22),
        _actions(),
      ],
    );
  }

  // Primo step: dati personali e posizione accademica.
  Widget _profileStep() {
    return Column(
      key: const ValueKey('profile'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionTitle(
          'Crea profilo',
          'Inserisci dati di accesso e posizione accademica attuale.',
        ),
        AppInput(controller: name, label: 'Nome studente'),
        const SizedBox(height: 14),
        AppInput(
          controller: pin,
          label: 'PIN',
          obscure: true,
          number: true,
        ),
        const SizedBox(height: 14),
        AppInput(
          controller: confirm,
          label: 'Conferma PIN',
          obscure: true,
          number: true,
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<int>(
          initialValue: currentYear,
          decoration: const InputDecoration(
            labelText: 'Anno di corso attuale',
          ),
          items: const [
            DropdownMenuItem(value: 1, child: Text('1° anno')),
            DropdownMenuItem(value: 2, child: Text('2° anno')),
            DropdownMenuItem(value: 3, child: Text('3° anno')),
          ],
          onChanged: (value) {
            if (value != null) setState(() => currentYear = value);
          },
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          initialValue: currentSemester,
          decoration: const InputDecoration(
            labelText: 'Semestre attuale',
          ),
          items: const [
            DropdownMenuItem(value: 'I', child: Text('1° semestre')),
            DropdownMenuItem(value: 'II', child: Text('2° semestre')),
          ],
          onChanged: (value) {
            if (value != null) setState(() => currentSemester = value);
          },
        ),
      ],
    );
  }

  // Secondo step: scelta del curriculum.
  Widget _curriculumStep() {
    return Column(
      key: const ValueKey('curriculum'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionTitle(
          'Scegli percorso',
          'Il primo anno è comune; poi cambiano alcuni insegnamenti caratterizzanti.',
        ),
        ...Curriculum.values.map(
          (c) => CurriculumCard(
            curriculum: c,
            selected: curriculum == c,
            onTap: () => setState(() => curriculum = c),
          ),
        ),
        OutlinedButton.icon(
          onPressed: () => open(officialPlanUrl),
          icon: const Icon(Icons.open_in_new),
          label: const Text('Piano ufficiale UniUrb'),
        ),
      ],
    );
  }

  // Terzo step: scelta degli esami opzionali.
  Widget _electivesStep() {
    return Column(
      key: const ValueKey('electives'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionTitle(
          'Esami a scelta',
          'Puoi mantenere i consigliati o modificarli.',
        ),
        SwitchListTile(
          value: recommended,
          onChanged: (value) {
            setState(() {
              recommended = value;

              if (value) {
                electiveOne = Electives.recommendedOne;
                electiveTwo = Electives.recommendedTwo;
              }
            });
          },
          title: const Text('Usa opzionali consigliati'),
          subtitle: const Text(
            'Pensiero Computazionale + Umano Digitale',
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppColors.border),
          ),
        ),
        const SizedBox(height: 14),
        ElectiveDropdown(
          label: 'Primo esame a scelta',
          value: electiveOne,
          enabled: !recommended,
          onChanged: (value) => setState(() => electiveOne = value),
        ),
        const SizedBox(height: 14),
        ElectiveDropdown(
          label: 'Secondo esame a scelta',
          value: electiveTwo,
          enabled: !recommended,
          onChanged: (value) => setState(() => electiveTwo = value),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: () => open(teachingsUrl),
          icon: const Icon(Icons.open_in_new),
          label: const Text('Catalogo UniUrb'),
        ),
      ],
    );
  }

  // Pulsanti per avanzare, tornare indietro o creare il profilo.
  Widget _actions() {
    return Row(
      children: [
        if (step > 0)
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => setState(() => step--),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Indietro'),
            ),
          ),
        if (step > 0) const SizedBox(width: 12),
        Expanded(
          child: BigButton(
            icon: step == 2 ? Icons.check : Icons.arrow_forward,
            label: step == 2 ? 'Crea profilo' : 'Continua',
            onPressed: step == 2 ? submit : next,
          ),
        ),
      ],
    );
  }
}

// Mostra graficamente lo stato della registrazione.
class StepIndicator extends StatelessWidget {
  const StepIndicator({
    super.key,
    required this.step,
  });

  final int step;

  @override
  Widget build(BuildContext context) {
    const labels = ['Profilo', 'Percorso', 'Esami'];

    return Row(
      children: List.generate(labels.length, (index) {
        final active = index <= step;

        return Expanded(
          child: Container(
            margin: EdgeInsets.only(
              right: index == labels.length - 1 ? 0 : 8,
            ),
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              color: active
                  ? const Color(0xFFEFF6FF)
                  : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: active ? AppColors.primary : AppColors.border,
              ),
            ),
            child: Text(
              labels[index],
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight:
                    index == step ? FontWeight.w800 : FontWeight.w500,
                color:
                    active ? AppColors.primaryDark : AppColors.muted,
              ),
            ),
          ),
        );
      }),
    );
  }
}

// Card selezionabile che rappresenta un curriculum.
class CurriculumCard extends StatelessWidget {
  const CurriculumCard({
    super.key,
    required this.curriculum,
    required this.selected,
    required this.onTap,
  });

  final Curriculum curriculum;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      radius: 22,
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: selected
                ? const LinearGradient(
                    colors: [
                      Color(0xFFEFF6FF),
                      Color(0xFFF5F3FF),
                    ],
                  )
                : null,
            border: Border.all(
              color:
                  selected ? AppColors.primary : Colors.transparent,
              width: selected ? 2 : 0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GradientIcon(icon: curriculum.icon),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      curriculum.short,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  if (selected)
                    const Icon(
                      Icons.check_circle,
                      color: AppColors.primary,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                curriculum.desc,
                style: const TextStyle(
                  color: AppColors.muted,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: curriculum.focus
                    .map((focus) => MiniPill(label: focus))
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Menu a tendina per scegliere un esame opzionale.
class ElectiveDropdown extends StatelessWidget {
  const ElectiveDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final String label;
  final String value;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: Electives.list
          .map(
            (e) => DropdownMenuItem(
              value: e.name,
              child: Text('${e.name} • ${e.cfu} CFU'),
            ),
          )
          .toList(),
      onChanged: enabled
          ? (value) {
              if (value != null) onChanged(value);
            }
          : null,
    );
  }
}