import 'package:color_blindness/color_blindness.dart';
import 'package:example/main.dart';
import 'package:example/studio_model.dart';
import 'package:example/widgets/comparison_feed.dart';
import 'package:example/widgets/export_dialog.dart';
import 'package:example/widgets/studio_controls.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_color_utilities/hct/hct.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('renders comparison feed on desktop and mobile cleanly', (
    tester,
  ) async {
    for (final size in const [
      Size(1280, 900),
      Size(390, 844),
      Size(320, 568),
    ]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(ColorBlindnessExampleApp(key: ValueKey(size)));
      await tester.pumpAndSettle();

      final toolbar = tester.getRect(find.byType(SeedToolbar));
      expect(toolbar.center.dx, closeTo(size.width / 2, 1));
      expect(toolbar.bottom, closeTo(size.height - 16, 1));
      expect(toolbar.height, lessThan(80));
      expect(find.text('Color Blindness'), findsOneWidget);
      expect(find.byType(BackButton), findsNothing);
      expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);
      expect(find.text('Original'), findsWidgets);
      expect(find.text('Deuteranopia'), findsWidgets);

      await tester.scrollUntilVisible(
        find.byWidgetPredicate(
          (widget) =>
              widget is ComparisonPairRow && widget.kind == SpecimenKind.tasks,
        ),
        220,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Trail checklist'), findsWidgets);
      expect(tester.takeException(), isNull);
    }
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets(
    'Get code copies snippets and both palette columns on a narrow screen',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 568));
      final messenger = tester.binding.defaultBinaryMessenger;
      String? copied;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = call.arguments['text'] as String;
        }
        return null;
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(SystemChannels.platform, null);
        tester.binding.setSurfaceSize(null);
      });
      await tester.pumpWidget(const ColorBlindnessExampleApp());
      final pair = tester.widget<ComparisonPairRow>(
        find.byType(ComparisonPairRow).first,
      );
      await tester.tap(find.byTooltip('Get code'));
      await tester.pumpAndSettle();
      final snippet = tester
          .widget<SelectableText>(find.byType(SelectableText))
          .textSpan!;
      expect(
        snippet.children!.any((span) => span.toPlainText() == 'S'),
        isFalse,
      );
      expect(
        snippet.children!.any(
          (span) => span.toPlainText().contains('simulatedScheme'),
        ),
        isTrue,
      );
      final highlighted = <String, Color>{};
      snippet.visitChildren((span) {
        if (span is TextSpan &&
            span.text != null &&
            span.style?.color != null) {
          highlighted[span.text!] = span.style!.color!;
        }
        return true;
      });
      expect(
        highlighted.keys,
        containsAll([
          'final',
          'ColorScheme',
          'fromSeed',
          'simulateColorBlindness',
          '0xFF006C51',
        ]),
      );
      expect(highlighted['ColorScheme'], isNot(highlighted['fromSeed']));
      expect(highlighted, isNot(contains('S')));
      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();
      expect(copied, contains('ColorBlindnessType.deuteranopia'));
      expect(copied, snippet.toPlainText());
      final tabsY = tester.getCenter(find.text('Contrast')).dy;
      await tester.tap(find.text('Contrast'));
      await tester.pumpAndSettle();
      expect(tester.getCenter(find.text('Contrast')).dy, tabsY);
      expect(find.text('Minimum 4.5:1'), findsOneWidget);
      expect(find.text('Pass'), findsNWidgets(2));
      expect(
        find.text('Both colors pass in every vision mode.'),
        findsOneWidget,
      );
      final samples = tester
          .widgetList<Text>(
            find.descendant(
              of: find.byType(ExportDialog),
              matching: find.text('Alpine Lake Loop'),
            ),
          )
          .toList();
      expect(samples.map((sample) => sample.style!.color), [
        pair.simulated.primary,
        pair.simulated.secondary,
      ]);
      final ratio = colorContrastRatio(
        pair.simulated.primary,
        pair.simulated.surface,
      );
      expect(find.text('${ratio.toStringAsFixed(2)}:1'), findsWidgets);
      await tester.tap(find.text('Copy test'));
      await tester.pumpAndSettle();
      expect(copied, contains('colorBlindnessAssertContrast'));
      await tester.tap(find.text('Palette'));
      await tester.pumpAndSettle();
      expect(tester.getCenter(find.text('Contrast')).dy, tabsY);
      final dialog = find.byType(Dialog);
      for (final label in [
        'Original',
        pair.simulation.label,
        'Primary Container',
        'Error',
      ]) {
        expect(
          find.descendant(of: dialog, matching: find.text(label)),
          findsOneWidget,
        );
      }
      for (final color in [pair.original.primary, pair.simulated.primary]) {
        final hex = encodeHex(color);
        await tester.tap(
          find.descendant(of: dialog, matching: find.text(hex)).first,
        );
        await tester.pumpAndSettle();
        expect(copied, hex);
        expect(find.text('Copied $hex'), findsOneWidget);
      }
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      expect(dialog, findsNothing);
    },
  );

  testWidgets(
    'contrast shows pass and fail samples and cycles through failures',
    (tester) async {
      const seed = Color(0xFF006C51);
      final scheme = ColorScheme.fromSeed(seedColor: seed).copyWith(
        primary: Colors.white,
        secondary: Colors.black,
        surface: Colors.white,
      );
      const vision = ColorBlindnessType.deuteranopia;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ExportDialog(
              seed: seed,
              original: scheme,
              simulated: scheme.simulateColorBlindness(vision),
              vision: vision,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Contrast'));
      await tester.pumpAndSettle();
      final issues = colorBlindnessContrastIssues(
        scheme,
        includeOnRoles: false,
      );
      expect(issues, hasLength(ColorBlindnessType.values.length));
      expect(find.text('Fail'), findsOneWidget);
      expect(find.text('Pass'), findsOneWidget);
      await tester.tap(find.text('Next failure'));
      await tester.pumpAndSettle();
      expect(find.text('Tritanopia'), findsOneWidget);
      expect(find.text('1.00:1'), findsWidgets);
      final updated = scheme.simulateColorBlindness(
        ColorBlindnessType.tritanopia,
      );
      final expected = colorContrastRatio(updated.secondary, updated.surface);
      expect(find.text('${expected.toStringAsFixed(2)}:1'), findsOneWidget);
    },
  );

  testWidgets('Back returns to the route that opened the simulator', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Text('Gallery'))),
    );
    Navigator.of(tester.element(find.text('Gallery'))).push(
      MaterialPageRoute<void>(
        builder: (_) => SimulatorHome(onToggleDarkMode: (_) {}),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Gallery'), findsOneWidget);
    expect(find.byType(SimulatorHome), findsNothing);
  });

  testWidgets(
    'dragging the hue strip updates both previews and the hex field',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 568));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const ColorBlindnessExampleApp());
      final field = find.byType(TextField);
      await tester.enterText(field, '#0000FF');
      await tester.pumpAndSettle();
      final slider = find.descendant(
        of: find.byType(SeedToolbar),
        matching: find.byType(Slider),
      );
      expect(
        tester.widget<Slider>(slider).value,
        closeTo(Hct.fromInt(0xFF0000FF).hue, .01),
      );
      final row = find.byType(ComparisonPairRow).first;
      final before = tester.widget<ComparisonPairRow>(row);
      final rect = tester.getRect(slider);
      final gesture = await tester.startGesture(rect.center);
      await gesture.moveBy(Offset(-rect.width * .3, 0));
      await tester.pump();
      final after = tester.widget<ComparisonPairRow>(row);
      expect(after.original.primary, isNot(before.original.primary));
      expect(after.simulated.primary, isNot(before.simulated.primary));
      expect(tester.widget<Slider>(slider).value, lessThan(120));
      expect(
        tester.widget<TextField>(field).controller!.text,
        isNot('#0000FF'),
      );
      await gesture.up();
      await tester.pumpAndSettle();
    },
  );

  testWidgets('the hue strip keeps HCT tone steady and typed seeds exact', (
    tester,
  ) async {
    await tester.pumpWidget(const ColorBlindnessExampleApp());
    final slider = find.descendant(
      of: find.byType(SeedToolbar),
      matching: find.byType(Slider),
    );
    for (final hue in [0.0, 60.0, 120.0, 180.0, 240.0, 300.0, 359.0]) {
      tester.widget<Slider>(slider).onChanged!(hue);
      await tester.pump();
      final color = tester.widget<SeedToolbar>(find.byType(SeedToolbar)).color;
      final hct = Hct.fromInt(color.toARGB32());
      expect(hct.tone, closeTo(60, .25));
      expect(hct.hue, closeTo(hue, 1));
    }
    await tester.enterText(find.byType(TextField), '#FAF8F7');
    await tester.pumpAndSettle();
    expect(
      tester.widget<SeedToolbar>(find.byType(SeedToolbar)).color,
      const Color(0xFFFAF8F7),
    );
  });

  testWidgets('vision menu opens in place and applies a selection', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const ColorBlindnessExampleApp());
    await tester.tap(find.byTooltip('Choose color vision deficiency').first);
    await tester.pump();
    final item = find.text('Protanopia');
    final position = tester.getRect(item);
    await tester.pumpAndSettle();
    expect(tester.getRect(item), position);
    await tester.tap(item);
    await tester.pumpAndSettle();
    expect(find.text('Red-blind dichromacy'), findsNothing);
    expect(
      tester
          .widget<ComparisonPairRow>(find.byType(ComparisonPairRow).first)
          .simulation,
      ColorBlindnessType.protanopia,
    );
  });

  testWidgets('respects user system theme and toggles dark mode cleanly', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() {
      tester.platformDispatcher.clearPlatformBrightnessTestValue();
      tester.binding.setSurfaceSize(null);
    });

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpWidget(const ColorBlindnessExampleApp());
    await tester.pumpAndSettle();

    final darkRow = tester.widget<ComparisonPairRow>(
      find.byType(ComparisonPairRow).first,
    );
    expect(darkRow.original.brightness, Brightness.dark);

    await tester.tap(find.byTooltip('Toggle dark mode'));
    await tester.pumpAndSettle();
    final lightRow = tester.widget<ComparisonPairRow>(
      find.byType(ComparisonPairRow).first,
    );
    expect(lightRow.original.brightness, Brightness.light);
    expect(tester.takeException(), isNull);
  });

  testWidgets('applies hex seeds, switches vision and opens code modal', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const ColorBlindnessExampleApp());
    await tester.pumpAndSettle();

    final field = find.byType(TextField).first;
    await tester.tap(field);
    await tester.pumpAndSettle();
    final controller = tester.widget<TextField>(field).controller!;
    expect(controller.selection.textInside(controller.text), controller.text);
    await tester.tapAt(tester.getCenter(field) + const Offset(12, 0));
    await tester.pumpAndSettle();
    expect(controller.selection.isCollapsed, isTrue);
    await tester.enterText(field, '#ED735A');
    await tester.pumpAndSettle();
    expect(find.text('#ED735A'), findsOneWidget);

    await tester.enterText(field, 'bad');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Enter six hex digits'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(SeedToolbar),
        matching: find.byType(Slider),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Enter six hex digits'), findsNothing);
    await tester.tap(find.byTooltip('Next · Tritanopia'));
    await tester.pumpAndSettle();
    final updated = tester.widget<ComparisonPairRow>(
      find.byType(ComparisonPairRow).first,
    );
    expect(updated.simulation, ColorBlindnessType.tritanopia);

    await tester.tap(find.byTooltip('Previous · Deuteranopia'));
    await tester.pumpAndSettle();
    final steppedBack = tester.widget<ComparisonPairRow>(
      find.byType(ComparisonPairRow).first,
    );
    expect(steppedBack.simulation, ColorBlindnessType.deuteranopia);

    await tester.tap(find.text('Get code'));
    await tester.pumpAndSettle();
    expect(find.text('Contrast'), findsOneWidget);
    expect(find.text('Copy'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
