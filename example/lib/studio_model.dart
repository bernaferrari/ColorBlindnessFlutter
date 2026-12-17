import 'package:material_ui/material_ui.dart';
import 'package:color_blindness/color_blindness.dart';

/// Neutral surfaces keep the simulator separate from the preview colors.
class const StudioPalette({
  required final Color paper,
  required final Color surface,
  required final Color track,
  required final Color border,
  required final Color ink,
  required final Color inkMuted,
}) {
  static const light = StudioPalette(
    paper: Color(0xFFF6F7F9),
    surface: Color(0xFFFFFFFF),
    track: Color(0xFFE9EBEF),
    border: Color(0xFFDFE2E7),
    ink: Color(0xFF191C23),
    inkMuted: Color(0xFF606675),
  );

  static const dark = StudioPalette(
    paper: Color(0xFF0C0D10),
    surface: Color(0xFF12141A),
    track: Color(0xFF16181F),
    border: Color(0xFF262934),
    ink: Color(0xFFF5F6FA),
    inkMuted: Color(0xFF9EA0A8),
  );

  static StudioPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

/// Code block constants.
abstract final class StudioColors {
  static const codeSurface = Color(0xFF141519);
  static const codeInk = Color(0xFFF0EFEA);
}

/// Encodes [color] as `#RRGGBB`.
String encodeHex(Color color) {
  final rgb = color.toARGB32() & 0xFFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

/// Returns a Dart `Color(0xFF...)` literal for [color].
String encodeColorLiteral(Color color) =>
    'Color(0x${color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()})';

/// Builds a copy-ready `colorBlindnessColorScheme(...)` snippet.
String buildSchemeSnippet({
  required Color seedColor,
  required Brightness brightness,
  required ColorBlindnessType type,
}) {
  final colorLiteral = encodeColorLiteral(seedColor);
  return [
    'final baseScheme = ColorScheme.fromSeed(',
    '  seedColor: $colorLiteral,',
    '  brightness: Brightness.${brightness.name},',
    ');',
    '',
    'final simulatedScheme = baseScheme.simulateColorBlindness(',
    '  ColorBlindnessType.${type.name},',
    ');',
  ].join('\n');
}

const contrastThreshold = 4.5;

/// Builds a CI contrast test snippet using `colorBlindnessAssertContrast`.
String buildContrastSnippet({
  required Color seedColor,
  required Brightness brightness,
}) {
  final colorLiteral = encodeColorLiteral(seedColor);
  return [
    "test('palette stays legible across color vision deficiencies', () {",
    '  final scheme = ColorScheme.fromSeed(',
    '    seedColor: $colorLiteral,',
    '    brightness: Brightness.${brightness.name},',
    '  );',
    '',
    '  colorBlindnessAssertContrast(scheme, $contrastThreshold);',
    '});',
  ].join('\n');
}
