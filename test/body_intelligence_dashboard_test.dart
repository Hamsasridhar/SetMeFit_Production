import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:setmefit/aiplanpages/body_results_screen.dart';
import 'package:setmefit/aiplanpages/fitness_goal_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    try {
      Supabase.instance.client;
    } catch (_) {
      await Supabase.initialize(
        url: 'https://test.supabase.co',
        publishableKey: 'test-anon-key',
        authOptions: const FlutterAuthClientOptions(
          localStorage: EmptyLocalStorage(),
        ),
      );
    }
  });

  Future<void> pumpBodyDashboard(
    WidgetTester tester, {
    Size size = const Size(412, 915),
    double textScale = 1.0,
    bool disableAnimations = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
          disableAnimations: disableAnimations,
          padding: const EdgeInsets.only(top: 24, bottom: 16),
        ),
        child: const MaterialApp(home: BodyResultsScreen()),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();
  }

  group('Refined Zain Body Insights Dashboard', () {
    testWidgets(
      'removes central silhouette/scan section and removes all occurrences of Biometric while preserving all 13 metrics',
      (tester) async {
        await pumpBodyDashboard(tester);
        expect(tester.takeException(), isNull);

        // Central silhouette / scan section removed completely.
        expect(
          find.byKey(const ValueKey<String>('zain_body_stage')),
          findsNothing,
        );
        expect(find.text('2.5D ORBIT'), findsNothing);
        expect(find.text('BIOMETRIC SCAN'), findsNothing);
        expect(find.text('BIOMETRIC BREAKDOWN'), findsNothing);

        // Header, summary, and overview hierarchy preserved.
        expect(find.text('Zain from SetMeFit'), findsOneWidget);
        expect(find.text('YOUR BODY INSIGHTS'), findsOneWidget);
        expect(find.text('Body Analysis Summary'), findsOneWidget);
        expect(find.text('BODY METRICS OVERVIEW'), findsOneWidget);
        expect(find.text('13 METRICS'), findsOneWidget);

        // No user-visible Text widget contains "biometric" or "bio-metric".
        final allTexts = tester.widgetList<Text>(find.byType(Text));
        for (final textWidget in allTexts) {
          final content =
              (textWidget.data ?? textWidget.textSpan?.toPlainText() ?? '')
                  .toLowerCase();
          expect(
            content.contains('biometric'),
            isFalse,
            reason: 'Found forbidden word in "$content"',
          );
          expect(
            content.contains('bio-metric'),
            isFalse,
            reason: 'Found forbidden word in "$content"',
          );
        }

        // All 13 preserved metric cards & 4 categories render.
        const allMetrics = [
          'BMI',
          'Body Fat Rate (%)',
          'Muscle Mass (kg)',
          'Body Moisture Rate (%)',
          'Visceral Fat',
          'Bone Mass (kg)',
          'BMR (kcal/day)',
          'Protein (kg)',
          'Obesity Levels',
          'Subcutaneous Fat %',
          'Lean Mass (kg)',
          'Body Type',
          'Standard Weight (kg)',
        ];
        for (final metric in allMetrics) {
          expect(
            find.byKey(ValueKey<String>('metric_card_$metric')),
            findsOneWidget,
          );
        }
        expect(
          find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter is ElectrifyingGaugePainter,
          ),
          findsNWidgets(13),
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'metric cards expand smoothly with one expanded per category and collapse on second tap',
      (tester) async {
        await pumpBodyDashboard(tester);

        // Expand Body Fat Rate (%) inside Body Composition.
        final bfCard = find.byKey(
          const ValueKey<String>('metric_card_Body Fat Rate (%)'),
        );
        await tester.ensureVisible(bfCard);
        await tester.pumpAndSettle();
        await tester.tap(bfCard);
        await tester.pumpAndSettle();
        expect(
          find.byKey(
            const ValueKey<String>('metric_details_Body Fat Rate (%)'),
          ),
          findsOneWidget,
        );

        // Tap Visceral Fat in the same category -> replaces Body Fat Rate (%) expansion.
        final vfCard = find.byKey(
          const ValueKey<String>('metric_card_Visceral Fat'),
        );
        await tester.scrollUntilVisible(
          vfCard,
          120,
          scrollable: find
              .descendant(
                of: find.byKey(const ValueKey<String>('body_insights_scroll')),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.pumpAndSettle();
        await tester.tap(vfCard);
        await tester.pumpAndSettle();
        expect(
          find.byKey(
            const ValueKey<String>('metric_details_Body Fat Rate (%)'),
          ),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey<String>('metric_details_Visceral Fat')),
          findsOneWidget,
        );

        // Tap Visceral Fat again -> collapses cleanly.
        await tester.ensureVisible(vfCard);
        await tester.pumpAndSettle();
        await tester.tap(vfCard);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('metric_details_Visceral Fat')),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'tapping Summary card expands collapsed category, highlights & expands target metric, and bottom CTA works',
      (tester) async {
        await pumpBodyDashboard(tester);

        // Collapse Weight & Classification category first.
        final classToggle = find.byKey(
          const ValueKey<String>('category_toggle_classification'),
        );
        await tester.ensureVisible(classToggle);
        await tester.tap(classToggle);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 260));

        // Scroll back up to Summary and tap BMI Index summary tile.
        final summaryBmi = find.byKey(
          const ValueKey<String>('summary_tile_BMI'),
        );
        await tester.ensureVisible(summaryBmi);
        await tester.tap(summaryBmi);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));

        // Target category auto-expanded and BMI metric card details opened.
        expect(
          find.byKey(const ValueKey<String>('metric_details_BMI')),
          findsOneWidget,
        );

        // Last metric card still clears fixed bottom CTA cleanly when scrolled to bottom.
        final lastMetric = find.byKey(
          const ValueKey<String>('metric_card_Body Type'),
        );
        await tester.scrollUntilVisible(
          lastMetric,
          240,
          scrollable: find
              .descendant(
                of: find.byKey(const ValueKey<String>('body_insights_scroll')),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.pump();
        final ctaButtonRect = tester.getRect(
          find.byType(LiquidGlassPlanButton),
        );
        final lastCardRect = tester.getRect(lastMetric);
        expect(lastCardRect.bottom, lessThanOrEqualTo(ctaButtonRect.top));

        // Bottom CTA opens FitnessGoalScreen.
        await tester.tap(find.text('GET STARTED WITH AI PLAN'));
        await tester.pumpAndSettle();
        expect(find.byType(FitnessGoalScreen), findsOneWidget);
      },
    );

    testWidgets(
      'staggered entrance animates sections sequentially, draws circular arcs from 0 to actual values, and ignores unrelated rebuilds',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const MediaQuery(
            data: MediaQueryData(
              size: Size(412, 915),
              padding: EdgeInsets.only(top: 24, bottom: 16),
            ),
            child: MaterialApp(home: BodyResultsScreen()),
          ),
        );
        await tester.pump();

        // Early in sequence (~180ms): arcs begin empty (0.0) while header enters first.
        await tester.pump(const Duration(milliseconds: 180));
        final gaugesEarly = tester
            .widgetList<CustomPaint>(
              find.byWidgetPredicate(
                (w) =>
                    w is CustomPaint && w.painter is ElectrifyingGaugePainter,
              ),
            )
            .map((cp) => (cp.painter! as ElectrifyingGaugePainter).progress)
            .toList();
        expect(gaugesEarly, hasLength(13));
        expect(gaugesEarly.every((p) => p == 0.0), isTrue);

        // Mid-sequence (~850ms): early arcs drawing cleanly while later ones lag behind.
        await tester.pump(const Duration(milliseconds: 670));
        final gaugesMid = tester
            .widgetList<CustomPaint>(
              find.byWidgetPredicate(
                (w) =>
                    w is CustomPaint && w.painter is ElectrifyingGaugePainter,
              ),
            )
            .map((cp) => (cp.painter! as ElectrifyingGaugePainter).progress)
            .toList();
        expect(gaugesMid.first, greaterThan(0.0));
        expect(gaugesMid.last, lessThan(gaugesMid.first));
        expect(tester.takeException(), isNull);

        // Settled: every circular gauge reaches its actual target > 0.
        await tester.pumpAndSettle();
        final gaugesSettled = tester
            .widgetList<CustomPaint>(
              find.byWidgetPredicate(
                (w) =>
                    w is CustomPaint && w.painter is ElectrifyingGaugePainter,
              ),
            )
            .map((cp) => (cp.painter! as ElectrifyingGaugePainter).progress)
            .toList();
        expect(gaugesSettled.every((p) => p > 0.05 && p <= 1.0), isTrue);

        // Expanding a single metric card does not reset gauge progress back to 0.
        await tester.tap(
          find.byKey(const ValueKey<String>('metric_card_Body Fat Rate (%)')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 60));
        final gaugesAfterTap = tester
            .widgetList<CustomPaint>(
              find.byWidgetPredicate(
                (w) =>
                    w is CustomPaint && w.painter is ElectrifyingGaugePainter,
              ),
            )
            .map((cp) => (cp.painter! as ElectrifyingGaugePainter).progress)
            .toList();
        expect(gaugesAfterTap, equals(gaugesSettled));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'staggered entrance animates sections sequentially, draws circular arcs from 0 to actual values, and ignores unrelated rebuilds',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const MediaQuery(
            data: MediaQueryData(
              size: Size(412, 915),
              padding: EdgeInsets.only(top: 24, bottom: 16),
            ),
            child: MaterialApp(home: BodyResultsScreen()),
          ),
        );
        await tester.pump();

        // Early in sequence (~180ms): arcs begin empty (0.0) while header enters first.
        await tester.pump(const Duration(milliseconds: 180));
        final gaugesEarly = tester
            .widgetList<CustomPaint>(
              find.byWidgetPredicate(
                (w) =>
                    w is CustomPaint && w.painter is ElectrifyingGaugePainter,
              ),
            )
            .map((cp) => (cp.painter! as ElectrifyingGaugePainter).progress)
            .toList();
        expect(gaugesEarly, hasLength(13));
        expect(gaugesEarly.every((p) => p == 0.0), isTrue);

        // Mid-sequence (~850ms): early arcs drawing cleanly while later ones lag behind.
        await tester.pump(const Duration(milliseconds: 670));
        final gaugesMid = tester
            .widgetList<CustomPaint>(
              find.byWidgetPredicate(
                (w) =>
                    w is CustomPaint && w.painter is ElectrifyingGaugePainter,
              ),
            )
            .map((cp) => (cp.painter! as ElectrifyingGaugePainter).progress)
            .toList();
        expect(gaugesMid.first, greaterThan(0.0));
        expect(gaugesMid.last, lessThan(gaugesMid.first));
        expect(tester.takeException(), isNull);

        // Settled: every circular gauge reaches its actual target > 0.
        await tester.pumpAndSettle();
        final gaugesSettled = tester
            .widgetList<CustomPaint>(
              find.byWidgetPredicate(
                (w) =>
                    w is CustomPaint && w.painter is ElectrifyingGaugePainter,
              ),
            )
            .map((cp) => (cp.painter! as ElectrifyingGaugePainter).progress)
            .toList();
        expect(gaugesSettled.every((p) => p > 0.05 && p <= 1.0), isTrue);

        // Expanding a single metric card does not reset gauge progress back to 0.
        await tester.tap(
          find.byKey(const ValueKey<String>('metric_card_Body Fat Rate (%)')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 60));
        final gaugesAfterTap = tester
            .widgetList<CustomPaint>(
              find.byWidgetPredicate(
                (w) =>
                    w is CustomPaint && w.painter is ElectrifyingGaugePainter,
              ),
            )
            .map((cp) => (cp.painter! as ElectrifyingGaugePainter).progress)
            .toList();
        expect(gaugesAfterTap, equals(gaugesSettled));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'renders responsively without overflow at 320x568 @1.3x, 360x780, 390x844, and 800x1200',
      (tester) async {
        for (final config in const [
          (size: Size(320, 568), scale: 1.3, reduce: true),
          (size: Size(360, 780), scale: 1.0, reduce: false),
          (size: Size(390, 844), scale: 1.0, reduce: false),
          (size: Size(800, 1200), scale: 1.0, reduce: false),
        ]) {
          await pumpBodyDashboard(
            tester,
            size: config.size,
            textScale: config.scale,
            disableAnimations: config.reduce,
          );
          expect(
            tester.takeException(),
            isNull,
            reason:
                'BodyResultsScreen should not overflow at ${config.size} @${config.scale}x',
          );
          expect(find.text('GET STARTED WITH AI PLAN'), findsOneWidget);
        }
      },
    );

    testWidgets(
      'exports top and metric-breakdown screenshots if ZAIN_PREVIEW_DIR is set',
      (tester) async {
        final outDir = Platform.environment['ZAIN_PREVIEW_DIR'];
        if (outDir == null || outDir.isEmpty) {
          return;
        }

        const dpr = 2.0;
        tester.view.devicePixelRatio = dpr;
        tester.view.physicalSize = const Size(412 * dpr, 915 * dpr);
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final boundaryKey = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            home: RepaintBoundary(
              key: boundaryKey,
              child: const BodyResultsScreen(),
            ),
          ),
        );
        Future<void> capture(String filename) async {
          final boundary =
              boundaryKey.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 2.0);
          final byteData = await image.toByteData(
            format: ui.ImageByteFormat.png,
          );
          if (byteData != null) {
            final file = File('$outDir\\$filename');
            await file.parent.create(recursive: true);
            await file.writeAsBytes(byteData.buffer.asUint8List());
          }
        }

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 780));
        await tester.runAsync(() => capture('zain_staggered_mid_entry.png'));

        await tester.pumpAndSettle();
        await tester.runAsync(() => capture('zain_refined_dashboard_top.png'));

        await tester.tap(
          find.byKey(const ValueKey<String>('metric_card_Body Fat Rate (%)')),
        );
        await tester.pumpAndSettle();

        await tester.drag(
          find.byKey(const ValueKey<String>('body_insights_scroll')),
          const Offset(0, -340),
        );
        await tester.pumpAndSettle();
        await tester.runAsync(
          () => capture('zain_refined_dashboard_metrics.png'),
        );
      },
    );

    testWidgets(
      'displays weighing-scale visual, section icons, and removes duplicate summary status clutter',
      (tester) async {
        await pumpBodyDashboard(tester);

        expect(
          find.byKey(const ValueKey<String>('summary_weight_card')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('summary_weight_scale_visual')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('summary_weight_value')),
          findsOneWidget,
        );
        expect(find.text('68.0'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('edit_weight_button')),
          findsOneWidget,
        );

        // Duplicate summary tags and repeated visceral indicator removed.
        expect(find.textContaining('Weight Class:'), findsNothing);
        expect(find.textContaining('Visceral:'), findsNothing);
        expect(find.textContaining('Target Wt:'), findsNothing);

        // Every section has its golden icon badge.
        for (final id in [
          'composition',
          'strength',
          'metabolism',
          'classification',
        ]) {
          expect(
            find.byKey(ValueKey<String>('category_icon_$id')),
            findsOneWidget,
          );
        }

        // Specific category icons match required domains.
        expect(find.byIcon(Icons.accessibility_new_rounded), findsAtLeast(1));
        expect(find.byIcon(Icons.fitness_center_rounded), findsAtLeast(1));
        expect(
          find.byIcon(Icons.local_fire_department_rounded),
          findsAtLeast(1),
        );
        expect(find.byIcon(Icons.monitor_weight_rounded), findsOneWidget);
      },
    );

    testWidgets(
      'weight edit validates invalid input, prevents duplicate submit, persists update, recalculates metrics, and handles failures',
      (tester) async {
        final savedCalls = <({double weight, double bmi})>[];
        var shouldFailSave = true;

        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(412, 915),
              padding: EdgeInsets.only(top: 24, bottom: 16),
            ),
            child: MaterialApp(
              home: BodyResultsScreen(
                onSaveWeight: (weight, bmi) async {
                  await Future<void>.delayed(const Duration(milliseconds: 80));
                  if (shouldFailSave) {
                    throw Exception('Network error');
                  }
                  savedCalls.add((weight: weight, bmi: bmi));
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Open weight edit bottom sheet.
        await tester.tap(
          find.byKey(const ValueKey<String>('edit_weight_button')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('weight_edit_sheet')),
          findsOneWidget,
        );

        final inputFinder = find.byKey(
          const ValueKey<String>('weight_edit_input'),
        );
        final saveFinder = find.byKey(
          const ValueKey<String>('weight_edit_save'),
        );

        // Reject empty, zero, negative, unreasonable (>300kg) inputs.
        for (final badCase in [
          (value: '', error: 'Please enter your weight in kg.'),
          (value: '0', error: 'Weight must be greater than 0 kg.'),
          (value: '-12', error: 'Weight must be greater than 0 kg.'),
          (
            value: '500',
            error: 'Enter a realistic weight between 20 and 300 kg.',
          ),
        ]) {
          await tester.enterText(inputFinder, badCase.value);
          await tester.tap(saveFinder);
          await tester.pump();
          expect(find.text(badCase.error), findsOneWidget);
          expect(
            find.byKey(const ValueKey<String>('weight_edit_sheet')),
            findsOneWidget,
          );
        }

        // Failure path keeps sheet open with clear error message.
        await tester.enterText(inputFinder, '75.5');
        await tester.tap(saveFinder);
        await tester.pump(const Duration(milliseconds: 150));
        expect(
          find.text('Unable to save weight right now. Please try again.'),
          findsOneWidget,
        );
        expect(savedCalls, isEmpty);

        // Success path: double-tap guard prevents duplicate submission & updates metrics.
        shouldFailSave = false;
        await tester.tap(saveFinder);
        await tester.pump(const Duration(milliseconds: 10));
        await tester.tap(saveFinder);
        await tester.pumpAndSettle();

        expect(savedCalls, hasLength(1));
        expect(savedCalls.first.weight, 75.5);
        expect(savedCalls.first.bmi, 25.5);
        expect(
          find.byKey(const ValueKey<String>('weight_edit_sheet')),
          findsNothing,
        );
        expect(find.text('75.5'), findsOneWidget);
        expect(find.text('25.5'), findsWidgets);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
