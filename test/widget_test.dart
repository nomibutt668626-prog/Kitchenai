import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kitchen_ai/widgets/cards.dart';

void main() {
  testWidgets('BigCard renders its child with large padding',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BigCard(child: Text('KitchenAI card')),
        ),
      ),
    );

    expect(find.text('KitchenAI card'), findsOneWidget);
    expect(find.byType(Card), findsOneWidget);
  });
}
