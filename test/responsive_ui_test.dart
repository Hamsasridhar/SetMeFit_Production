import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:setmefit/aiplanpages/body_results_screen.dart';
import 'package:setmefit/aiplanpages/fitness_goal_screen.dart';
import 'package:setmefit/main_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'https://example.supabase.co',
      anonKey: 'test-anon-key',
    );
  });

  Future<void> pumpWithViewport(
    WidgetTester tester,
    Widget child, {
    required Size size,
    double textScale = 1.0,
    EdgeInsets viewPadding = EdgeInsets.zero,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    tester.view.padding = FakeViewPadding(
      bottom: viewPadding.bottom,
      top: viewPadding.top,
      left: viewPadding.left,
      right: viewPadding.right,
    );
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.view.resetPadding();
    });

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: size,
              padding: viewPadding,
              textScaler: TextScaler.linear(textScale),
            ),
            child: child,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  group('FitnessGoalScreen responsive & scroll checks', () {
    for (final size in [
      const Size(320, 568),
      const Size(360, 780),
      const Size(430, 932),
    ]) {
      testWidgets('renders without overflow at ${size.width}x${size.height}', (tester) async {
        await pumpWithViewport(
          tester,
          const FitnessGoalScreen(
            gender: 'Male',
            weight: 72,
            height: 175,
            age: 26,
          ),
          size: size,
          viewPadding: const EdgeInsets.only(top: 24, bottom: 24),
        );

        final cards = find.byType(GoalCard);
        expect(cards, findsNWidgets(3));

        final size0 = tester.getSize(cards.at(0));
        final size1 = tester.getSize(cards.at(1));
        final size2 = tester.getSize(cards.at(2));

        // All 3 cards must have identical responsive dimensions.
        expect(size0, equals(size1));
        expect(size0, equals(size2));

        // Scroll to bottom so Keep Fit card is visible on small screens too.
        final scrollable = find.byType(Scrollable);
        expect(scrollable, findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Keep Fit'),
          120,
          scrollable: scrollable,
        );
        await tester.pumpAndSettle();

        final keepFitRect = tester.getRect(cards.at(2));
        expect(keepFitRect.bottom, lessThanOrEqualTo(size.height));
      });
    }

    testWidgets('handles 1.3x text scaling without overflow', (tester) async {
      await pumpWithViewport(
        tester,
        const FitnessGoalScreen(
          gender: 'Female',
          weight: 58,
          height: 164,
          age: 24,
        ),
        size: const Size(360, 640),
        textScale: 1.3,
        viewPadding: const EdgeInsets.only(top: 24, bottom: 24),
      );
      expect(find.text('Weight Loss'), findsOneWidget);
      expect(find.text('Muscle Build'), findsOneWidget);
      expect(find.text('Keep Fit'), findsOneWidget);
    });
  });

  group('BodyResultsScreen & MainPage bottom nav checks', () {
    for (final size in [
      const Size(320, 568),
      const Size(360, 780),
      const Size(430, 932),
    ]) {
      testWidgets('BodyResultsScreen aligned & overflow-free at ${size.width}x${size.height}', (tester) async {
        await pumpWithViewport(
          tester,
          const BodyResultsScreen(),
          size: size,
          viewPadding: const EdgeInsets.only(top: 24, bottom: 24),
        );

        // Allow staggered gauge animations to complete.
        await tester.pump(const Duration(seconds: 3));

        expect(find.text('YOUR BODY INSIGHTS'), findsOneWidget);
        expect(find.text('Subcutaneous Fat %'), findsOneWidget);
        expect(find.text('Standard Weight (kg)'), findsOneWidget);
        expect(find.text('Body Type'), findsOneWidget);

        // Verify all circular gauges align cleanly along the exact same X coordinate.
        final gauges = find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is ElectrifyingGaugePainter,
        );
        expect(gauges, findsWidgets);
        final firstLeft = tester.getTopLeft(gauges.first).dx;
        final count = gauges.evaluate().length;
        for (int i = 1; i < count; i++) {
          expect(
            tester.getTopLeft(gauges.at(i)).dx,
            moreOrLessEquals(firstLeft, epsilon: 0.5),
          );
        }
      });
    }

    testWidgets('MainPage bottom navigation bar has no overflow and respects SafeArea', (tester) async {
      await pumpWithViewport(
        tester,
        const MainPage(initialIndex: 1),
        size: const Size(320, 640),
        textScale: 1.25,
        viewPadding: const EdgeInsets.only(top: 24, bottom: 34),
      );
      await tester.pump(const Duration(milliseconds: 900));

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('AI Plan'), findsOneWidget);
      expect(find.text('FlashFit'), findsOneWidget);
      expect(find.text('Calculator'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);

      // Verify bottom nav text stays above the bottom SafeArea inset (640 - 34 = 606).
      final flashFitRect = tester.getRect(find.text('FlashFit'));
      expect(flashFitRect.bottom, lessThanOrEqualTo(640 - 34));

      // AI Plan opens on Zain Welcome Page first; navigate to Body Insights.
      expect(find.byKey(const ValueKey<String>('zain_welcome_page')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey<String>('zain_welcome_continue_button')));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 3));

      // Verify GET STARTED WITH AI PLAN button stays fixed at bottom of BodyResultsScreen
      // and bottom padding allows scrolling the last metric above it.
      final ctaFinder = find.text('GET STARTED WITH AI PLAN');
      expect(ctaFinder, findsOneWidget);
      final ctaRectBefore = tester.getRect(ctaFinder);

      final scrollRect = tester.getRect(find.byType(SingleChildScrollView));
      expect(scrollRect.bottom, greaterThan(ctaRectBefore.top));

      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Standard Weight (kg)'),
        200,
        scrollable: scrollable,
      );
      await tester.pumpAndSettle();

      await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -400));
      await tester.pumpAndSettle();

      final ctaRectAfter = tester.getRect(ctaFinder);
      expect(ctaRectAfter, equals(ctaRectBefore));

      final lastMetricRect = tester.getRect(find.text('Standard Weight (kg)'));
      expect(lastMetricRect.bottom, lessThanOrEqualTo(ctaRectAfter.top));

      // Verify BackdropFilter blur is strictly scoped to the button, not the whole screen.
      expect(find.byType(BackdropFilter), findsOneWidget);
      final blurRect = tester.getRect(find.byType(BackdropFilter));
      expect(blurRect.height, lessThan(80));

      // Verify tapping the glass button navigates to FitnessGoalScreen.
      await tester.tap(ctaFinder);
      await tester.pumpAndSettle();
      expect(find.byType(FitnessGoalScreen), findsOneWidget);
    });
  });
}
