import 'package:color_blindness/color_blindness.dart';
import 'package:material_ui/material_ui.dart';

import 'studio_model.dart';
import 'widgets/comparison_feed.dart';
import 'widgets/export_dialog.dart';
import 'widgets/studio_controls.dart';

void main() => runApp(const ColorBlindnessExampleApp());

class const ColorBlindnessExampleApp({super.key}) extends StatefulWidget {
  @override
  State<ColorBlindnessExampleApp> createState() =>
      _ColorBlindnessExampleAppState();
}

class _ColorBlindnessExampleAppState extends State<ColorBlindnessExampleApp> {
  ThemeMode _themeMode = ThemeMode.system;

  ThemeData _buildStudioTheme(Brightness brightness, StudioPalette palette) {
    return ThemeData(
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: palette.ink,
        brightness: brightness,
        dynamicSchemeVariant: DynamicSchemeVariant.neutral,
      ),
      scaffoldBackgroundColor: palette.paper,
      menuButtonTheme: MenuButtonThemeData(
        style: MenuItemButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  void _toggleTheme(Brightness currentBrightness) {
    setState(() {
      _themeMode = currentBrightness == Brightness.dark
          ? ThemeMode.light
          : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Color Blindness Simulator',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      themeAnimationDuration: const Duration(milliseconds: 220),
      themeAnimationCurve: kStudioEaseOut,
      theme: _buildStudioTheme(Brightness.light, StudioPalette.light),
      darkTheme: _buildStudioTheme(Brightness.dark, StudioPalette.dark),
      home: SimulatorHome(onToggleDarkMode: _toggleTheme),
    );
  }
}

class const SimulatorHome({
  super.key,
  required final ValueChanged<Brightness> onToggleDarkMode,
}) extends StatefulWidget {
  @override
  State<SimulatorHome> createState() => _SimulatorHomeState();
}

class _SimulatorHomeState extends State<SimulatorHome> {
  static final _hexPattern = RegExp(r'^[0-9a-fA-F]{6}$');

  Color _seedColor = const Color(0xFF006C51);
  late final TextEditingController _seedController = TextEditingController(
    text: encodeHex(_seedColor),
  );
  String? _seedError;

  ColorBlindnessType _simulation = ColorBlindnessType.deuteranopia;

  @override
  void dispose() {
    _seedController.dispose();
    super.dispose();
  }

  void _applySeedInput(String value, {bool validate = false}) {
    final normalized = value.trim().replaceFirst(RegExp(r'^#'), '');
    if (_hexPattern.hasMatch(normalized)) {
      setState(() {
        _seedColor = Color(0xFF000000 | int.parse(normalized, radix: 16));
        _seedError = null;
      });
    } else if (validate || _seedError != null) {
      setState(() => _seedError = 'Enter six hex digits');
    }
  }

  void _selectSeed(Color color) {
    setState(() {
      _seedColor = color;
      _seedController.text = encodeHex(color);
      _seedError = null;
    });
  }

  Future<void> _showGuideDialog() {
    return showDialog<void>(
      context: context,
      builder: (context) {
        final palette = StudioPalette.of(context);
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: palette.surface,
          title: Text(
            'How it works',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w600,
              color: palette.ink,
            ),
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: const SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _GuideRow(
                    title: 'Compare side by side',
                    body: 'Drag the color strip or enter a hex code, then choose a vision type. The illustration uses fixed colors so you can compare it while changing the Material theme.',
                  ),
                  _GuideRow(
                    title: 'Inspect palette roles',
                    body: 'Choose Get code and open Palette to compare Material roles. Tap a value to copy its hex code.',
                  ),
                  _GuideRow(
                    title: 'Ready-to-paste Dart',
                    body: 'Get code includes the simulated theme and a Contrast tab with live ratios and a test you can copy.',
                  ),
                ],
              ),
            ),
          ),
          actions: [
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: palette.ink,
                foregroundColor: isDark ? palette.paper : Colors.white,
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Done'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = StudioPalette.of(context);
    final activeBrightness = Theme.of(context).brightness;
    final original = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: activeBrightness,
    );
    final simulated = original.simulateColorBlindness(_simulation);

    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SeedToolbar(
          color: _seedColor,
          controller: _seedController,
          error: _seedError,
          select: _selectSeed,
          change: _applySeedInput,
          submit: (value) => _applySeedInput(value, validate: true),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, limits) {
            final compact = limits.maxWidth < 680;
            final horizontal = compact ? 16.0 : 28.0;

            final scrollHeader = limits.maxHeight < 500;
            final header = Column(
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1144),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        scrollHeader ? 0 : horizontal,
                        compact ? 6 : 16,
                        scrollHeader ? 0 : horizontal,
                        compact ? 6 : 12,
                      ),
                      child: StudioTopBar(
                        isDarkMode: activeBrightness == Brightness.dark,
                        onOpenCode: () => showDialog<void>(
                          context: context,
                          builder: (_) => ExportDialog(
                            seed: _seedColor,
                            original: original,
                            simulated: simulated,
                            vision: _simulation,
                          ),
                        ),
                        onToggleDarkMode: () =>
                            widget.onToggleDarkMode(activeBrightness),
                        onShowGuide: _showGuideDialog,
                      ),
                    ),
                  ),
                ),
                Divider(height: 1, color: palette.border),
              ],
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!scrollHeader) header,
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1144),
                      child: ListView(
                        padding: EdgeInsets.fromLTRB(
                          horizontal,
                          compact ? 6 : 16,
                          horizontal,
                          104,
                        ),
                        children: [
                          if (scrollHeader) header,
                          for (final kind in SpecimenKind.values)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: ComparisonPairRow(
                                kind: kind,
                                original: original,
                                simulated: simulated,
                                simulation: _simulation,
                                onSimulationChanged: (value) =>
                                    setState(() => _simulation = value),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class const _GuideRow({required final String title, required final String body})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final palette = StudioPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontWeight: FontWeight.w600, color: palette.ink),
          ),
          const SizedBox(height: 2),
          Text(
            body,
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: palette.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}
