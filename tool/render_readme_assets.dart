// Generates the README hero animation for `color_blindness`:
//   - build/readme_frames/hero/*.png -> doc/screenshots/hero.webp
//
// Run via `./tool/generate_assets.sh` (downloads fonts into build/readme_fonts;
// requires `flutter`, `curl`, and `img2webp`).
//
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:color_blindness/color_blindness.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const double _width = 760.0;
const double _height = 360.0;
const double _dpr = 2.0;

const int _framesPerType = 60;
const int _transition = 12;

const Color _ink = Color(0xFF191918);
const Color _paper = Color(0xFFF6F4EE);

const Color _irisGreen = Color(0xFF10B981);
const Color _irisGold = Color(0xFFD4A72C);

const List<ColorBlindnessType> _types = [
  ColorBlindnessType.protanopia,
  ColorBlindnessType.deuteranopia,
  ColorBlindnessType.tritanopia,
  ColorBlindnessType.achromatopsia,
];

// Typography ------------------------------------------------------------------

typedef _Span = (String, TextStyle);

TextStyle _serif(double size, Color color) => TextStyle(
  fontFamily: 'Serif',
  fontSize: size,
  color: color,
  letterSpacing: -size * 0.01,
);

TextStyle _sans(double size, Color color, {double weight = 450}) => TextStyle(
  fontFamily: 'Sans',
  fontSize: size,
  color: color,
  fontWeight: FontWeight.values[(weight / 100).round() - 1],
  fontVariations: [FontVariation('wght', weight)],
);

enum _Anchor { start, center, end }

