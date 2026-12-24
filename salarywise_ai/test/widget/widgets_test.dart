import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salarywise_ai/shared/widgets/amount_text.dart';
import 'package:salarywise_ai/shared/widgets/empty_state.dart';

void main() {
  testWidgets('AmountText renders formatted currency', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: AmountText(minorUnits: 250000, currencyCode: 'ETB'),
      ),
    ));
    expect(find.text('Br 2,500.00'), findsOneWidget);
  });

  testWidgets('AmountText shows signed negative values for expenses', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: AmountText(minorUnits: -15000, currencyCode: 'ETB', signed: true),
      ),
    ));
    expect(find.text('-Br 150.00'), findsOneWidget);
  });

  testWidgets('EmptyState shows title, subtitle and action', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: EmptyState(
          icon: Icons.receipt_long,
          title: 'No transactions',
          subtitle: 'Add your first record',
          action: FilledButton(onPressed: () {}, child: const Text('Add')),
        ),
      ),
    ));
    expect(find.text('No transactions'), findsOneWidget);
    expect(find.text('Add your first record'), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);
  });
}
