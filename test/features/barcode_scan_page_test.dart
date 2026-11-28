import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:granja_azul/features/inventory/barcode/barcode_scan_page.dart';

void main() {
  Future<ValueNotifier<String?>> open(WidgetTester tester) async {
    final result = ValueNotifier<String?>('sin resultado');
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result.value = await Navigator.of(context)
                .push<String>(
                  MaterialPageRoute(builder: (_) => const BarcodeScanPage()),
                ),
            child: const Text('abrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('el código escrito a mano se valida y se devuelve normalizado', (
    tester,
  ) async {
    final result = await open(tester);
    await tester.enterText(find.byKey(const ValueKey('manual-code')), '123');
    await tester.tap(find.byKey(const ValueKey('manual-code-ok')));
    await tester.pump();
    expect(find.textContaining('no válido'), findsOneWidget);
    expect(result.value, 'sin resultado');

    await tester.enterText(
      find.byKey(const ValueKey('manual-code')),
      '750 1055 363056',
    );
    await tester.tap(find.byKey(const ValueKey('manual-code-ok')));
    await tester.pumpAndSettle();
    expect(result.value, '7501055363056');
  });

  testWidgets('cancelar devuelve null y se puede volver a abrir', (
    tester,
  ) async {
    final result = await open(tester);
    await tester.tap(find.byKey(const ValueKey('scan-cancel')));
    await tester.pumpAndSettle();
    expect(result.value, isNull);
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.byType(BarcodeScanPage), findsOneWidget);
  });
}
