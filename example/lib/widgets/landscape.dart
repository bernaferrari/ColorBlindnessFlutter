import 'dart:math' as math;

import 'package:color_blindness/color_blindness.dart';
import 'package:material_ui/material_ui.dart';

/// Apply the same vision setting to artwork outside the Material color scheme.
class const LandscapePainter(final ColorBlindnessType vision)
    extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Color tone(int rgb) =>
        Color(0xff000000 | rgb).simulateColorBlindness(vision);
    final w = size.width, h = size.height;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final brush = Paint();
    void wash(Rect bounds, int start, int end) {
      canvas.drawRect(
        bounds,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [tone(start), tone(end)],
          ).createShader(bounds),
      );
    }

    void ridge(int rgb, List<(double, double)> points) {
      final path = Path()..moveTo(0, h);
      for (final (x, y) in points) {
        path.lineTo(x * w, y * h);
      }
      canvas.drawPath(
        path
          ..lineTo(w, h)
          ..close(),
        brush..color = tone(rgb),
      );
    }

    wash(Offset.zero & size, 0xff806d, 0xffedac);
    canvas.drawCircle(
      Offset(.69 * w, .36 * h),
      h * .205,
      brush..color = tone(0xffefb1),
    );
    ridge(0xe97855, [
      (0, .31),
      (.32, .46),
      (.46, .28),
      (.52, .38),
      (.55, .36),
      (.66, .53),
      (.78, .38),
      (.81, .41),
      (.94, .16),
      (1, .23),
    ]);
    ridge(0xab4653, [
      (0, .43),
      (.13, .27),
      (.17, .32),
      (.28, .14),
      (.39, .39),
      (.43, .36),
      (.52, .54),
      (.61, .58),
      (.77, .49),
      (.86, .35),
      (.89, .38),
      (1, .21),
    ]);
    ridge(0x663955, [
      (0, .42),
      (.12, .37),
      (.28, .14),
      (.25, .31),
      (.29, .29),
      (.21, .5),
      (.5, .65),
      (.69, .58),
      (.87, .43),
      (1, .28),
    ]);
    ridge(0x276263, [
      (0, .22),
      (.1, .39),
      (.16, .4),
      (.27, .56),
      (.4, .61),
      (.5, .7),
      (.74, .62),
      (.88, .48),
      (1, .44),
    ]);
    wash(Rect.fromLTWH(0, h * .66, w, h * .34), 0x98dbb9, 0x22958d);
    final random = math.Random(14);
    for (var i = 0; i < 52; i++) {
      final y = random.nextDouble();
      final x = i.isEven
          ? .69 + (.08 + y * .12) * (random.nextDouble() - .5)
          : random.nextDouble();
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(w * x, h * (.67 + .32 * y)),
            width: w * (.01 + random.nextDouble() * .08),
            height: 1.6,
          ),
          const Radius.circular(1),
        ),
        brush
          ..color = tone(i.isEven ? 0xffdc8a : 0xd4ffe0).withValues(alpha: .6),
      );
    }
    // Taper the evergreen silhouettes toward the far shore.
    for (final right in [false, true]) {
      canvas.save();
      if (right) {
        canvas.translate(w, 0);
        canvas.scale(-1, 1);
      }
      final span = right ? .25 : .46;
      final base = right ? 1.04 : .93;
      final forest = tone(right ? 0x102f39 : 0x104747);
      final shore = Path()..moveTo(0, h * base);
      for (var i = 0; i <= 28; i++) {
        final t = i / 28;
        final x = t * w * span;
        final y = h * (base - (base - .71) * math.sqrt(t));
        shore.lineTo(x, y);
        final tree = h * (.12 + random.nextDouble() * .52) * math.pow(1 - t, 2);
        for (var j = 0; j < 3; j++) {
          final r = tree * (.084 + .052 * j);
          final bottom = y - tree * (.45 - .26 * j);
          canvas.drawPath(
            Path()
              ..moveTo(x, y - tree * (1 - .24 * j))
              ..lineTo(x - r, bottom)
              ..lineTo(x + r, bottom)
              ..close(),
            brush..color = forest,
          );
        }
      }
      canvas.drawPath(
        shore
          ..lineTo(0, h * base)
          ..close(),
        brush..color = forest,
      );
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(LandscapePainter oldDelegate) =>
      vision != oldDelegate.vision;
}
