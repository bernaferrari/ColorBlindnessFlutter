import 'dart:async';

import 'package:color_blindness/color_blindness.dart';
import 'package:material_ui/material_ui.dart';

import '../studio_model.dart';
import 'landscape.dart';
import 'studio_controls.dart';

enum SpecimenKind { trail, analytics, tasks, player }

class const ComparisonPairRow({
  super.key,
  required final SpecimenKind kind,
  required final ColorScheme original,
  required final ColorScheme simulated,
  required final ColorBlindnessType simulation,
  required final ValueChanged<ColorBlindnessType> onSimulationChanged,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cards = [
      _Preview(
        key: const ValueKey('original'),
        kind: kind,
        scheme: original,
        vision: ColorBlindnessType.none,
        label: 'Original',
      ),
      _Preview(
        key: const ValueKey('simulated'),
        kind: kind,
        scheme: simulated,
        vision: simulation,
        label: simulation.label,
        onSimulationChanged: onSimulationChanged,
      ),
    ];
    return LayoutBuilder(
      builder: (context, limits) {
        if (limits.maxWidth < 700) return Column(spacing: 8, children: cards);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 20,
          children: [for (final card in cards) Expanded(child: card)],
        );
      },
    );
  }
}

class const _Preview({
  super.key,
  required final SpecimenKind kind,
  required final ColorScheme scheme,
  required final ColorBlindnessType vision,
  required final String label,
  final ValueChanged<ColorBlindnessType>? onSimulationChanged,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final palette = StudioPalette.of(context);
    final first = kind == SpecimenKind.trail;
    final screen = MediaQuery.sizeOf(context);
    final stacked = screen.width < 756;
    // Leave room for both captions and the floating picker on short phones.
    final availableHeight =
        screen.height - MediaQuery.paddingOf(context).vertical;
    final illustrationHeight = ((availableHeight - 410) / 2).clamp(80.0, 190.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (first || stacked)
          Padding(
            padding: EdgeInsets.only(bottom: stacked ? 4 : 10, left: 2),
            child: SizedBox(
              height: stacked && onSimulationChanged == null ? 34 : 48,
              child: Align(
                alignment: Alignment.centerLeft,
                child: onSimulationChanged == null
                    ? Text(
                        label,
                        style: TextStyle(
                          fontSize: 17,
                          letterSpacing: -.35,
                          fontWeight: FontWeight.w600,
                          color: palette.ink,
                        ),
                      )
                    : VisionPicker(
                        value: vision,
                        onChanged: onSimulationChanged!,
                      ),
              ),
            ),
          ),
        Theme(
          data: ThemeData(colorScheme: scheme),
          child: Material(
            clipBehavior: Clip.antiAlias,
            color: scheme.brightness == Brightness.light
                ? scheme.surfaceContainerLowest
                : scheme.surfaceContainer,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: palette.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (first)
                  SizedBox(
                    height: stacked ? illustrationHeight : 190,
                    child: CustomPaint(
                      painter: LandscapePainter(vision),
                      isComplex: true,
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.all(stacked ? 14 : 20),
                  child: switch (kind) {
                    SpecimenKind.trail => const _Trail(),
                    SpecimenKind.analytics => const _Activity(),
                    SpecimenKind.tasks => const _Checklist(),
                    SpecimenKind.player => const _Player(),
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class const _Trail() extends StatefulWidget {
  @override
  State<_Trail> createState() => _TrailState();
}

class _TrailState extends State<_Trail> {
  bool saved = false;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final compact = MediaQuery.sizeOf(context).width < 440;
    final bookmark = Icon(
      saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
      size: 19,
    );
    void toggleSaved() => setState(() => saved = !saved);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Alpine Lake Loop',
                style: TextStyle(
                  fontSize: compact ? 19 : 21,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.6,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                compact
                    ? 'Moderate · 8.4 km · 2 h 15 min'
                    : 'Moderate  ·  8.4 km  ·  2 h 15 min',
                style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        if (compact)
          IconButton.filled(
            tooltip: saved ? 'Remove bookmark' : 'Save trail',
            onPressed: toggleSaved,
            icon: bookmark,
          )
        else
          FilledButton.icon(
            onPressed: toggleSaved,
            icon: bookmark,
            label: Text(saved ? 'Saved' : 'Save'),
          ),
      ],
    );
  }
}

class const _Activity() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const distances = [3.2, 6.5, 4.1, 8.4, 2.7, 5.4, 4.3];
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Weekly distance',
                style: TextStyle(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(Icons.trending_up_rounded, color: scheme.primary, size: 18),
            Text(
              ' 12% this week',
              style: TextStyle(
                color: scheme.primary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
        Text(
          '34.6 km',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w700,
            letterSpacing: -1,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 10,
          children: [
            for (var i = 0; i < days.length; i++)
              Expanded(
                child: Tooltip(
                  message: '${days[i]} · ${distances[i]} km',
                  child: Column(
                    children: [
                      Container(
                        height: distances[i] * 10,
                        decoration: BoxDecoration(
                          color: i == 3
                              ? scheme.primary
                              : i >= 5
                              ? scheme.tertiaryContainer
                              : scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        days[i],
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class const _Checklist() extends StatefulWidget {
  @override
  State<_Checklist> createState() => _ChecklistState();
}

class _ChecklistState extends State<_Checklist> {
  final done = {0, 1};
  static const tasks = [
    'Download offline map',
    'Pack water and snacks',
    'Check the forecast',
  ];
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Trail checklist',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
            ),
            Text(
              '${done.length} of 3',
              style: TextStyle(color: scheme.primary),
            ),
          ],
        ),
        const SizedBox(height: 12),
        LinearProgressIndicator(
          value: done.length / tasks.length,
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < tasks.length; i++)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              tasks[i],
              style: TextStyle(
                color: done.contains(i)
                    ? scheme.onSurfaceVariant
                    : scheme.onSurface,
              ),
            ),
            value: done.contains(i),
            onChanged: (v) => setState(() {
              if (v == true) {
                done.add(i);
              } else {
                done.remove(i);
              }
            }),
          ),
      ],
    );
  }
}

class const _Player() extends StatefulWidget {
  @override
  State<_Player> createState() => _PlayerState();
}

class _PlayerState extends State<_Player> {
  Timer? timer;
  int seconds = 78;
  static const length = 218;
  void toggle() {
    setState(() {
      if (timer?.isActive ?? false) {
        timer!.cancel();
        return;
      }
      if (seconds == length) seconds = 0;
      timer = Timer.periodic(
        const Duration(seconds: 1),
        (t) => setState(() {
          if (++seconds >= length) t.cancel();
        }),
      );
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final playing = timer?.isActive ?? false;
    return Column(
      children: [
        Row(
          children: [
            CircleAvatar(
              backgroundColor: scheme.tertiaryContainer,
              foregroundColor: scheme.onTertiaryContainer,
              child: const Icon(Icons.graphic_eq_rounded),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Forest sounds',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
                  ),
                  Text(
                    'Player preview',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            IconButton.filled(
              tooltip: playing ? 'Pause' : 'Play',
              onPressed: toggle,
              icon: Icon(
                playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              ),
            ),
          ],
        ),
        Row(
          children: [
            Text(
              '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}',
            ),
            Expanded(
              child: Slider(
                value: seconds.toDouble(),
                max: length.toDouble(),
                onChanged: (v) => setState(() {
                  seconds = v.round();
                  if (seconds == length) timer?.cancel();
                }),
              ),
            ),
            const Text('3:38'),
          ],
        ),
      ],
    );
  }
}
