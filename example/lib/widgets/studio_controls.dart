import 'dart:math' as math;

import 'package:color_blindness/color_blindness.dart';
import 'package:material_color_utilities/hct/hct.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../studio_model.dart';

const kStudioEaseOut = Cubic(0.23, 1.0, 0.32, 1.0);

class const StudioTopBar({
  super.key,
  required final bool isDarkMode,
  required final VoidCallback onOpenCode,
  required final VoidCallback onToggleDarkMode,
  required final VoidCallback onShowGuide,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final palette = StudioPalette.of(context);

    final modeIcon = Icon(
      isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
      size: 20,
    );
    return LayoutBuilder(
      builder: (context, limits) {
        final mobile = limits.maxWidth < 560;
        final canPop = ModalRoute.canPopOf(context) == true;
        final title = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (canPop)
              const BackButton()
            else if (limits.maxWidth >= 350) ...[
              CustomPaint(
                size: Size.square(mobile ? 32 : 38),
                painter: const _EyeMark(),
              ),
              const SizedBox(width: 11),
            ],
            Flexible(
              child: Semantics(
                header: true,
                child: Text(
                  'Color Blindness',
                  style: TextStyle(
                    color: palette.ink,
                    fontSize: limits.maxWidth < 330
                        ? 16
                        : mobile
                        ? 19
                        : 23,
                    letterSpacing: -.65,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'How it works',
              onPressed: onShowGuide,
              icon: Icon(
                Icons.help_outline_rounded,
                size: 18,
                color: palette.inkMuted,
              ),
            ),
          ],
        );
        final actions = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'GitHub source',
              onPressed: () => launchUrl(
                Uri.https('github.com', '/bernaferrari/ColorBlindnessFlutter'),
              ),
              icon: _GitHubMark(color: palette.ink, size: 18),
            ),
            IconButton(
              tooltip: 'Toggle dark mode',
              onPressed: onToggleDarkMode,
              icon: modeIcon,
            ),
            if (limits.maxWidth < 430)
              IconButton(
                tooltip: 'Get code',
                onPressed: onOpenCode,
                icon: const Icon(Icons.code_rounded, size: 21),
              )
            else
              Tooltip(
                message: 'Export Dart code',
                child: TextButton(
                  style: TextButton.styleFrom(foregroundColor: palette.ink),
                  onPressed: onOpenCode,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!mobile) ...[
                        const Icon(Icons.code_rounded, size: 20),
                        const SizedBox(width: 6),
                      ],
                      const Text('Get code'),
                    ],
                  ),
                ),
              ),
          ],
        );
        return Row(
          children: [
            Expanded(child: title),
            actions,
          ],
        );
      },
    );
  }
}

const _shape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(12)),
);

const _menuPadding = 6.0;

MenuStyle _menuStyle(StudioPalette palette) => MenuStyle(
  backgroundColor: WidgetStatePropertyAll(palette.surface),
  elevation: const WidgetStatePropertyAll(4),
  padding: const WidgetStatePropertyAll(EdgeInsets.all(_menuPadding)),
  shape: WidgetStatePropertyAll(
    _shape.copyWith(side: BorderSide(color: palette.border)),
  ),
);

