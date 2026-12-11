import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:material_ui/material_ui.dart';

class CollapsibleText extends StatefulWidget {
  const CollapsibleText(
    this.text, {
    this.collapsedMaxLines = 2,
    this.style,
    super.key,
  }) : assert(collapsedMaxLines > 0);

  final String text;
  final int collapsedMaxLines;
  final TextStyle? style;

  @override
  State<CollapsibleText> createState() => _CollapsibleTextState();
}

class _CollapsibleTextState extends State<CollapsibleText> {
  bool _expanded = false;
  late final _toggle = TapGestureRecognizer()
    ..onTap = () => setState(() => _expanded = !_expanded);

  @override
  void didUpdateWidget(CollapsibleText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) _expanded = false;
  }

  @override
  void dispose() {
    _toggle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final defaults = DefaultTextStyle.of(context);
    var style = defaults.style.merge(widget.style);
    if (MediaQuery.boldTextOf(context)) {
      style = style.copyWith(fontWeight: FontWeight.bold);
    }
    final color = style.color ?? Theme.of(context).colorScheme.onSurface;
    final toggleStyle = TextStyle(
      color: color.withValues(alpha: color.a * 0.7),
      decoration: TextDecoration.none,
    );
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final locale = Localizations.maybeLocaleOf(context);
    final align = defaults.textAlign ?? TextAlign.start;

    return LayoutBuilder(
      builder: (context, constraints) {
        final fullText = TextSpan(text: widget.text, style: style);
        final painter = TextPainter(
          textDirection: direction,
          textScaler: scaler,
          locale: locale,
          textAlign: align,
          maxLines: widget.collapsedMaxLines,
        );

        bool fits(TextSpan span) {
          painter
            ..text = span
            ..layout(maxWidth: constraints.maxWidth);
          return !painter.didExceedMaxLines;
        }

        final canExpand = !fits(fullText);
        final TextSpan display;
        if (!canExpand) {
          display = fullText;
        } else {
          final toggle = TextSpan(
            text: _expanded ? 'less' : 'more',
            style: toggleStyle,
            recognizer: _toggle,
            mouseCursor: SystemMouseCursors.click,
          );
          if (_expanded) {
            display = TextSpan(
              text: '${widget.text}\u00a0',
              style: style,
              children: [toggle],
            );
          } else {
            // Reserve room for the ellipsis and toggle while measuring the visible prefix.
            final offsets = [0];
            for (final character in widget.text.characters) {
              offsets.add(offsets.last + character.length);
            }

            TextSpan shortened(int count) => TextSpan(
              text:
                  '${widget.text.substring(0, offsets[count]).trimRight()}…\u00a0',
              style: style,
              children: [toggle],
            );

            var lower = 0;
            var upper = offsets.length - 1;
            while (lower < upper) {
              final middle = (lower + upper + 1) ~/ 2;
              if (fits(shortened(middle))) {
                lower = middle;
              } else {
                upper = middle - 1;
              }
            }
            display = shortened(lower);
          }
        }
        painter.dispose();

        return RichText(
          text: display,
          textDirection: direction,
          textScaler: scaler,
          locale: locale,
          textAlign: align,
        );
      },
    );
  }
}
