import 'package:color_blindness/color_blindness.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../studio_model.dart';
import 'dart_code_view.dart';

enum _Section(final String title) {
  theme('Theme'),
  palette('Palette'),
  contrast('Contrast'),
}

class const ExportDialog({
  super.key,
  required final Color seed,
  required final ColorScheme original,
  required final ColorScheme simulated,
  required final ColorBlindnessType vision,
}) extends StatefulWidget {
  @override
  State<ExportDialog> createState() => _ExportDialogState();
}

class _ExportDialogState extends State<ExportDialog> {
  _Section section = _Section.theme;
  String? feedback;

  Future<void> _copy(String value) async {
    final current = section;
    try {
      await Clipboard.setData(ClipboardData(text: value));
      if (mounted && section == current) {
        setState(
          () => feedback = current == _Section.palette
              ? 'Copied $value'
              : 'Copied',
        );
      }
    } on PlatformException {
      if (mounted) setState(() => feedback = 'Clipboard unavailable');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = StudioPalette.of(context);
    final code = switch (section) {
      _Section.theme => buildSchemeSnippet(
        seedColor: widget.seed,
        brightness: widget.original.brightness,
        type: widget.vision,
      ),
      _Section.contrast => buildContrastSnippet(
        seedColor: widget.seed,
        brightness: widget.original.brightness,
      ),
      _Section.palette => null,
    };
    final compact = MediaQuery.sizeOf(context).width < 540;
    return Dialog(
      insetPadding: const EdgeInsets.all(12),
      backgroundColor: p.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      constraints: BoxConstraints(
        maxWidth: 590,
        maxHeight: compact ? 580 : 480,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 14 : 24,
          vertical: 14,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Get code',
                    style: TextStyle(
                      fontSize: 21,
                      letterSpacing: -.5,
                      fontWeight: FontWeight.w700,
                      color: p.ink,
                    ),
                  ),
                ),
                CircleAvatar(radius: 7, backgroundColor: widget.seed),
                const SizedBox(width: 7),
                Text(
                  encodeHex(widget.seed),
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 13,
                    color: p.inkMuted,
                  ),
                ),
                const SizedBox(width: 6),
                const CloseButton(),
              ],
            ),
            DefaultTabController(
              length: _Section.values.length,
              child: TabBar(
                splashBorderRadius: BorderRadius.circular(12),
                labelColor: p.ink,
                unselectedLabelColor: p.inkMuted,
                indicatorColor: p.ink,
                dividerColor: p.border,
                labelPadding: EdgeInsets.zero,
                onTap: (index) => setState(() {
                  section = _Section.values[index];
                  feedback = null;
                }),
                tabs: [
                  for (final item in _Section.values) Tab(text: item.title),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: section == _Section.contrast
                    ? _ContrastTable(
                        scheme: widget.original,
                        selected: widget.vision,
                      )
                    : code == null
                    ? _PaletteTable(
                        original: widget.original,
                        simulated: widget.simulated,
                        label: widget.vision.label,
                        copy: _copy,
                      )
                    : Container(
                        decoration: BoxDecoration(
                          color: StudioColors.codeSurface,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: SingleChildScrollView(
                          key: ValueKey(section),
                          child: DartCodeView(code: code),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      feedback ??
                          (code == null
                              ? 'Tap a value to copy its hex code'
                              : section == _Section.theme
                              ? widget.vision.label
                              : 'Minimum $contrastThreshold:1'),
                      style: TextStyle(color: p.inkMuted, fontSize: 13),
                    ),
                  ),
                ),
                if (code != null)
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: p.ink,
                      foregroundColor: p.paper,
                    ),
                    onPressed: () => _copy(code),
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: Text(
                      section == _Section.contrast ? 'Copy test' : 'Copy',
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class const _PaletteTable({
  required final ColorScheme original,
  required final ColorScheme simulated,
  required final String label,
  required final ValueChanged<String> copy,
}) extends StatelessWidget {
  Widget _cell(String role, String column, Color color, StudioPalette p) {
    final hex = encodeHex(color);
    return Expanded(
      child: Semantics(
        label: 'Copy $column $role',
        child: TextButton(
          style: TextButton.styleFrom(
            alignment: Alignment.centerLeft,
            foregroundColor: p.ink,
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () => copy(hex),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: p.ink.withValues(alpha: .09)),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    hex,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 13,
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

  @override
  Widget build(BuildContext context) {
    final p = StudioPalette.of(context);
    final roles = [
      ('Primary', original.primary, simulated.primary),
      (
        'Primary Container',
        original.primaryContainer,
        simulated.primaryContainer,
      ),
      ('Secondary', original.secondary, simulated.secondary),
      (
        'Secondary Container',
        original.secondaryContainer,
        simulated.secondaryContainer,
      ),
      ('Tertiary', original.tertiary, simulated.tertiary),
      ('Error', original.error, simulated.error),
    ];
    return LayoutBuilder(
      builder: (context, limits) {
        final narrow = limits.maxWidth < 455;
        final heading = TextStyle(
          color: p.inkMuted,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        );
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  if (!narrow) Expanded(child: Text('Role', style: heading)),
                  for (final title in ['Original', label])
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: Text(title, style: heading),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (role, left, right) in roles) ...[
                      Divider(height: 1, color: p.border),
                      if (narrow)
                        Padding(
                          padding: const EdgeInsets.only(top: 4, left: 6),
                          child: Text(
                            role,
                            style: TextStyle(color: p.inkMuted, fontSize: 12),
                          ),
                        ),
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: narrow ? 0 : 4),
                        child: Row(
                          children: [
                            if (!narrow)
                              Expanded(
                                child: Text(
                                  role,
                                  style: TextStyle(color: p.ink, fontSize: 14),
                                ),
                              ),
                            _cell(role, 'Original', left, p),
                            _cell(role, label, right, p),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Matches the two foreground roles checked by colorBlindnessAssertContrast.
class const _ContrastTable({
  required final ColorScheme scheme,
  required final ColorBlindnessType selected,
}) extends StatelessWidget {
  Widget _ratio(BuildContext context, Color foreground, Color surface) {
    final ratio = colorContrastRatio(foreground, surface);
    final pass = ratio >= contrastThreshold;
    final status = pass ? 'Pass' : 'Fail';
    final value =
        !pass &&
            ratio.toStringAsFixed(2) == contrastThreshold.toStringAsFixed(2)
        ? '<4.50'
        : ratio.toStringAsFixed(2);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Tooltip(
        message: status,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              pass ? Icons.check_circle_outline_rounded : Icons.cancel_outlined,
              size: 16,
              color: pass
                  ? (dark ? Colors.tealAccent : Colors.teal.shade800)
                  : Theme.of(context).colorScheme.error,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$value:1',
                  style: TextStyle(
                    color: StudioPalette.of(context).ink,
                    fontSize: 12,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = StudioPalette.of(context);
    final heading = TextStyle(
      fontSize: 12,
      color: p.inkMuted,
      fontWeight: FontWeight.w600,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              SizedBox(width: 124, child: Text('On surface', style: heading)),
              for (final label in ['Primary', 'Secondary'])
                Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: heading,
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                for (final type in ColorBlindnessType.values)
                  _row(context, type, scheme.simulateColorBlindness(type)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    ColorBlindnessType type,
    ColorScheme preview,
  ) {
    final p = StudioPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
        color: type == selected ? p.track : null,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 124,
            child: Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Text(
                type == ColorBlindnessType.none ? 'Original' : type.label,
                style: TextStyle(
                  fontSize: 13,
                  color: p.ink,
                  fontWeight: type == selected
                      ? FontWeight.w600
                      : FontWeight.w400,
                ),
              ),
            ),
          ),
          _ratio(context, preview.primary, preview.surface),
          _ratio(context, preview.secondary, preview.surface),
        ],
      ),
    );
  }
}
