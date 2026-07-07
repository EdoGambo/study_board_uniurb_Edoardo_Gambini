import 'package:flutter/material.dart';

import '../../data/repo.dart';
import '../../domain/models.dart';
import '../../shared/widgets.dart';
import 'auth_intro.dart';
import 'login_form.dart';
import 'register_form.dart';

// Firma della funzione usata per creare un nuovo profilo.
typedef CreateProfile = Future<void> Function({
  required String name,
  required String pin,
  required Curriculum curriculum,
  required String electiveOne,
  required String electiveTwo,
  required int currentYear,
  required String currentSemester,
});

// Pagina che gestisce accesso e registrazione.
class AuthPage extends StatelessWidget {
  const AuthPage({
    super.key,
    required this.profiles,
    required this.repo,
    required this.onCreate,
    required this.onSignIn,
  });

  final List<UserProfile> profiles;
  final Repo repo;
  final CreateProfile onCreate;
  final Future<void> Function(UserProfile profile) onSignIn;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      // Gestisce le due schede: accesso e registrazione.
      length: 2,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFEFF6FF),
                Color(0xFFF8FAFC),
                Color(0xFFF5F3FF),
              ],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: LayoutBuilder(
                    builder: (_, constraints) {
                      final panel = AuthPanel(
                        profiles: profiles,
                        repo: repo,
                        onCreate: onCreate,
                        onSignIn: onSignIn,
                      );

                      // Adatta il layout alla larghezza disponibile.
                      return constraints.maxWidth >= 850
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Expanded(child: AuthIntro()),
                                const SizedBox(width: 36),
                                Expanded(child: panel),
                              ],
                            )
                          : Column(
                              children: [
                                const AuthIntro(),
                                const SizedBox(height: 32),
                                panel,
                              ],
                            );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Pannello che contiene i form di accesso e registrazione.
class AuthPanel extends StatelessWidget {
  const AuthPanel({
    super.key,
    required this.profiles,
    required this.repo,
    required this.onCreate,
    required this.onSignIn,
  });

  final List<UserProfile> profiles;
  final Repo repo;
  final CreateProfile onCreate;
  final Future<void> Function(UserProfile profile) onSignIn;

  @override
  Widget build(BuildContext context) {
    // Adatta l'altezza del pannello alla finestra.
    final height =
        (MediaQuery.sizeOf(context).height - 220).clamp(430.0, 720.0);

    return GlassCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const TabBar(
              dividerColor: Colors.transparent,
              indicatorSize: TabBarIndicatorSize.tab,
              indicator: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
              tabs: [
                Tab(icon: Icon(Icons.login), text: 'Accedi'),
                Tab(icon: Icon(Icons.person_add), text: 'Registrati'),
              ],
            ),
          ),
          SizedBox(
            height: height,
            // Mostra il form associato alla scheda selezionata.
            child: TabBarView(
              children: [
                LoginForm(
                  profiles: profiles,
                  repo: repo,
                  onSignIn: onSignIn,
                ),
                RegisterForm(onCreate: onCreate),
              ],
            ),
          ),
        ],
      ),
    );
  }
}