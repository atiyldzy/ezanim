import 'package:flutter/material.dart';

/// Renders AI responses cleanly with basic Markdown (**bold**, *italic*,
/// headings, and bullet lists) inside a selectable text widget.
class FormattedAiText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final Color? boldColor;

  const FormattedAiText({
    super.key,
    required this.text,
    required this.style,
    this.boldColor,
  });

  @override
  Widget build(BuildContext context) {
    return SelectableText.rich(
      TextSpan(
        style: style,
        children: _parseDocument(text),
      ),
    );
  }

  List<InlineSpan> _parseDocument(String input) {
    final spans = <InlineSpan>[];
    final lines = input.split('\n');

    for (var i = 0; i < lines.length; i++) {
      var line = lines[i];
      var isHeading = false;

      final headingMatch = RegExp(r'^\s{0,3}#{1,4}\s+(.*)$').firstMatch(line);
      if (headingMatch != null) {
        isHeading = true;
        line = headingMatch.group(1) ?? '';
      } else {
        line = line.replaceFirst(RegExp(r'^(\s*)[-*]\s+'), r'$1• ');
      }

      if (isHeading) {
        final headingStyle = style.copyWith(
          fontWeight: FontWeight.bold,
          fontSize: (style.fontSize ?? 13.5) + 1.5,
          color: boldColor ?? style.color,
        );
        spans.addAll(_parseInline(line, headingStyle));
      } else {
        spans.addAll(_parseInline(line, style));
      }

      if (i < lines.length - 1) {
        spans.add(const TextSpan(text: '\n'));
      }
    }

    return spans;
  }

  List<InlineSpan> _parseInline(String line, TextStyle baseStyle) {
    final spans = <InlineSpan>[];
    final tokenRegex = RegExp(r'\*\*(.+?)\*\*|\*([^\*\n]+?)\*');
    var lastEnd = 0;

    for (final match in tokenRegex.allMatches(line)) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(text: line.substring(lastEnd, match.start), style: baseStyle));
      }

      final boldText = match.group(1);
      final italicText = match.group(2);
      if (boldText != null) {
        spans.add(
          TextSpan(
            text: boldText,
            style: baseStyle.copyWith(
              fontWeight: FontWeight.bold,
              color: boldColor ?? baseStyle.color,
            ),
          ),
        );
      } else if (italicText != null) {
        spans.add(
          TextSpan(
            text: italicText,
            style: baseStyle.copyWith(fontStyle: FontStyle.italic),
          ),
        );
      }

      lastEnd = match.end;
    }

    if (lastEnd < line.length) {
      spans.add(TextSpan(text: line.substring(lastEnd), style: baseStyle));
    }

    return spans;
  }
}
