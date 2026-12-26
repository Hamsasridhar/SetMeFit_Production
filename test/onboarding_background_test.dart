import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:setmefit/login/pillar_questions.dart';
import 'package:setmefit/widgets/onboarding_ken_burns_background.dart';

void main() {
  test('Exact 9-image onboarding asset mapping order matches specification', () {
    expect(onboardingBackgrounds, [
      'assets/images/onboarding/running_fitness.webp',
      'assets/images/onboarding/yoga_wellness.webp',
      'assets/images/onboarding/sports_activity.webp',
      'assets/images/onboarding/blood_circulation.webp',
      'assets/images/onboarding/medical_vitals.webp',
      'assets/images/onboarding/heart_health.webp',
      'assets/images/onboarding/nutrition.webp',
      'assets/images/onboarding/sleep_wellness.webp',
      'assets/images/onboarding/tongue_health.webp',
    ]);
  });

  test('Each of the 9 onboarding pages has an adaptive 4-stop gradient stronger at text/CTA bands', () {
    expect(onboardingGradientSpecs.length, onboardingBackgrounds.length);
    for (int i = 0; i < onboardingGradientSpecs.length; i++) {
      final spec = onboardingGradientSpecs[i];
      expect(spec.stops, const [0.0, 0.36, 0.68, 1.0]);
      expect(spec.alphas.length, 4);
      // Top heading & bottom CTA scrims must be darker than the focal mid area.
      expect(spec.alphas.first, greaterThan(spec.alphas[1]));
      expect(spec.alphas.last, greaterThan(spec.alphas[2]));
    }
  });

  testWidgets('All 9 onboarding WebP assets load from asset bundle', (tester) async {
    for (final path in onboardingBackgrounds) {
      final data = await rootBundle.load(path);
      expect(data.lengthInBytes, greaterThan(0), reason: 'Empty asset: $path');
    }
  });

  testWidgets('Ken Burns animates 1.0x -> 1.08x forward & reverse, crossfades 400ms, keeps foreground stationary, and disposes cleanly', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MovementPage(
          onboardingData: const {
            'first_name': 'Luna',
            'last_name': 'Verma',
            'nickname': 'Luna',
          },
        ),
      ),
    );
    await tester.pump();

    // No video player widgets should remain in onboarding.
    expect(find.byType(OnboardingKenBurnsBackground), findsOneWidget);
    expect(find.byKey(ValueKey<String>(onboardingBackgrounds[0])), findsOneWidget);

    double currentScale() {
      final transform = tester.widget<Transform>(
        find.descendant(
          of: find.byType(OnboardingKenBurnsBackground),
          matching: find.byType(Transform),
        ).first,
      );
      return transform.transform.storage[0];
    }

    final initialTitleRect = tester.getRect(find.text('Tell us about your daily movement'));
    final initialCtaRect = tester.getRect(find.text('Continue →'));
    final headingText = tester.widget<Text>(find.text('Tell us about your daily movement'));
    expect(headingText.style?.shadows, isNotEmpty);

    final ctaButton = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(
      ctaButton.style?.foregroundColor?.resolve({}),
      Colors.white,
    );
    final ctaBg = ctaButton.style?.backgroundColor?.resolve({});
    expect(ctaBg, isNotNull);
    expect(ctaBg!.a, lessThan(0.5));

    expect(currentScale(), closeTo(1.0, 0.005));

    // Mid-cycle (~3.5s) scales smoothly between 1.0 and 1.08 while foreground stays stationary.
    await tester.pump(const Duration(milliseconds: 3500));
    final midScale = currentScale();
    expect(midScale, greaterThan(1.02));
    expect(midScale, lessThan(1.08));
    expect(tester.getRect(find.text('Tell us about your daily movement')), initialTitleRect);
    expect(tester.getRect(find.text('Continue →')), initialCtaRect);

    // Peak (7s) reaches ~1.08x.
    await tester.pump(const Duration(milliseconds: 3500));
    expect(currentScale(), closeTo(1.08, 0.005));

    // Reverse phase (~10.5s total -> 3.5s into reverse) zooms back smoothly toward 1.0x.
    await tester.pump(const Duration(milliseconds: 3500));
    final reverseScale = currentScale();
    expect(reverseScale, greaterThan(1.01));
    expect(reverseScale, lessThan(1.075));

    // Navigate forward through all 9 pages verifying exact image order & crossfade.
    for (int step = 1; step < 9; step++) {
      await tester.tap(find.text('Continue →'));
      await tester.pump();
      // During 400ms crossfade both incoming & outgoing slides use FadeTransition.
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byKey(ValueKey<String>(onboardingBackgrounds[step])), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(ValueKey<String>(onboardingBackgrounds[step - 1])), findsNothing);
    }

    // Last page displays "Finish →" and tongue_health.webp.
    expect(find.text('Finish →'), findsOneWidget);
    expect(find.byKey(ValueKey<String>(onboardingBackgrounds[8])), findsOneWidget);

    // Navigate backward to verify reverse crossfade works cleanly.
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.byKey(ValueKey<String>(onboardingBackgrounds[7])), findsOneWidget);
    expect(find.byKey(ValueKey<String>(onboardingBackgrounds[8])), findsNothing);

    // Disposing MovementPage must dispose all AnimationControllers without active ticker assertions.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  for (final size in const [
    Size(320, 568),
    Size(360, 800),
    Size(412, 915),
    Size(440, 956),
    Size(800, 1200),
  ]) {
    testWidgets('Onboarding renders full-screen background cleanly at ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
      const dpr = 2.0;
      tester.view.devicePixelRatio = dpr;
      tester.view.physicalSize = Size(size.width * dpr, size.height * dpr);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: MovementPage(onboardingData: const {}),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.takeException(), isNull);
      final bgRect = tester.getRect(find.byType(OnboardingKenBurnsBackground));
      expect(bgRect.width, closeTo(size.width, 0.1));
      expect(bgRect.height, closeTo(size.height, 0.1));
    });
  }
}
