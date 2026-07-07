import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:study_board/shared/widgets.dart';

void main() {
  // Verifica il funzionamento base del widget AppInput.
  testWidgets('AppInput smoke test', (WidgetTester tester) async {
    final controller = TextEditingController();

    // Costruisce il widget dentro una struttura Material minima.
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppInput(
            controller: controller,
            label: 'Nome studente',
          ),
        ),
      ),
    );

    // Controlla che l'etichetta sia visibile.
    expect(find.text('Nome studente'), findsOneWidget);

    // Simula l'inserimento di testo nel campo.
    await tester.enterText(find.byType(TextField), 'Edoardo');
    await tester.pump();

    // Verifica che il controller contenga il testo inserito.
    expect(controller.text, 'Edoardo');

    // Libera il controller al termine del test.
    controller.dispose();
  });
}