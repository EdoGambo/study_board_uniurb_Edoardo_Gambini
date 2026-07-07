import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/app_colors.dart';

// Sezione introduttiva animata della pagina di autenticazione.
class AuthIntro extends StatefulWidget {
  const AuthIntro({super.key});

  @override
  State<AuthIntro> createState() => _AuthIntroState();
}

class _AuthIntroState extends State<AuthIntro> {
  int index = 0;
  Timer? timer;

  // Contenuti mostrati a rotazione.
  static const items = [
    TechScene(
      Icons.hub,
      'Organizza il percorso',
      'Una vista operativa per capire cosa hai fatto, cosa manca e cosa preparare.',
      AppColors.primary,
      AppColors.violet,
    ),
    TechScene(
      Icons.auto_graph,
      'Pianifica con criterio',
      'Il planner valuta carico, CFU, sessione e tempo disponibile prima di generare lo studio.',
      AppColors.cyan,
      AppColors.primary,
    ),
    TechScene(
      Icons.terminal,
      'Studia in modo misurabile',
      'Stato degli esami, media, crediti e calendario diventano dati leggibili e aggiornabili.',
      AppColors.violet,
      AppColors.primaryDark,
    ),
  ];

  @override
  void initState() {
    super.initState();

    // Cambia automaticamente scena ogni quattro secondi.
    timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted) setState(() => index = (index + 1) % items.length);
    });
  }

  @override
  void dispose() {
    // Interrompe il timer quando il widget viene rimosso.
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scene = items[index];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Anima il passaggio tra le diverse scene.
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 650),
          child: TechVisualCard(
            key: ValueKey(scene.title),
            scene: scene,
          ),
        ),
        const SizedBox(height: 28),
        const Text(
          'StudyBoard UniUrb',
          style: TextStyle(
            fontSize: 42,
            height: 1.05,
            fontWeight: FontWeight.w900,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Un planner accademico personale che trasforma esami, CFU e disponibilità settimanale in una strategia concreta di studio e avanzamento.',
          style: TextStyle(
            fontSize: 18,
            height: 1.45,
            color: AppColors.muted,
          ),
        ),
      ],
    );
  }
}

// Modello dei contenuti grafici mostrati a rotazione.
class TechScene {
  const TechScene(this.icon, this.title, this.subtitle, this.a, this.b);

  final IconData icon;
  final String title;
  final String subtitle;
  final Color a;
  final Color b;
}

// Card grafica che visualizza una singola scena.
class TechVisualCard extends StatelessWidget {
  const TechVisualCard({
    super.key,
    required this.scene,
  });

  final TechScene scene;

  Color white(double alpha) => Colors.white.withValues(alpha: alpha);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 255,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(34),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scene.a, scene.b, const Color(0xFF020617)],
        ),
        boxShadow: [
          BoxShadow(
            color: scene.a.withValues(alpha: 0.24),
            blurRadius: 34,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Stack(
        children: [
          _CirclePositioned(
            right: -40,
            top: -35,
            size: 170,
            color: white(0.12),
          ),
          _CirclePositioned(
            left: -38,
            bottom: -50,
            size: 165,
            color: white(0.08),
          ),
          Positioned(
            right: 28,
            bottom: 30,
            child: Opacity(
              opacity: 0.35,
              child: Icon(Icons.memory, size: 92, color: white(0.72)),
            ),
          ),

          // Disegna griglia e collegamenti sullo sfondo.
          Positioned.fill(child: CustomPaint(painter: TechGridPainter())),

          Padding(
            padding: const EdgeInsets.all(26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: white(0.16),
                  child: Icon(scene.icon, color: Colors.white, size: 34),
                ),
                const Spacer(),
                Text(
                  scene.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  scene.subtitle,
                  style: TextStyle(
                    color: white(0.82),
                    height: 1.35,
                    fontSize: 15.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Cerchio decorativo posizionato liberamente nella card.
class _CirclePositioned extends StatelessWidget {
  const _CirclePositioned({
    this.left,
    this.right,
    this.top,
    this.bottom,
    required this.size,
    required this.color,
  });

  final double? left;
  final double? right;
  final double? top;
  final double? bottom;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      bottom: bottom,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

// Disegna la griglia tecnica e i nodi decorativi.
class TechGridPainter extends CustomPainter {
  static Color white(double alpha) => Colors.white.withValues(alpha: alpha);

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = white(0.08)
      ..strokeWidth = 1;

    for (double x = 0; x < size.width; x += 34) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }

    for (double y = 0; y < size.height; y += 34) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }

    final points = [
      Offset(size.width * 0.18, size.height * 0.25),
      Offset(size.width * 0.42, size.height * 0.36),
      Offset(size.width * 0.66, size.height * 0.22),
      Offset(size.width * 0.78, size.height * 0.58),
      Offset(size.width * 0.35, size.height * 0.68),
    ];

    final connection = Paint()
      ..color = white(0.08)
      ..strokeWidth = 2;

    for (var i = 0; i < points.length - 1; i++) {
      canvas.drawLine(points[i], points[i + 1], connection);
    }

    final node = Paint()..color = white(0.22);

    for (final point in points) {
      canvas.drawCircle(point, 4.5, node);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}