class const SeedToolbar({
  super.key,
  required final Color color,
  required final TextEditingController controller,
  required final String? error,
  required final ValueChanged<Color> select,
  required final ValueChanged<String> change,
  required final ValueChanged<String> submit,
}) extends StatelessWidget {
  // Use the same HCT hue axis as Material's seeded palettes. Gamut mapping
  // can reduce chroma, but the target tone stays fixed across the strip.
  static Color _spectrum(double hue) => Color(Hct.from(hue, 55, 60).toInt());
  static final _gradient = LinearGradient(
    colors: [
      for (var degree = 0; degree <= 360; degree += 5)
        _spectrum(degree.toDouble()),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final palette = StudioPalette.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 416),
      child: Material(
        color: palette.surface,
        elevation: 4,
        shadowColor: Colors.black.withValues(alpha: .32),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: palette.border),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 7, 8, 7),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  label: 'Seed hue',
                  child: SizedBox(
                    height: 46,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Container(
                            height: 11,
                            decoration: BoxDecoration(
                              gradient: _gradient,
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: Colors.transparent,
                            inactiveTrackColor: Colors.transparent,
                            thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 10,
                              elevation: 2,
                            ),
                            thumbColor: Colors.white,
                            overlayColor: color.withValues(alpha: .16),
                            trackShape: const RoundedRectSliderTrackShape(),
                          ),
                          child: Slider(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            value: Hct.fromInt(color.toARGB32()).hue
                                .clamp(0, 359),
                            max: 359,
                            semanticFormatterCallback: (value) =>
                                '${value.round()} degrees',
                            onChangeStart: (_) =>
                                FocusScope.of(context).unfocus(),
                            onChanged: (value) =>
                                select(_spectrum(value.roundToDouble())),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(width: 1, height: 24, color: palette.border),
              SizedBox(
                width: 120,
                child: Semantics(
                  label: 'Hex seed color',
                  child: Focus(
                    onFocusChange: (focused) {
                      if (!focused) return;
                      // Web pointer placement can override the initial selection.
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (!context.mounted) return;
                        controller.selection = TextSelection(
                          baseOffset: 0,
                          extentOffset: controller.text.length,
                        );
                      });
                    },
                    child: TextField(
                      controller: controller,
                      autocorrect: false,
                      textCapitalization: TextCapitalization.characters,
                      onChanged: change,
                      onSubmitted: submit,
                      selectAllOnFocus: true,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 14,
                        color: palette.ink,
                      ),
                      decoration: InputDecoration(
                        hintText: '#RRGGBB',
                        errorText: error,
                        errorMaxLines: 2,
                        prefixIcon: Center(
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: palette.ink.withValues(alpha: .14),
                              ),
                            ),
                          ),
                        ),
                        prefixIconConstraints: const BoxConstraints.tightFor(
                          width: 38,
                          height: 42,
                        ),
                        isDense: true,
                        filled: true,
                        fillColor: palette.surface,
                        contentPadding: EdgeInsets.zero,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Split iris from the demo's app icon.
class const _EyeMark() extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 72);
    final ink = Paint()..color = const Color(0xff191918);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 72, 72),
        const Radius.circular(17),
      ),
      ink,
    );
    final eye = Path()
      ..moveTo(7, 36)
      ..cubicTo(14, 23, 25, 17, 36, 17)
      ..cubicTo(47, 17, 58, 23, 65, 36)
      ..cubicTo(58, 49, 47, 55, 36, 55)
      ..cubicTo(25, 55, 14, 49, 7, 36)
      ..close();
    canvas.drawPath(
      eye,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeJoin = StrokeJoin.round,
    );
    const center = Offset(36, 36);
    canvas.drawCircle(center, 14, Paint()..color = const Color(0xff10b981));
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 14),
      -math.pi / 2,
      math.pi,
      true,
      Paint()..color = const Color(0xffd4a72c),
    );
    canvas.drawCircle(center, 6, ink);
    canvas.drawCircle(const Offset(32, 32), 2, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_EyeMark oldDelegate) => false;
}

class const VisionPicker({
  super.key,
  required final ColorBlindnessType value,
  required final ValueChanged<ColorBlindnessType> onChanged,
}) extends StatelessWidget {
  static const _cycleTypes = <ColorBlindnessType>[
    ColorBlindnessType.protanomaly,
    ColorBlindnessType.deuteranomaly,
    ColorBlindnessType.tritanomaly,
    ColorBlindnessType.protanopia,
    ColorBlindnessType.deuteranopia,
    ColorBlindnessType.tritanopia,
    ColorBlindnessType.achromatopsia,
    ColorBlindnessType.achromatomaly,
  ];

  ColorBlindnessType _step(int delta) {
    final idx = _cycleTypes.indexOf(value);
    if (idx == -1) {
      return delta > 0 ? _cycleTypes.first : _cycleTypes.last;
    }
    return _cycleTypes[(idx + delta + _cycleTypes.length) % _cycleTypes.length];
  }

  @override
  Widget build(BuildContext context) {
    final palette = StudioPalette.of(context);
    final prev = _step(-1);
    final next = _step(1);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: MenuAnchor(
            animated: false,
            alignmentOffset: const Offset(0, 6),
            style: _menuStyle(palette),
            menuChildren: [
              for (final item in ColorBlindnessType.values)
                MenuItemButton(
                  style: MenuItemButton.styleFrom(
                    shape: _shape,
                    minimumSize: const Size(242, 50),
                    backgroundColor: item == value ? palette.track : null,
                  ),
                  onPressed: () => onChanged(item),
                  trailingIcon: item == value
                      ? const Icon(Icons.check_rounded, size: 18)
                      : null,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.label,
                        style: TextStyle(
                          color: palette.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        item.shortDescription,
                        style: TextStyle(color: palette.inkMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
            ],
            builder: (context, controller, _) => Tooltip(
              message: 'Choose color vision deficiency',
              child: TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: palette.ink,
                  shape: _shape,
                  minimumSize: const Size(0, 44),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () =>
                    controller.isOpen ? controller.close() : controller.open(),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        value.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          letterSpacing: -.35,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.expand_more_rounded, size: 18),
                  ],
                ),
              ),
            ),
          ),
        ),

        IconButton(
          tooltip: 'Previous · ${prev.label}',
          onPressed: () => onChanged(prev),
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        IconButton(
          tooltip: 'Next · ${next.label}',
          onPressed: () => onChanged(next),
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}

class const _GitHubMark({
  required final Color color,
  required final double size,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _GitHubMarkPainter(color),
    );
  }
}

