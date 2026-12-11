import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tourbillon/collapsible_text.dart';

void main() {
  testWidgets('truncates at two lines and toggles the full text', (tester) async {
    const explanation = 'First line\nSecond line\nThird line';
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: CollapsibleText(explanation))),
    );

    final text = find.text(explanation);
    expect(tester.widget<Text>(text).maxLines, 2);
    expect(tester.widget<Text>(text).overflow, TextOverflow.ellipsis);
    await tester.tap(find.widgetWithText(TextButton, 'More'));
    await tester.pump();

    expect(tester.widget<Text>(text).maxLines, isNull);
    await tester.tap(find.widgetWithText(TextButton, 'Less'));
    await tester.pump();

    expect(tester.widget<Text>(text).maxLines, 2);
    expect(find.widgetWithText(TextButton, 'More'), findsOneWidget);
  });

  testWidgets('hides the toggle when text fits the configured limit', (tester) async {
    const explanation = 'First line\nSecond line\nThird line';
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: CollapsibleText(explanation, collapsedMaxLines: 3)),
      ),
    );

    expect(tester.widget<Text>(find.text(explanation)).maxLines, 3);
    expect(find.byType(TextButton), findsNothing);
  });
}
