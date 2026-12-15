import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widget_wars/main.dart';

void main() {
  testWidgets('Activation updates the readout and reset clears it', (
    tester,
  ) async {
    await tester.pumpWidget(const WidgetWarsApp());
    expect(find.text('0 / 5'), findsOneWidget);
    expect(find.text('Activations: 0'), findsOneWidget);

    await tester.tap(find.text('Activate'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 5'), findsOneWidget);
    expect(find.text('Activations: 1'), findsOneWidget);

    await tester.tap(find.text('Reset output'));
    await tester.pumpAndSettle();
    expect(find.text('0 / 5'), findsOneWidget);
    expect(find.text('Activations: 0'), findsOneWidget);
  });

  testWidgets('Output stops at the limit', (tester) async {
    await tester.pumpWidget(const WidgetWarsApp());
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.text('Activate'));
      await tester.pumpAndSettle();
    }
    expect(find.text('5 / 5'), findsOneWidget);
    expect(find.text('At limit'), findsOneWidget);
    await tester.tap(find.text('At limit'));
    await tester.pumpAndSettle();
    expect(find.text('Activations: 5'), findsOneWidget);
  });

  testWidgets('Theme toggle preserves screen state', (tester) async {
    await tester.pumpWidget(const WidgetWarsApp());
    await tester.tap(find.text('Activate'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Switch to dark theme'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Switch to light theme'), findsOneWidget);
    expect(find.text('1 / 5'), findsOneWidget);
    final context = tester.element(find.byType(LabScreen));
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  testWidgets('Canceled press does not activate', (tester) async {
    await tester.pumpWidget(const WidgetWarsApp());
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Activate')),
    );
    await tester.pump(const Duration(milliseconds: 150));
    await gesture.cancel();
    await tester.pumpAndSettle();
    expect(find.text('0 / 5'), findsOneWidget);
    expect(find.text('Activations: 0'), findsOneWidget);
  });
}