void _text(
  Canvas canvas,
  List<_Span> spans, {
  required double x,
  required double baseline,
  _Anchor anchor = _Anchor.start,
}) {
  final painter = TextPainter(
    text: TextSpan(
      children: [
        for (final (text, style) in spans) TextSpan(text: text, style: style),
      ],
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final baselineOffset = painter.computeDistanceToActualBaseline(
    TextBaseline.alphabetic,
  );
  final dx = switch (anchor) {
    _Anchor.start => x,
    _Anchor.center => x - painter.width / 2,
    _Anchor.end => x - painter.width,
  };
  painter.paint(canvas, Offset(dx, baseline - baselineOffset));
  painter.dispose();
}

// Motion ----------------------------------------------------------------------

double _ease(double x) {
  final t = x.clamp(0.0, 1.0);
  return t < 0.5 ? 4 * t * t * t : 1 - math.pow(-2 * t + 2, 3) / 2;
}

// Brand -----------------------------------------------------------------------

/// The icon's almond outline in its 108-unit artboard, centered on (54, 54).
Path _eyeOutline(Offset center, double scale) {
  Offset p(double x, double y) =>
      center + Offset((x - 54) * scale, (y - 54) * scale);
  final a = p(25, 54);
  final path = Path()..moveTo(a.dx, a.dy);
  void cubic(List<double> v) {
    final c1 = p(v[0], v[1]);
    final c2 = p(v[2], v[3]);
    final end = p(v[4], v[5]);
    path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);
  }

  cubic([32.5, 39, 43, 34.5, 54, 34.5]);
  cubic([65, 34.5, 75.5, 39, 83, 54]);
  cubic([75.5, 69, 65, 73.5, 54, 73.5]);
  cubic([43, 73.5, 32.5, 69, 25, 54]);
  return path..close();
}

/// The app icon exactly as `doc/brand/app-icon.svg` draws it.
void _paintAppIcon(Canvas canvas, Rect rect) {
  final scale = rect.width / 72;
  canvas.save();
  canvas.clipRRect(RRect.fromRectAndRadius(rect, Radius.circular(16 * scale)));
  canvas.drawRect(rect, Paint()..color = _ink);
  final center = rect.center;
  canvas.drawPath(
    _eyeOutline(center, scale),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5 * scale
      ..strokeJoin = StrokeJoin.round
      ..color = _paper,
  );
  final iris = Rect.fromCircle(center: center, radius: 14.5 * scale);
  canvas.drawArc(iris, math.pi / 2, math.pi, true, Paint()..color = _irisGreen);
  canvas.drawArc(iris, -math.pi / 2, math.pi, true, Paint()..color = _irisGold);
  canvas.drawCircle(center, 6 * scale, Paint()..color = _ink);
  canvas.drawCircle(
    center + Offset(-3.5 * scale, -4 * scale),
    2 * scale,
    Paint()..color = _paper,
  );
  canvas.restore();
}

// Both panels use the same artwork. Only the palette changes.
void _landscape(
  Canvas canvas,
  double top,
  ColorBlindnessType from,
  ColorBlindnessType to,
  double t,
) {
  canvas.save();
  canvas.translate(334, top);
  const bounds = Rect.fromLTWH(0, 0, 394, 144);
  canvas.clipRRect(RRect.fromRectAndRadius(bounds, const Radius.circular(14)));
  Paint fill(int rgb) {
    final color = Color(0xff000000 | rgb);
    return Paint()
      ..color = Color.lerp(
        color.simulateColorBlindness(from),
        color.simulateColorBlindness(to),
        t,
      )!;
  }

  canvas.drawRect(bounds, fill(0xffb28e));
  canvas.drawCircle(const Offset(257, 60), 37, fill(0xffed95));
  canvas.drawPath(
    Path()
      ..moveTo(0, 82)
      ..lineTo(96, 35)
      ..lineTo(139, 57)
      ..lineTo(185, 27)
      ..lineTo(260, 78)
      ..lineTo(349, 25)
      ..lineTo(394, 43)
      ..lineTo(394, 144)
      ..lineTo(0, 144)
      ..close(),
    fill(0xe76156),
  );
  canvas.drawPath(
    Path()
      ..moveTo(0, 55)
      ..cubicTo(94, 32, 158, 102, 275, 80)
      ..quadraticBezierTo(352, 52, 394, 62)
      ..lineTo(394, 144)
      ..lineTo(0, 144)
      ..close(),
    fill(0x88476e),
  );
  canvas.drawRect(const Rect.fromLTWH(0, 88, 394, 56), fill(0x61c6d1));
  for (final (y, w) in [(92.0, 43.0), (98.0, 28.0), (104.0, 16.0)]) {
    canvas.drawLine(
      Offset(257 - w / 2, y),
      Offset(257 + w / 2, y),
      fill(0xffed95)..strokeWidth = 2,
    );
  }
  canvas.drawPath(
    Path()
      ..moveTo(0, 65)
      ..cubicTo(85, 70, 139, 103, 225, 110)
      ..lineTo(0, 144)
      ..close(),
    fill(0x389663),
  );
  canvas.drawPath(
    Path()
      ..moveTo(394, 74)
      ..quadraticBezierTo(302, 92, 271, 116)
      ..lineTo(394, 144)
      ..close(),
    fill(0x157362),
  );
  final forest = fill(0x103d40);
  canvas.drawPath(
    Path()
      ..moveTo(0, 94)
      ..quadraticBezierTo(97, 104, 182, 144)
      ..lineTo(0, 144)
      ..close()
      ..moveTo(394, 100)
      ..quadraticBezierTo(322, 111, 225, 144)
      ..lineTo(394, 144)
      ..close(),
    forest,
  );
  for (final (x, y, h) in [
    (20, 107, 51),
    (43, 110, 65),
    (64, 116, 40),
    (91, 121, 29),
    (323, 124, 38),
    (348, 118, 67),
    (371, 112, 47),
    (392, 109, 68),
  ]) {
    canvas.save();
    canvas.translate(x.toDouble(), y.toDouble());
    canvas.scale(h.toDouble());
    for (final level in [0.0, 0.22, 0.44]) {
      final width = 0.13 + level * 0.15;
      canvas.drawPath(
        Path()
          ..moveTo(0, level - 1)
          ..lineTo(width, level - 0.44)
          ..lineTo(-width, level - 0.44)
          ..close(),
        forest,
      );
    }
    canvas.restore();
  }
  canvas.restore();
}

void _paintFrame(Canvas canvas, int frame) {
  final index = frame ~/ _framesPerType;
  final type = _types[index];
  final next = _types[(index + 1) % _types.length];
  final t = _ease(
    (frame % _framesPerType - _framesPerType + _transition) / _transition,
  );
  canvas.drawColor(_paper, BlendMode.src);
  _paintAppIcon(canvas, const Rect.fromLTWH(38, 49, 46, 46));
  _text(canvas, [('Color Blindness', _serif(51, _ink))], x: 38, baseline: 154);
  _text(canvas, [('on Flutter', _serif(51, _ink))], x: 38, baseline: 202);
  final body = _sans(16, const Color(0xff52514c));
  _text(canvas, [('Preview eight types of color', body)], x: 38, baseline: 247);
  _text(
    canvas,
    [('blindness in Material 3 themes', body)],
    x: 38,
    baseline: 270,
  );
  _text(canvas, [('and individual colors.', body)], x: 38, baseline: 293);

  const original = ColorBlindnessType.none;
  _landscape(canvas, 28, original, original, 0);
  _landscape(canvas, 188, type, next, t);
  for (final (top, label) in [
    (28.0, 'Original'),
    (188.0, t < 0.5 ? type.label : next.label),
  ]) {
    final width = top == 28 ? 76.0 : 130.0;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(346, top + 12, width, 26),
        const Radius.circular(13),
      ),
      Paint()..color = _paper,
    );
    _text(
      canvas,
      [(label, _sans(13, _ink, weight: 600))],
      x: 346 + width / 2,
      baseline: top + 30,
      anchor: _Anchor.center,
    );
  }
}

// Rendering -------------------------------------------------------------------

Future<void> _loadFonts() async {
  Future<void> load(String family, String file) async {
    final font = File('build/readme_fonts/$file');
    if (!font.existsSync()) {
      throw StateError(
        'Missing ${font.path}. Run ./tool/generate_assets.sh to fetch fonts.',
      );
    }
    final loader = FontLoader(family)
      ..addFont(Future.value(ByteData.sublistView(font.readAsBytesSync())));
    await loader.load();
  }

  await load('Serif', 'InstrumentSerif-Regular.ttf');
  await load('Sans', 'InstrumentSans.ttf');
}

void main() {
  test('render color_blindness README hero', () async {
    await _loadFonts();
    final frames = _types.length * _framesPerType;
    for (var frame = 0; frame < frames; frame++) {
      // WebP combines identical frames into a single pause.
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)..scale(_dpr, _dpr);
      _paintFrame(canvas, frame);
      final picture = recorder.endRecording();
      final image = await picture.toImage(
        (_width * _dpr).round(),
        (_height * _dpr).round(),
      );
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final name = frame.toString().padLeft(4, '0');
      File('build/readme_frames/hero/frame_$name.png')
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
      image.dispose();
      picture.dispose();
    }
  }, timeout: Timeout.none);
}
