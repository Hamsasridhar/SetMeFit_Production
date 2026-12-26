import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:setmefit/aiplanpages/body_results_screen.dart';
import 'package:setmefit/aiplanpages/fitness_goal_screen.dart';
import 'package:setmefit/aiplanpages/zain_welcome_screen.dart';
import 'package:setmefit/main_page.dart';
import 'package:setmefit/providers/health_score_engine.dart';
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

  Widget buildMainPage({int initialIndex = 1}) {
    return ProviderScope(
      overrides: [
        authUserIdProvider.overrideWith((ref) => Stream.value(null)),
        healthDataStreamProvider.overrideWith((ref) => Stream.value({})),
        initialHealthScoreProvider.overrideWith((ref) async => 650.0),
        userTargetsStreamProvider.overrideWith((ref) => Stream.value({})),
      ],
      child: MaterialApp(home: MainPage(initialIndex: initialIndex)),
    );
  }

  testWidgets(
    'AI Plan shows ZainWelcomeScreen with exact greeting, mascot, SetMeFit branding, and ZERO buttons, then auto-advances after ~7s to BodyResultsScreen',
    (tester) async {
      await tester.pumpWidget(buildMainPage(initialIndex: 0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byType(ZainWelcomeScreen), findsNothing);

      // Tap AI Plan in bottom navigation bar
      await tester.tap(find.text('AI Plan'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(ZainWelcomeScreen), findsOneWidget);
      expect(find.text('SetMeFit'), findsOneWidget);
      expect(find.text('Heyy Buddy! 👋'), findsOneWidget);
      expect(find.text("I'm your AI Planner Zain"), findsOneWidget);
      expect(find.text("I'll be helping you with"), findsOneWidget);
      expect(find.text('Health and Fitness 💪'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('zain_mascot_image')),
        findsOneWidget,
      );

      // Verify ZERO buttons, close icon, or clickable controls on ZainWelcomeScreen
      final welcomeScope = find.byType(ZainWelcomeScreen);
      expect(
        find.descendant(
          of: welcomeScope,
          matching: find.byType(ElevatedButton),
        ),
        findsNothing,
      );
      expect(
        find.descendant(of: welcomeScope, matching: find.byType(TextButton)),
        findsNothing,
      );
      expect(
        find.descendant(of: welcomeScope, matching: find.byType(IconButton)),
        findsNothing,
      );
      expect(
        find.descendant(of: welcomeScope, matching: find.byType(InkWell)),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey<String>('zain_welcome_close_button')),
        findsNothing,
      );
      expect(find.textContaining("Let's Go"), findsNothing);
      expect(find.byType(BodyResultsScreen), findsNothing);

      // Rapid repeated taps on AI Plan before 7s do not reset or duplicate navigation
      await tester.pump(const Duration(seconds: 3));
      await tester.tap(find.text('AI Plan'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('AI Plan'));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(ZainWelcomeScreen), findsOneWidget);
      expect(find.byType(BodyResultsScreen), findsNothing);

      // Advance past ~7 seconds total -> automatically transitions to BodyResultsScreen
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.byType(ZainWelcomeScreen), findsNothing);
      expect(find.byType(BodyResultsScreen), findsOneWidget);
      expect(find.text('YOUR BODY INSIGHTS'), findsOneWidget);
      expect(find.text('GET STARTED WITH AI PLAN'), findsOneWidget);

      // Repeated tap on AI Plan while on BodyResultsScreen stays on BodyResultsScreen
      await tester.tap(find.text('AI Plan'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byType(ZainWelcomeScreen), findsNothing);
      expect(find.byType(BodyResultsScreen), findsOneWidget);

      // Enter FitnessGoalScreen and press Back -> returns to BodyResultsScreen cleanly
      await tester.tap(find.text('GET STARTED WITH AI PLAN'));
      await tester.pumpAndSettle();
      expect(find.byType(FitnessGoalScreen), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(BodyResultsScreen), findsOneWidget);
      expect(find.byType(ZainWelcomeScreen), findsNothing);
    },
  );

  testWidgets(
    'Disposing ZainWelcomeScreen before 7s cancels timer cleanly without stray navigation, and returning replays welcome',
    (tester) async {
      await tester.pumpWidget(buildMainPage(initialIndex: 1));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(ZainWelcomeScreen), findsOneWidget);

      // Switch to Calculator tab early -> timer is cancelled cleanly in dispose()
      await tester.tap(find.text('Calculator'));
      await tester.pump(const Duration(seconds: 8));
      expect(find.byType(BodyResultsScreen), findsNothing);
      expect(tester.takeException(), isNull);

      // Switch back to AI Plan -> replays welcome, then auto-advances after ~7s
      await tester.tap(find.text('AI Plan'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(ZainWelcomeScreen), findsOneWidget);

      await tester.pump(const Duration(seconds: 7));
      await tester.pumpAndSettle();
      expect(find.byType(ZainWelcomeScreen), findsNothing);
      expect(find.byType(BodyResultsScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'ZainWelcomeScreen renders cleanly without overflow or mascot distortion across target mobile dimensions',
    (tester) async {
      const targetSizes = [
        Size(320, 568),
        Size(360, 780),
        Size(390, 844),
        Size(412, 915),
        Size(430, 932),
      ];

      final outDir = Platform.environment['ZAIN_WELCOME_PREVIEW_DIR'];

      for (final size in targetSizes) {
        const dpr = 2.0;
        tester.view.devicePixelRatio = dpr;
        tester.view.physicalSize = Size(size.width * dpr, size.height * dpr);

        final boundaryKey = GlobalKey();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authUserIdProvider.overrideWith((ref) => Stream.value(null)),
              healthDataStreamProvider.overrideWith((ref) => Stream.value({})),
              initialHealthScoreProvider.overrideWith((ref) async => 650.0),
              userTargetsStreamProvider.overrideWith((ref) => Stream.value({})),
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              home: RepaintBoundary(
                key: boundaryKey,
                child: const MainPage(initialIndex: 1),
              ),
            ),
          ),
        );

        await tester.pump();
        // Capture settled welcome appearance around ~3.5s (all greeting lines visible, ambient phase)
        await tester.pump(const Duration(milliseconds: 3500));
        expect(
          tester.takeException(),
          isNull,
          reason:
              'ZainWelcomeScreen overflowed at ${size.width}x${size.height}',
        );

        // Mascot preserves 1:1 aspect ratio without stretching or clipping.
        final mascotRect = tester.getRect(
          find.byKey(const ValueKey<String>('zain_mascot_image')),
        );
        expect((mascotRect.width - mascotRect.height).abs(), lessThan(1.0));
        expect(mascotRect.width, greaterThanOrEqualTo(120.0));

        if (outDir != null && outDir.isNotEmpty) {
          await tester.runAsync(() async {
            final boundary =
                boundaryKey.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            final image = await boundary.toImage(pixelRatio: 2.0);
            final byteData = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            if (byteData != null) {
              final file = File(
                '$outDir\\zain_welcome_v2_${size.width.toInt()}x${size.height.toInt()}.png',
              );
              await file.parent.create(recursive: true);
              await file.writeAsBytes(byteData.buffer.asUint8List());
            }
          });
        }

        // Complete the 7s timer cleanly before next iteration.
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
        expect(find.byType(BodyResultsScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      }

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );
}
