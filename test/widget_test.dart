// Teste de fumaça básico: garante que o app sobe mostrando a coleção.
import 'package:flutter_test/flutter_test.dart';

import 'package:bichodex/main.dart';

void main() {
  testWidgets('App abre na tela de coleção', (WidgetTester tester) async {
    await tester.pumpWidget(const BichodexApp());
    expect(find.text('Minha coleção'), findsOneWidget);
  });
}
