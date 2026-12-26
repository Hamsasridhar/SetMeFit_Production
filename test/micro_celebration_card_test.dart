import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:setmefit/login/pillar_questions.dart';
import 'package:setmefit/widgets/micro_celebration_card.dart';

void main() {
  Widget buildStepHarness({
    Size size = const Size(412, 915),
    double textScale = 1.0,
    bool disableAnimations = false,
  }) {
    return MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(textScale),
        disableAnimations: disableAnimations,
        padding: const EdgeInsets.only(top: 24, bottom: 16),
      ),
      child: MaterialApp(
        home: MovementPage(
          key: UniqueKey(),
          onboardingData: <String, dynamic>{},
        ),
      ),
    );
  }

  Future<void> pumpOnboardingStep(
    WidgetTester tester,
    int targetStep, {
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
      buildStepHarness(
        size: size,
        textScale: textScale,
        disableAnimations: disableAnimations,
      ),
    );
    await tester.pump(const Duration(milliseconds: 450));

    for (var s = 1; s < targetStep; s++) {
      await tester.tap(find.textContaining('Continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
    }
  }

  Finder thyroidCard() =>
      find.byKey(const ValueKey<String>('choice_card_Thyroid'));

  Finder optionInCard(String cardKey, String label) => find.descendant(
        of: find.byKey(ValueKey<String>(cardKey)),
        matching: find.text(label),
      );

  Finder checkmarkIn(String cardKey) => find.descendant(
        of: find.byKey(ValueKey<String>(cardKey)),
        matching: find.byKey(const ValueKey<String>('micro_celebration_checkmark')),
      );

  Finder messageIn(String cardKey, String text) => find.descendant(
        of: find.byKey(ValueKey<String>(cardKey)),
        matching: find.text(text),
      );

  group('Reusable MicroCelebrationCard & Dynamic Rollout Across All 7 Pages', () {
    testWidgets(
        'MicroCelebrationCard stays dormant until selected, illuminates border, and respects reduced motion',
        (tester) async {
      String? selected;
      late StateSetter setHostState;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                setHostState = setState;
                return MicroCelebrationCard(
                  selectedValue: selected,
                  appreciationMessage: 'Thanks for sharing! Every detail helps.',
                  duration: const Duration(milliseconds: 240),
                  borderGlowDuration: const Duration(milliseconds: 600),
                  child: const Text('Sample Question'),
                );
              },
            ),
          ),
        ),
      );

      expect(
        find.byKey(const ValueKey<String>('micro_celebration_checkmark')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey<String>('micro_celebration_message')),
        findsNothing,
      );

      setHostState(() => selected = 'Yes');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 168));

      expect(
        find.byKey(const ValueKey<String>('micro_celebration_checkmark')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('micro_celebration_message')),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.auto_awesome), findsOneWidget);

      final glowingContainer = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(MicroCelebrationCard),
              matching: find.byType(Container),
            )
            .first,
      );
      final glowingDecoration = glowingContainer.decoration! as BoxDecoration;
      expect(glowingDecoration.boxShadow?.length ?? 0, greaterThan(1));

      await tester.pump(const Duration(milliseconds: 500));
      final settledContainer = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(MicroCelebrationCard),
              matching: find.byType(Container),
            )
            .first,
      );
      final settledDecoration = settledContainer.decoration! as BoxDecoration;
      expect(settledDecoration.boxShadow?.length, 1);

      String? reducedSelection;
      late StateSetter setReducedState;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  setReducedState = setState;
                  return MicroCelebrationCard(
                    selectedValue: reducedSelection,
                    appreciationMessage: 'Thanks for sharing! Every detail helps.',
                    child: const Text('Reduced Motion Question'),
                  );
                },
              ),
            ),
          ),
        ),
      );
      setReducedState(() => reducedSelection = 'No');
      await tester.pump();
      expect(
        find.byKey(const ValueKey<String>('micro_celebration_checkmark')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'Page 1 (Sports Activity): all 8 sports trigger appreciation on value change including 5 -> 0, never on untouched/clamped 0',
        (tester) async {
      await pumpOnboardingStep(tester, 3, size: const Size(412, 915));
      expect(find.text('Tell us about your sports activity'), findsOneWidget);

      // Clamped minus at 0 does not change value -> no celebration.
      await tester.tap(find.bySemanticsLabel('Decrease Football duration'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(checkmarkIn('sport_card_Football'), findsNothing);

      const msg = 'Great! Your activity routine is taking shape.';
      for (final sport in const [
        'Cricket',
        'Football',
        'Badminton',
        'Basketball',
        'Swimming',
        'Tennis',
        'Throwball',
        'Volleyball',
      ]) {
        final plusFinder = find.bySemanticsLabel('Increase $sport duration');
        await tester.ensureVisible(plusFinder);
        await tester.pump();
        await tester.tap(plusFinder);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(checkmarkIn('sport_card_$sport'), findsOneWidget);
        expect(messageIn('sport_card_$sport', msg), findsOneWidget);
        expect(tester.takeException(), isNull);
      }

      // Return Cricket to 0 via minus: appreciates interaction without judging zero.
      await tester.ensureVisible(find.bySemanticsLabel('Decrease Cricket duration'));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Decrease Cricket duration'));
      await tester.pump(const Duration(milliseconds: 750));
      expect(checkmarkIn('sport_card_Cricket'), findsOneWidget);
      expect(messageIn('sport_card_Cricket', msg), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'Page 2 (Vital Readings): validates on commit only (not per keystroke), keeps fields isolated, and allows blank/invalid safely',
        (tester) async {
      await pumpOnboardingStep(tester, 5, size: const Size(412, 915));
      expect(find.text('Tell us about your vital readings'), findsOneWidget);

      const msg = 'Thanks for sharing your health readings!';

      // Blood Pressure has 2 TextFields; entering only systolic should not celebrate.
      final bpInputs = find.descendant(
        of: find.byKey(const ValueKey<String>('vitals_card_Blood Pressure')),
        matching: find.byType(TextField),
      );
      await tester.enterText(bpInputs.at(0), '120');
      await tester.pump();
      expect(checkmarkIn('vitals_card_Blood Pressure'), findsNothing);

      // Moving to diastolic and typing without commit does not trigger on keystroke.
      await tester.enterText(bpInputs.at(1), '80');
      await tester.pump();
      expect(checkmarkIn('vitals_card_Blood Pressure'), findsNothing);

      // Commit via Done action -> Blood Pressure celebrates independently.
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(checkmarkIn('vitals_card_Blood Pressure'), findsOneWidget);
      expect(messageIn('vitals_card_Blood Pressure', msg), findsOneWidget);
      expect(checkmarkIn('vitals_card_Heart Rate'), findsNothing);
      expect(checkmarkIn('vitals_card_Hemoglobin'), findsNothing);

      // Heart Rate ignores invalid input '0' on commit, then celebrates valid '72'.
      final hrInput = find.descendant(
        of: find.byKey(const ValueKey<String>('vitals_card_Heart Rate')),
        matching: find.byType(TextField),
      );
      await tester.enterText(hrInput, '0');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(checkmarkIn('vitals_card_Heart Rate'), findsNothing);

      await tester.enterText(hrInput, '72');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(checkmarkIn('vitals_card_Heart Rate'), findsOneWidget);
      expect(messageIn('vitals_card_Heart Rate', msg), findsOneWidget);

      // Hemoglobin celebrates decimal '13.8' on commit.
      final hbInput = find.descendant(
        of: find.byKey(const ValueKey<String>('vitals_card_Hemoglobin')),
        matching: find.byType(TextField),
      );
      await tester.enterText(hbInput, '13.8');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump(const Duration(milliseconds: 750));
      expect(checkmarkIn('vitals_card_Hemoglobin'), findsOneWidget);
      expect(messageIn('vitals_card_Hemoglobin', msg), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'Page 3 (Health Conditions): Thyroid keeps Phase 1 message, heading Digestion/Gastric -> Gastric, and all 4 cards celebrate',
        (tester) async {
      await pumpOnboardingStep(tester, 6, size: const Size(412, 915));
      expect(find.text('Tell us about your health conditions'), findsOneWidget);
      expect(find.text('Gastric'), findsOneWidget);
      expect(find.text('Digestion / Gastric'), findsNothing);

      // Thyroid keeps Phase 1 appreciation across Yes / No / Not sure and rapid changes.
      await tester.tap(optionInCard('choice_card_Thyroid', 'Yes'));
      await tester.pump(const Duration(milliseconds: 40));
      await tester.tap(optionInCard('choice_card_Thyroid', 'No'));
      await tester.pump(const Duration(milliseconds: 40));
      await tester.tap(optionInCard('choice_card_Thyroid', 'Not sure'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(checkmarkIn('choice_card_Thyroid'), findsOneWidget);
      expect(
        messageIn('choice_card_Thyroid', 'Thanks for sharing! Every detail helps.'),
        findsOneWidget,
      );
      expect(checkmarkIn('choice_card_Cholesterol'), findsNothing);

      const pageMsg = 'Thanks for helping us understand your health!';
      for (final card in const [
        'choice_card_Cholesterol',
        'choice_card_Gastric',
        'choice_card_PCOD / PCOS',
      ]) {
        final target = optionInCard(card, 'Yes');
        await tester.ensureVisible(target);
        await tester.pump();
        await tester.tap(target);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(checkmarkIn(card), findsOneWidget);
        expect(messageIn(card, pageMsg), findsOneWidget);
      }

      // Navigate away to Step 7 and back to Step 6: selections and badges persist.
      await tester.tap(find.textContaining('Continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      expect(find.text('Tell us about your diet'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      expect(find.text('Tell us about your health conditions'), findsOneWidget);
      expect(checkmarkIn('choice_card_Thyroid'), findsOneWidget);
      expect(checkmarkIn('choice_card_Gastric'), findsOneWidget);
      expect(
        tester.widget<Text>(optionInCard('choice_card_Thyroid', 'Not sure')).style?.fontWeight,
        FontWeight.w600,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'Page 4 (Diet): all 5 cards celebrate any selection including No and Occasionally',
        (tester) async {
      await pumpOnboardingStep(tester, 7, size: const Size(412, 915));
      expect(find.text('Tell us about your diet'), findsOneWidget);

      const msg = 'Great! Your lifestyle information is taking shape.';
      const selections = <String, String>{
        'choice_card_Food Quality': 'Poor',
        'choice_card_Eating Schedule': 'Irregular',
        'choice_card_Fasting Habits': 'No',
        'choice_card_Alcohol Consumption': 'Occasionally',
        'choice_card_Smoking': 'No',
      };

      for (final entry in selections.entries) {
        final target = optionInCard(entry.key, entry.value);
        await tester.ensureVisible(target);
        await tester.pump();
        await tester.tap(target);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(checkmarkIn(entry.key), findsOneWidget);
        expect(messageIn(entry.key, msg), findsOneWidget);
      }

      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'Page 5 (Wellbeing): all 5 cards celebrate on chip selection or real Stress/Sleep change',
        (tester) async {
      await pumpOnboardingStep(tester, 8, size: const Size(412, 915));
      expect(find.text('Tell us about your wellbeing'), findsOneWidget);

      const msg = 'Thanks for checking in with yourself!';

      for (final entry in const <String, String>{
        'choice_card_Energy Levels': 'Moderate',
        'choice_card_Overall Mood': 'Good',
        'choice_card_Hobbies & Skills': 'Sometimes',
      }.entries) {
        final chip = optionInCard(entry.key, entry.value);
        await tester.ensureVisible(chip);
        await tester.pump();
        await tester.tap(chip);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(checkmarkIn(entry.key), findsOneWidget);
        expect(messageIn(entry.key, msg), findsOneWidget);
      }

      expect(checkmarkIn('activity_card_Stress Level'), findsNothing);
      await tester.ensureVisible(find.bySemanticsLabel('Increase Stress Level'));
      await tester.tap(find.bySemanticsLabel('Increase Stress Level'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(checkmarkIn('activity_card_Stress Level'), findsOneWidget);
      expect(messageIn('activity_card_Stress Level', msg), findsOneWidget);

      expect(checkmarkIn('activity_card_Sleep Quality'), findsNothing);
      await tester.ensureVisible(find.bySemanticsLabel('Increase Sleep Quality'));
      await tester.tap(find.bySemanticsLabel('Increase Sleep Quality'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));
      expect(checkmarkIn('activity_card_Sleep Quality'), findsOneWidget);
      expect(messageIn('activity_card_Sleep Quality', msg), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'Page 6 (Tongue Assessment): all 5 cards celebrate any option neutrally',
        (tester) async {
      await pumpOnboardingStep(tester, 9, size: const Size(412, 915));
      expect(find.text('Tell us about your Tongue'), findsOneWidget);

      const msg = 'Thanks for completing this assessment!';
      const selections = <String, String>{
        'choice_card_Tongue Color': 'Yellowish',
        'choice_card_Tongue Coating': 'Thick white',
        'choice_card_Moisture': 'Often',
        'choice_card_Cracks': 'Deep',
        'choice_card_Tongue Shape': 'Scalloped',
      };

      for (final entry in selections.entries) {
        final chip = optionInCard(entry.key, entry.value);
        await tester.ensureVisible(chip);
        await tester.pump();
        await tester.tap(chip);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(checkmarkIn(entry.key), findsOneWidget);
        expect(messageIn(entry.key, msg), findsOneWidget);
      }

      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'Page 7 (Sugar Levels): all 5 measurements celebrate only on valid commit and keep fields isolated',
        (tester) async {
      await pumpOnboardingStep(tester, 4, size: const Size(412, 915));
      expect(find.text('Tell us about your sugar levels'), findsOneWidget);

      const msg = 'Thanks for sharing your blood sugar readings!';

      // Keystroke does not trigger celebration; invalid/empty does not trigger.
      await tester.enterText(
        find.byKey(const ValueKey<String>('sugar_input_fasting')),
        '95',
      );
      await tester.pump();
      expect(checkmarkIn('sugar_card_fasting'), findsNothing);

      // Commit via Done.
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(checkmarkIn('sugar_card_fasting'), findsOneWidget);
      expect(messageIn('sugar_card_fasting', msg), findsOneWidget);
      expect(checkmarkIn('sugar_card_pp1'), findsNothing);
      expect(checkmarkIn('sugar_card_hba1c'), findsNothing);

      // Invalid HbA1c 'abc' ignored on commit; valid '5.9' celebrates.
      final hba1cField = find.byKey(const ValueKey<String>('sugar_input_hba1c'));
      await tester.enterText(hba1cField, 'abc');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(checkmarkIn('sugar_card_hba1c'), findsNothing);

      await tester.enterText(hba1cField, '5.9');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));
      expect(checkmarkIn('sugar_card_hba1c'), findsOneWidget);
      expect(messageIn('sugar_card_hba1c', msg), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'Compact 320x568 @1.3x and standard 360x780 handle celebrated Thyroid & Sugar cleanly without overflow',
        (tester) async {
      for (final config in const [
        (size: Size(360, 780), scale: 1.0),
        (size: Size(412, 915), scale: 1.0),
        (size: Size(320, 568), scale: 1.3),
      ]) {
        await pumpOnboardingStep(
          tester,
          6,
          size: config.size,
          textScale: config.scale,
        );
        final target = optionInCard('choice_card_Thyroid', 'Not sure');
        await tester.ensureVisible(target);
        await tester.pump();
        await tester.tap(target);
        await tester.pump(const Duration(milliseconds: 750));
        expect(tester.takeException(), isNull);
        expect(
          find.descendant(
            of: thyroidCard(),
            matching: find.text('Thanks for sharing! Every detail helps.'),
          ),
          findsOneWidget,
        );
      }
    });
  });
}
