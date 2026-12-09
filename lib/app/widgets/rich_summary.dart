import 'package:material_ui/material_ui.dart';

/// Renders Wikipedia's lead text, which uses a little HTML (`<b>`, `<i>`),
/// as styled text. Other tags are dropped.
class RichSummary extends StatelessWidget {
  const new(this.html, {super.key, this.style});

  final String html;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Text.rich(TextSpan(children: spans(html)), style: style);

  static final _tag = RegExp('<(/?)([a-zA-Z][a-zA-Z0-9]*)[^>]*>');

  static List<InlineSpan> spans(String html) {
    final result = <InlineSpan>[];
    var bold = 0;
    var italic = 0;
    var index = 0;
    void add(String text) {
      if (text.isEmpty) return;
      result.add(
        TextSpan(
          text: decodeEntities(text),
          style: TextStyle(
            fontWeight: bold > 0 ? FontWeight.w600 : null,
            fontStyle: italic > 0 ? FontStyle.italic : null,
          ),
        ),
      );
    }

    for (final match in _tag.allMatches(html)) {
      add(html.substring(index, match.start));
      final closing = match[1] == '/';
      switch (match[2]!.toLowerCase()) {
        case 'b' || 'strong':
          bold = (bold + (closing ? -1 : 1)).clamp(0, 9);
        case 'i' || 'em':
          italic = (italic + (closing ? -1 : 1)).clamp(0, 9);
        case 'br':
          add('\n');
        case 'p' when closing:
          add('\n\n');
      }
      index = match.end;
    }
    add(html.substring(index));
    return result;
  }

  static String decodeEntities(String text) => text
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&apos;', "'")
      .replaceAll('&amp;', '&');
}
