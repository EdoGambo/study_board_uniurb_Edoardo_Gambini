import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../data/repo.dart';
import '../../domain/models.dart';
import '../../shared/widgets.dart';

// Form per accedere a un profilo già salvato.
class LoginForm extends StatefulWidget {
  const LoginForm({
    super.key,
    required this.profiles,
    required this.repo,
    required this.onSignIn,
  });

  final List<UserProfile> profiles;
  final Repo repo;
  final Future<void> Function(UserProfile profile) onSignIn;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final pin = TextEditingController();
  UserProfile? selected;

  @override
  void initState() {
    super.initState();

    // Seleziona il primo profilo disponibile.
    selected = widget.profiles.isEmpty ? null : widget.profiles.first;
  }

  @override
  void dispose() {
    // Libera il controller quando il widget viene rimosso.
    pin.dispose();
    super.dispose();
  }

  // Mostra un messaggio temporaneo.
  void msg(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  // Verifica il PIN e avvia l'accesso.
  Future<void> submit() async {
    final profile = selected;

    if (profile == null) {
      msg('Nessun profilo disponibile.');
      return;
    }

    if (!widget.repo.checkPin(profile, pin.text.trim())) {
      msg('PIN non corretto.');
      return;
    }

    await widget.onSignIn(profile);
  }

  @override
  Widget build(BuildContext context) {
    // Mostra un messaggio se non esistono profili.
    if (widget.profiles.isEmpty) {
      return const Center(
        child: Text(
          'Nessun profilo salvato.\nRegistrati per iniziare.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.only(top: 28, bottom: 24),
      children: [
        // Permette di scegliere il profilo da usare.
        DropdownButtonFormField<UserProfile>(
          initialValue: selected,
          decoration: const InputDecoration(labelText: 'Profilo'),
          items: widget.profiles.map((profile) {
            return DropdownMenuItem(
              value: profile,
              child: Text('${profile.name} — ${profile.curriculum.short}'),
            );
          }).toList(),
          onChanged: (value) => setState(() => selected = value),
        ),
        const SizedBox(height: 16),

        // Campo per inserire il PIN.
        AppInput(
          controller: pin,
          label: 'PIN',
          obscure: true,
          number: true,
        ),
        const SizedBox(height: 24),

        // Pulsante che avvia la verifica delle credenziali.
        BigButton(
          icon: Icons.lock_open,
          label: 'Accedi alla dashboard',
          onPressed: submit,
        ),
      ],
    );
  }
}