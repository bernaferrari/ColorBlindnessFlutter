import 'package:color_blindness/color_blindness.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../studio_model.dart';
import 'dart_code_view.dart';
import 'studio_controls.dart';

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
    final screen = MediaQuery.sizeOf(context);
    final compact = screen.width < 540;
    // Anchor the tab strip while the content below it changes height.
    final topInset = ((screen.height - (compact ? 540 : 460)) / 2).clamp(
      12.0,
      screen.height,
    );
    return Dialog(
      alignment: Alignment.topCenter,
      insetPadding: EdgeInsets.fromLTRB(12, topInset, 12, 12),
      backgroundColor: p.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      constraints: const BoxConstraints(maxWidth: 590),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 14 : 24,
          vertical: 14,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
            Flexible(
              child: Padding(
                padding: EdgeInsets.only(
                  top: section == _Section.theme ? 16 : 8,
                ),
                child: section == _Section.contrast
                    ? _ContrastPreview(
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
                        clipBehavior: Clip.antiAlias,
                        child: SingleChildScrollView(
                          child: DartCodeView(code: code),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 14),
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
          mainAxisSize: MainAxisSize.min,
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
            Flexible(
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

/// The samples use the simulated colors. Labels and results stay legible
/// even when the foreground and surface are identical.
class const _ContrastPreview({
  required final ColorScheme scheme,
  required final ColorBlindnessType selected,
}) extends StatefulWidget {
  @override
  State<_ContrastPreview> createState() => _ContrastPreviewState();
}

class _ContrastPreviewState extends State<_ContrastPreview> {
  late ColorBlindnessType vision = widget.selected;

  @override
  Widget build(BuildContext context) {
    final p = StudioPalette.of(context);
    final preview = widget.scheme.simulateColorBlindness(vision);
    final failures = colorBlindnessContrastIssues(
      widget.scheme,
      minThreshold: contrastThreshold,
      includeOnRoles: false,
    ).map((issue) => issue.type).toSet().toList();
    final next = failures.isEmpty
        ? null
        : failures[(failures.indexOf(vision) + 1) % failures.length];
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: VisionPicker(
              value: vision,
              onChanged: (type) => setState(() => vision = type),
            ),
          ),
          const SizedBox(height: 8),
          _Sample(
            role: 'Primary',
            foreground: preview.primary,
            surface: preview.surface,
          ),
          const SizedBox(height: 14),
          _Sample(
            role: 'Secondary',
            foreground: preview.secondary,
            surface: preview.surface,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  failures.isEmpty
                      ? 'Both colors pass in every vision mode.'
                      : failures.length == 1
                      ? 'One vision mode fails.'
                      : '${failures.length} vision modes fail.',
                  style: TextStyle(fontSize: 13, color: p.inkMuted),
                ),
              ),
              if (next != null && next != vision)
                TextButton(
                  onPressed: () => setState(() => vision = next),
                  child: Text(
                    failures.contains(vision) ? 'Next failure' : 'Show failure',
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class const _Sample({
  required final String role,
  required final Color foreground,
  required final Color surface,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final p = StudioPalette.of(context);
    final ratio = colorContrastRatio(foreground, surface);
    final pass = ratio >= contrastThreshold;
    final rounded = ratio.toStringAsFixed(2);
    final minimum = contrastThreshold.toStringAsFixed(2);
    final display = !pass && rounded == minimum ? '<$minimum' : rounded;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '$role on surface',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: p.ink,
                ),
              ),
            ),
            Icon(
              pass ? Icons.check_circle_outline_rounded : Icons.cancel_outlined,
              size: 17,
              color: pass
                  ? (dark ? Colors.tealAccent : Colors.teal.shade800)
                  : Theme.of(context).colorScheme.error,
            ),
            const SizedBox(width: 4),
            Text(
              pass ? 'Pass' : 'Fail',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: p.ink,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$display:1',
              style: TextStyle(
                fontSize: 12,
                color: p.inkMuted,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: surface,
            border: Border.all(color: p.border),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'Alpine Lake Loop',
            style: TextStyle(
              color: foreground,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
