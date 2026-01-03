// Test básico de widget para FAMAQ
//
// Para ejecutar: flutter test

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:famaq/main.dart';

void main() {
  testWidgets('App se inicia correctamente', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: FamaqApp(),
      ),
    );

    // Verificar que el splash screen aparece
    await tester.pump();

    // La app debería iniciarse sin errores
    expect(tester.takeException(), isNull);
  });
}
