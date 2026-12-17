import 'package:highlight/highlight_core.dart' as syntax;
import 'package:highlight/languages/dart.dart' as language;
import 'package:material_ui/material_ui.dart';

import '../studio_model.dart';

/// Renders a Dart snippet with clean, selectable token syntax highlighting.
class const DartCodeView({super.key, required final String code})
    extends StatelessWidget {
  static final _dart = syntax.Highlight()
    ..registerLanguage('dart', language.dart);
  static const _colors = {
    'keyword': Color(0xFFC4B5FD),
    'number': Color(0xFFFCA5A5),
    'built_in': Color(0xFF7DD3FC),
    'string': Color(0xFF99F6E4),
    'comment': Color(0xFF94A3B8),
  };

  static TextSpan _span(syntax.Node node) => TextSpan(
    text: node.value,
    style: TextStyle(color: _colors[node.className]),
    children: node.children?.map(_span).toList(),
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: SelectableText.rich(
        TextSpan(
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 12.5,
            height: 1.55,
            color: StudioColors.codeInk,
          ),
          children:
              _dart.parse(code, language: 'dart').nodes?.map(_span).toList() ??
              [TextSpan(text: code)],
        ),
      ),
    );
  }
}
