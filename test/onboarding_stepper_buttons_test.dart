import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:setmefit/login/onboarding_ques.dart';
import 'package:setmefit/login/pillar_questions.dart';
import 'package:setmefit/widgets/onboarding_value_stepper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    const sharedPrefsChannel = MethodChannel(
      'plugins.flutter.io/shared_preferences',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(sharedPrefsChannel, (call) async {
          if (call.method == 'getAll') {
            return <String, dynamic>{};
          }
          return true;
        });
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

  Future<void> tapContinue(
    WidgetTester tester, {
    String label = 'Continue →',
  }) async {
    await tester.tap(find.text(label));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
  }

  TextField textFieldForKey(WidgetTester tester, String key) {
    return tester.widget<TextField>(find.byKey(ValueKey<String>(key)));
  }

  void expectTransparentContinueButton(WidgetTester tester, String label) {
    final finder = find.ancestor(
      of: find.text(label),
      matching: find.byType(ElevatedButton),
    );
    expect(finder, findsOneWidget);
    final button = tester.widget<ElevatedButton>(finder);
    expect(button.style?.foregroundColor?.resolve({}), Colors.white);
    final bg = button.style?.backgroundColor?.resolve({});
    expect(bg, isNotNull);
    expect(bg!.a, lessThan(0.5));
    expect(button.style?.elevation?.resolve({}), 0);
    expect(button.style?.side?.resolve({}), isNotNull);
  }

  testWidgets(
    'OnboardingFlow replaces HEIGHT and WEIGHT sliders with editable steppers and transparent Continue button',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: OnboardingFlow()));
      await tester.pump();

      // Page 0: Name page validation -> fill required fields and proceed.
      expectTransparentContinueButton(tester, 'NEXT ADVENTURE →');
      await tester.enterText(find.byType(TextField).at(0), 'Alex');
      await tester.enterText(find.byType(TextField).at(1), 'Mercer');
      await tester.tap(find.text('Ninja'));
      await tester.pump();

      await tester.tap(find.text('NEXT ADVENTURE →'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      // Page 1: Body stats (PHYSICAL VESSEL) -> no Sliders remain.
      expect(find.text('PHYSICAL VESSEL'), findsOneWidget);
      expect(find.byType(Slider), findsNothing);
      expectTransparentContinueButton(tester, 'NEXT ADVENTURE →');

      // Initial values: HEIGHT 170 cm, WEIGHT 70 kg -> BMI 24.2
      expect(
        textFieldForKey(tester, 'onboarding_input_height').controller?.text,
        '170',
      );
      expect(
        textFieldForKey(tester, 'onboarding_input_weight').controller?.text,
        '70',
      );
      expect(find.text('24.2'), findsOneWidget);

      // Step +1 on HEIGHT (170 -> 171) and -1 on WEIGHT (70 -> 69) -> BMI 23.6
      await tester.tap(find.bySemanticsLabel('Increase HEIGHT'));
      await tester.pump();
      expect(
        textFieldForKey(tester, 'onboarding_input_height').controller?.text,
        '171',
      );

      await tester.tap(find.bySemanticsLabel('Decrease WEIGHT'));
      await tester.pump();
      expect(
        textFieldForKey(tester, 'onboarding_input_weight').controller?.text,
        '69',
      );
      expect(find.text('23.6'), findsOneWidget);

      // Manual entry within bounds, above max clamping, below min clamping, and empty revert.
      final heightFinder = find.byKey(
        const ValueKey<String>('onboarding_input_height'),
      );
      await tester.tap(heightFinder);
      await tester.pump();
      await tester.enterText(heightFinder, '185');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(
        textFieldForKey(tester, 'onboarding_input_height').controller?.text,
        '185',
      );

      await tester.tap(heightFinder);
      await tester.pump();
      await tester.enterText(heightFinder, '999');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(
        textFieldForKey(tester, 'onboarding_input_height').controller?.text,
        '250',
      );

      await tester.tap(heightFinder);
      await tester.pump();
      await tester.enterText(heightFinder, '50');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(
        textFieldForKey(tester, 'onboarding_input_height').controller?.text,
        '100',
      );

      await tester.tap(heightFinder);
      await tester.pump();
      await tester.enterText(heightFinder, '');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(
        textFieldForKey(tester, 'onboarding_input_height').controller?.text,
        '100',
      );

      // Continue navigates to final OnboardingFlow page (COSMIC VIBE).
      await tester.tap(find.text('NEXT ADVENTURE →'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('COSMIC VIBE'), findsOneWidget);
      expectTransparentContinueButton(tester, 'LAUNCH GREATNESS!');
    },
  );

  testWidgets(
    'MovementPage steps 1, 2, 8 use editable Plus/Minus controls, preserve increments/bounds/state, and style Continue buttons',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: MovementPage(onboardingData: const {})),
      );
      await tester.pump();

      // Step 1: Daily Movement -> zero Sliders, transparent Continue.
      expect(find.byType(Slider), findsNothing);
      expectTransparentContinueButton(tester, 'Continue →');

      expect(
        textFieldForKey(tester, 'activity_input_Walking').controller?.text,
        '6200',
      );
      expect(
        textFieldForKey(tester, 'activity_input_Jogging').controller?.text,
        '20',
      );
      expect(
        textFieldForKey(tester, 'activity_input_Running').controller?.text,
        '15',
      );

      // Walking steps increment by 500 and clamp at [0, 30000].
      await tester.tap(find.bySemanticsLabel('Increase Walking'));
      await tester.pump();
      expect(
        textFieldForKey(tester, 'activity_input_Walking').controller?.text,
        '6700',
      );

      await tester.tap(find.bySemanticsLabel('Decrease Walking'));
      await tester.pump();
      expect(
        textFieldForKey(tester, 'activity_input_Walking').controller?.text,
        '6200',
      );

      final walkingFinder = find.byKey(
        const ValueKey<String>('activity_input_Walking'),
      );
      await tester.tap(walkingFinder);
      await tester.pump();
      await tester.enterText(walkingFinder, '35000');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(
        textFieldForKey(tester, 'activity_input_Walking').controller?.text,
        '30000',
      );

      // Jogging increments by 5 and clamps at [0, 180].
      await tester.ensureVisible(find.bySemanticsLabel('Increase Jogging'));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Increase Jogging'));
      await tester.pump();
      expect(
        textFieldForKey(tester, 'activity_input_Jogging').controller?.text,
        '25',
      );

      // Step 2: Workouts & Training.
      await tapContinue(tester);
      expect(find.text('Tell us about your workouts'), findsOneWidget);
      expect(find.byType(Slider), findsNothing);
      expectTransparentContinueButton(tester, 'Continue →');

      expect(
        textFieldForKey(tester, 'activity_input_Gym').controller?.text,
        '30',
      );
      expect(
        textFieldForKey(tester, 'activity_input_Yoga').controller?.text,
        '20',
      );

      await tester.tap(find.bySemanticsLabel('Increase Gym'));
      await tester.pump();
      expect(
        textFieldForKey(tester, 'activity_input_Gym').controller?.text,
        '35',
      );

      // Forward to Step 3 and back -> values persist on Step 2 and Step 1.
      await tapContinue(tester);
      expect(find.text('Tell us about your sports activity'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      expect(
        textFieldForKey(tester, 'activity_input_Gym').controller?.text,
        '35',
      );

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      expect(
        textFieldForKey(tester, 'activity_input_Walking').controller?.text,
        '30000',
      );
      expect(
        textFieldForKey(tester, 'activity_input_Jogging').controller?.text,
        '25',
      );

      // Advance to Step 8 (Stress & Sleep): step 1 -> 2 -> 3 -> 4 -> 5 -> 6 -> 7 -> 8.
      for (int i = 1; i < 8; i++) {
        await tapContinue(tester);
      }
      expect(find.byType(Slider), findsNothing);
      final stressFinder = find.byKey(
        const ValueKey<String>('activity_input_Stress Level'),
      );
      final sleepFinder = find.byKey(
        const ValueKey<String>('activity_input_Sleep Quality'),
      );
      await tester.scrollUntilVisible(
        stressFinder,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        textFieldForKey(tester, 'activity_input_Stress Level').controller?.text,
        '30',
      );
      await tester.scrollUntilVisible(
        sleepFinder,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        textFieldForKey(
          tester,
          'activity_input_Sleep Quality',
        ).controller?.text,
        '7',
      );

      // Sleep Quality steps by 1 hr and clamps at [0, 12].
      await tester.tap(find.bySemanticsLabel('Increase Sleep Quality'));
      await tester.pump();
      expect(
        textFieldForKey(
          tester,
          'activity_input_Sleep Quality',
        ).controller?.text,
        '8',
      );

      await tester.tap(sleepFinder);
      await tester.pump();
      await tester.enterText(sleepFinder, '18');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(
        textFieldForKey(
          tester,
          'activity_input_Sleep Quality',
        ).controller?.text,
        '12',
      );

      // Stress Level steps by 5 % and never goes negative.
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey<String>('activity_card_Stress Level')),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(stressFinder);
      await tester.pump();
      await tester.enterText(stressFinder, '0');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Decrease Stress Level'));
      await tester.pump();
      expect(
        textFieldForKey(tester, 'activity_input_Stress Level').controller?.text,
        '0',
      );

      // Step 9: Finish button preserves transparent styling.
      await tapContinue(tester);
      expectTransparentContinueButton(tester, 'Finish →');
    },
  );

  testWidgets(
    'OnboardingValueStepper supports decimal stepping and validation cleanly',
    (tester) async {
      double current = 65.0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            backgroundColor: Colors.black,
            body: StatefulBuilder(
              builder: (context, setState) {
                return Center(
                  child: SizedBox(
                    width: 280,
                    child: OnboardingValueStepper(
                      value: current,
                      min: 30.0,
                      max: 200.0,
                      step: 0.5,
                      unit: 'kg',
                      allowDecimals: true,
                      decimalPlaces: 1,
                      semanticsPrefix: 'Weight',
                      inputKey: const ValueKey<String>('decimal_input'),
                      onChanged: (next) => setState(() => current = next),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.bySemanticsLabel('Increase Weight'));
      await tester.pump();
      expect(current, 65.5);

      final inputFinder = find.byKey(const ValueKey<String>('decimal_input'));
      await tester.tap(inputFinder);
      await tester.pump();
      await tester.enterText(inputFinder, '72.4');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(current, 72.4);

      // Invalid empty text restores 72.4.
      await tester.tap(inputFinder);
      await tester.pump();
      await tester.enterText(inputFinder, '');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(current, 72.4);
    },
  );

  testWidgets(
    'MovementPage steppers render cleanly on compact 320px screen with 1.3x font scale',
    (tester) async {
      const dpr = 2.0;
      tester.view.devicePixelRatio = dpr;
      tester.view.physicalSize = const Size(320 * dpr, 640 * dpr);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!,
            );
          },
          home: MovementPage(onboardingData: const {}),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(
        find.byKey(const ValueKey<String>('activity_card_Walking')),
        findsOneWidget,
      );
    },
  );
}
