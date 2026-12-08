import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stepout_aluno/components/checkout_presentation.dart';

void main() {
  testWidgets('Payment summary remains readable at narrow and desktop widths',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for (final width in [320.0, 520.0, 1280.0]) {
      tester.view.physicalSize = Size(width, 1200);
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: CheckoutEntrance(
            child: CheckoutHeader(
                installments: 12,
                installmentAmount: 1234.56,
                total: 14814.72,
                onSelectCard: () {})),
      ))));
      await tester.pumpAndSettle();
      expect(find.textContaining('1.234,56'), findsOneWidget);
      expect(find.textContaining('14.814,72'), findsOneWidget);
      expect(tester.takeException(), isNull,
          reason: 'Overflow at width $width');
    }
  });

  testWidgets('Card selection invokes the existing method callback once',
      (tester) async {
    var selected = 0;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: SingleChildScrollView(
                child: CheckoutHeader(
      installments: 1,
      installmentAmount: 5,
      total: 5,
      onSelectCard: () => selected++,
    )))));
    await tester.tap(find.text('Cartão de crédito'));
    expect(selected, 1);
  });

  testWidgets('Reduced motion preference skips the entrance transition',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
        home: MediaQuery(
      data: MediaQueryData(disableAnimations: true),
      child: CheckoutEntrance(child: Text('Pagamento')),
    )));
    expect(find.text('Pagamento'), findsOneWidget);
    expect(find.byType(TweenAnimationBuilder<double>), findsNothing);
  });
}