class const _GitHubMarkPainter(final Color color) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final path = Path()
      ..moveTo(12.00 * s, 0.50 * s)
      ..cubicTo(5.37 * s, 0.50 * s, 0.00 * s, 5.87 * s, 0.00 * s, 12.50 * s)
      ..cubicTo(0.00 * s, 17.80 * s, 3.44 * s, 22.30 * s, 8.21 * s, 23.89 * s)
      ..cubicTo(8.81 * s, 24.00 * s, 9.03 * s, 23.63 * s, 9.03 * s, 23.31 * s)
      ..cubicTo(9.03 * s, 23.02 * s, 9.02 * s, 22.27 * s, 9.01 * s, 21.26 * s)
      ..cubicTo(5.67 * s, 21.99 * s, 4.97 * s, 19.65 * s, 4.97 * s, 19.65 * s)
      ..cubicTo(4.42 * s, 18.26 * s, 3.64 * s, 17.89 * s, 3.64 * s, 17.89 * s)
      ..cubicTo(2.55 * s, 17.15 * s, 3.72 * s, 17.16 * s, 3.72 * s, 17.16 * s)
      ..cubicTo(4.92 * s, 17.24 * s, 5.56 * s, 18.40 * s, 5.56 * s, 18.40 * s)
      ..cubicTo(6.63 * s, 20.23 * s, 8.37 * s, 19.70 * s, 9.05 * s, 19.40 * s)
      ..cubicTo(9.16 * s, 18.62 * s, 9.47 * s, 18.10 * s, 9.81 * s, 17.80 * s)
      ..cubicTo(7.14 * s, 17.50 * s, 4.34 * s, 16.47 * s, 4.34 * s, 11.87 * s)
      ..cubicTo(4.34 * s, 10.56 * s, 4.81 * s, 9.49 * s, 5.58 * s, 8.65 * s)
      ..cubicTo(5.46 * s, 8.35 * s, 5.04 * s, 7.13 * s, 5.70 * s, 5.47 * s)
      ..cubicTo(5.70 * s, 5.47 * s, 6.71 * s, 5.15 * s, 9.00 * s, 6.70 * s)
      ..cubicTo(9.96 * s, 6.43 * s, 10.98 * s, 6.30 * s, 12.00 * s, 6.30 * s)
      ..cubicTo(13.02 * s, 6.30 * s, 14.04 * s, 6.43 * s, 15.00 * s, 6.70 * s)
      ..cubicTo(17.29 * s, 5.15 * s, 18.30 * s, 5.47 * s, 18.30 * s, 5.47 * s)
      ..cubicTo(18.96 * s, 7.13 * s, 18.54 * s, 8.35 * s, 18.42 * s, 8.65 * s)
      ..cubicTo(19.19 * s, 9.49 * s, 19.66 * s, 10.56 * s, 19.66 * s, 11.87 * s)
      ..cubicTo(
        19.66 * s,
        16.48 * s,
        16.85 * s,
        17.50 * s,
        14.18 * s,
        17.79 * s,
      )
      ..cubicTo(
        14.61 * s,
        18.16 * s,
        14.99 * s,
        18.89 * s,
        14.99 * s,
        20.01 * s,
      )
      ..cubicTo(
        14.99 * s,
        21.61 * s,
        14.98 * s,
        22.91 * s,
        14.98 * s,
        23.30 * s,
      )
      ..cubicTo(
        14.98 * s,
        23.62 * s,
        15.20 * s,
        24.00 * s,
        15.81 * s,
        23.88 * s,
      )
      ..cubicTo(
        20.57 * s,
        22.30 * s,
        24.00 * s,
        17.80 * s,
        24.00 * s,
        12.50 * s,
      )
      ..cubicTo(24.00 * s, 5.87 * s, 18.63 * s, 0.50 * s, 12.00 * s, 0.50 * s)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(_GitHubMarkPainter oldDelegate) =>
      oldDelegate.color != color;
}
