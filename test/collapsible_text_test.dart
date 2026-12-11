import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tourbillon/collapsible_text.dart';

void main() {
  testWidgets('keeps the more link and ellipsis on the last visible line', (
    tester,
  ) async {
    const explanation = 'First line Second line Third line Fourth line';
    const style = TextStyle(color: Colors.black, fontSize: 14);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 180,
            child: CollapsibleText(explanation, style: style),
          ),
        ),
      ),
    );

    final text = find.descendant(
      of: find.byType(CollapsibleText),
      matching: find.byType(RichText),
    );
    final more = find.textRange.ofSubstring('more');
    final less = find.textRange.ofSubstring('less');
    final paragraph = tester.renderObject<RenderParagraph>(text);
    final collapsed = paragraph.text.toPlainText();
    final ellipsis = collapsed.indexOf('…');
    expect(collapsed, endsWith('…\u00a0more'));
    expect(
      paragraph
          .getBoxesForSelection(
            TextSelection(baseOffset: 0, extentOffset: ellipsis),
          )
          .map((box) => box.top)
          .toSet(),
      hasLength(2),
    );
    expect(
      paragraph
          .getBoxesForSelection(
            TextSelection(
              baseOffset: ellipsis - 1,
              extentOffset: collapsed.length,
            ),
          )
          .map((box) => box.top)
          .toSet(),
      hasLength(1),
    );

    final toggle = (paragraph.text as TextSpan).children!.single as TextSpan;
    expect(toggle.style!.color!.a, lessThan(Colors.black.a));
    expect(toggle.style!.decoration, TextDecoration.none);
    expect(find.byType(TextButton), findsNothing);

    await tester.tapOnText(more);
    await tester.pump();
    expect(
      tester.widget<RichText>(text).text.toPlainText(),
      '$explanation\u00a0less',
    );

    await tester.tapOnText(less);
    await tester.pump();
    expect(tester.widget<RichText>(text).text.toPlainText(), collapsed);
  });

  testWidgets('hides the toggle when text fits the configured limit', (
    tester,
  ) async {
    const explanation = 'First line\nSecond line\nThird line';
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CollapsibleText(explanation, collapsedMaxLines: 3),
        ),
      ),
    );

    expect(find.text(explanation, findRichText: true), findsOneWidget);
    expect(find.textRange.ofSubstring('more'), findsNothing);
  });
}
