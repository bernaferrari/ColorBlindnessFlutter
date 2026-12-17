import 'package:material_ui/material_ui.dart';
import 'package:syntax_highlight_lite/syntax_highlight_lite.dart' as syntax;

import '../studio_model.dart';

/// Selectable code using the Dart TextMate grammar and its dark theme.
class const DartCodeView({super.key, required final String code})
    extends StatelessWidget {
  static final _highlighter = _loadDart();

  static Future<syntax.Highlighter> _loadDart() async {
    await syntax.Highlighter.initialize(['dart']);
    return syntax.Highlighter(
      language: 'dart',
      theme: await syntax.HighlighterTheme.loadDarkTheme(),
    );
  }

  static TextSpan _span(syntax.TextSpan token) {
    final style = token.style;
    return TextSpan(
      text: token.text,
      style: style == null
          ? null
          : TextStyle(
              color: Color(style.foreground.argb),
              fontStyle: style.italic ? FontStyle.italic : null,
              fontWeight: style.bold ? FontWeight.bold : null,
              decoration: style.underline ? TextDecoration.underline : null,
            ),
      children: token.children.isEmpty
          ? null
          : token.children.map(_span).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: FutureBuilder<syntax.Highlighter>(
        future: _highlighter,
        builder: (context, snapshot) {
          final tokens = snapshot.data?.highlight(code);
          return SelectableText.rich(
            TextSpan(
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12.5,
                height: 1.55,
                color: StudioColors.codeInk,
              ),
              children:
                  tokens?.children.map(_span).toList() ??
                  [TextSpan(text: code)],
            ),
          );
        },
      ),
    );
  }
}
