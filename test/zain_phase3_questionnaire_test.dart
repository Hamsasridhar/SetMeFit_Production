import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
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

  Widget wrapCompact(Widget child, WidgetTester tester, {double scale = 1.3}) {
    const dpr = 2.0;
    tester.view.devicePixelRatio = dpr;
    tester.view.physicalSize = const Size(320 * dpr, 568 * dpr);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    return MaterialApp(
      builder: (context, inner) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
        ),
        child: inner!,
      ),
      home: child,
    );
  }

  TextField textFieldForKey(WidgetTester tester, String key) {
    return tester.widget<TextField>(find.byKey(ValueKey<String>(key)));
  }

  testWidgets('1. FitnessGoalScreen displays dark cards with descriptions, equal sizes, and navigates cleanly', (tester) async {
    await tester.pumpWidget(
      wrapCompact(
        const FitnessGoalScreen(
          gender: 'Male',
          weight: 74,
          height: 176,
          age: 26,
        ),
        tester,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    expect(find.text('Weight Loss'), findsOneWidget);
    expect(find.text('Muscle Build'), findsOneWidget);
    expect(find.text('Keep Fit'), findsOneWidget);
    expect(find.text('Burn fat & lean down'), findsOneWidget);
    expect(find.text('Strength & lean mass'), findsOneWidget);
    expect(find.text('Stamina & daily energy'), findsOneWidget);

    final cards = find.byType(GoalCard);
    expect(cards, findsNWidgets(3));
    expect(tester.getSize(cards.at(0)), equals(tester.getSize(cards.at(1))));
    expect(tester.getSize(cards.at(0)), equals(tester.getSize(cards.at(2))));

    // Tapping Weight Loss opens TargetWeightScreen; Back returns cleanly.
    await tester.tap(find.text('Weight Loss'));
    await tester.pumpAndSettle();
    expect(find.byType(TargetWeightScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(FitnessGoalScreen), findsOneWidget);

    // Scroll to Keep Fit and verify direct FocusAreaScreen branch.
    await tester.scrollUntilVisible(
      find.text('Keep Fit'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Keep Fit'));
    await tester.pumpAndSettle();
    expect(find.byType(FocusAreaScreen), findsOneWidget);
  });

  testWidgets('2 & 3. TargetWeightScreen & WeightPredictionScreen support +/- controls, manual input, bounds validation, and scrollable chart', (tester) async {
    final userData = UserFitnessData(
      gender: 'Male',
      weight: 75,
      height: 175,
      age: 27,
    )..fitnessGoal = 'Weight Loss';

    await tester.pumpWidget(
      wrapCompact(TargetWeightScreen(userData: userData), tester),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    expect(textFieldForKey(tester, 'target_current_weight_input').controller?.text, '75');
    expect(textFieldForKey(tester, 'target_goal_weight_input').controller?.text, '75');

    // Scroll cleanly before tapping each weight stepper on 320x568 with 1.3x scale.
    await tester.scrollUntilVisible(
      find.bySemanticsLabel('Decrease Target Weight'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.bySemanticsLabel('Decrease Target Weight'));
    await tester.pump();
    expect(textFieldForKey(tester, 'target_goal_weight_input').controller?.text, '74');

    final targetFinder = find.byKey(const ValueKey<String>('target_goal_weight_input'));
    await tester.ensureVisible(targetFinder);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -120));
    await tester.pump();
    await tester.tap(targetFinder);
    await tester.pump();
    await tester.enterText(targetFinder, '95'); // > current 75 -> clamped to 75
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(textFieldForKey(tester, 'target_goal_weight_input').controller?.text, '75');

    await tester.tap(targetFinder);
    await tester.pump();
    await tester.enterText(targetFinder, '68');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(textFieldForKey(tester, 'target_goal_weight_input').controller?.text, '68');
    await tester.ensureVisible(find.textContaining('lose 7 kg safely'));
    expect(find.textContaining('lose 7 kg safely'), findsOneWidget);

    // Bounds check on Current Weight (max 120, min 20).
    final currentFinder = find.byKey(const ValueKey<String>('target_current_weight_input'));
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 220));
    await tester.pump();
    await tester.tap(currentFinder);
    await tester.pump();
    await tester.enterText(currentFinder, '250');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(textFieldForKey(tester, 'target_current_weight_input').controller?.text, '120');

    // Reset current weight to 75 for WeightPredictionScreen check.
    await tester.tap(currentFinder);
    await tester.pump();
    await tester.enterText(currentFinder, '75');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    await tester.ensureVisible(find.text('CONTINUE'));
    await tester.tap(find.text('CONTINUE'));
    await tester.pumpAndSettle();
    expect(find.byType(WeightPredictionScreen), findsOneWidget);
    expect(find.text('Weight Trajectory'), findsOneWidget);
    await tester.ensureVisible(find.text('Weekly Pace'));
    expect(find.text('Weekly Pace'), findsOneWidget);
    expect(find.text('Target Date'), findsOneWidget);
    await tester.ensureVisible(find.text('Excellent!'));
    expect(find.text('Excellent!'), findsOneWidget);

    await tester.ensureVisible(find.text('CONTINUE'));
    await tester.tap(find.text('CONTINUE'));
    await tester.pumpAndSettle();
    expect(find.byType(FocusAreaScreen), findsOneWidget);
  });

  testWidgets('4. FocusAreaScreen fixes male/female image overlays, selection states, and navigates to TargetBodyTypeWidget', (tester) async {
    final maleData = UserFitnessData(
      gender: 'Male',
      weight: 74,
      height: 176,
      age: 26,
    );

    await tester.pumpWidget(
      wrapCompact(FocusAreaScreen(userData: maleData), tester),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Verify male base model is loaded and female assets are not used.
    bool hasAssetPath(String path) {
      return find.byWidgetPredicate(
        (w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == path,
      ).evaluate().isNotEmpty;
    }

    expect(hasAssetPath('assets/model1boys.png'), isTrue);
    expect(hasAssetPath('assets/model1girls.png'), isFalse);

    // Tapping Arms & Abs displays male overlay images (fixes case-sensitivity bug).
    await tester.ensureVisible(find.text('Arms'));
    await tester.tap(find.text('Arms'));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Abs'),
      80,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Abs'));
    await tester.pump();
    expect(hasAssetPath('assets/armsboys.png'), isTrue);
    expect(hasAssetPath('assets/bellyboys.png'), isTrue);
    expect(hasAssetPath('assets/armsgirls.png'), isFalse);

    await tester.tap(find.text('CONTINUE'));
    await tester.pumpAndSettle();
    expect(find.byType(TargetBodyTypeWidget), findsOneWidget);
  });

  testWidgets('5. TargetBodyTypeWidget replaces Slider with editable stepper, fixes Back button, and validates [10, 35]', (tester) async {
    final data = UserFitnessData(
      gender: 'Female',
      weight: 60,
      height: 165,
      age: 25,
    )..focusAreas = {0, 1};

    await tester.pumpWidget(
      wrapCompact(
        Navigator(
          onGenerateRoute: (_) => MaterialPageRoute(
            builder: (_) => FocusAreaScreen(userData: data),
          ),
        ),
        tester,
      ),
    );
    await tester.pumpAndSettle();

    // Navigate from FocusAreaScreen -> TargetBodyTypeWidget.
    await tester.scrollUntilVisible(
      find.text('Full Body'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Full Body'));
    await tester.pump();
    await tester.tap(find.text('CONTINUE'));
    await tester.pumpAndSettle();
    expect(find.byType(TargetBodyTypeWidget), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Slider is gone; editable stepper + Plus/Minus + ChoiceChips present.
    expect(find.byType(Slider), findsNothing);
    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('target_body_fat_input')),
    );
    expect(textFieldForKey(tester, 'target_body_fat_input').controller?.text, '20');
    await tester.ensureVisible(find.text('Balanced Body'));
    expect(find.text('Balanced Body'), findsOneWidget);

    await tester.ensureVisible(find.bySemanticsLabel('Decrease target body fat'));
    await tester.tap(find.bySemanticsLabel('Decrease target body fat'));
    await tester.pump();
    expect(textFieldForKey(tester, 'target_body_fat_input').controller?.text, '19');

    // Manual numeric entry clamps to [10, 35] and updates body type insight.
    final fatInput = find.byKey(const ValueKey<String>('target_body_fat_input'));
    await tester.ensureVisible(fatInput);
    await tester.tap(fatInput);
    await tester.pump();
    await tester.enterText(fatInput, '5');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(textFieldForKey(tester, 'target_body_fat_input').controller?.text, '10');
    await tester.ensureVisible(find.text('Athletic & Lean'));
    expect(find.text('Athletic & Lean'), findsOneWidget);

    await tester.ensureVisible(fatInput);
    await tester.tap(fatInput);
    await tester.pump();
    await tester.enterText(fatInput, '50');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(textFieldForKey(tester, 'target_body_fat_input').controller?.text, '35');
    await tester.ensureVisible(find.text('Long-Term Wellness'));
    expect(find.text('Long-Term Wellness'), findsOneWidget);

    // Tap preset chip 14–17%.
    await tester.scrollUntilVisible(
      find.text('14–17%'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('14–17%'));
    await tester.pump();
    expect(textFieldForKey(tester, 'target_body_fat_input').controller?.text, '16');
    expect(find.text('Fit & Toned'), findsOneWidget);

    // Verify Back button on TargetBodyTypeWidget pops cleanly back to FocusAreaScreen.
    await tester.scrollUntilVisible(
      find.byTooltip('Back'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(FocusAreaScreen), findsOneWidget);
    expect(data.bodyFat, isNull);
  });

  testWidgets('5b. TargetBodyTypeWidget saves bodyFat and navigates to PlanSetupScreen', (tester) async {
    final data = UserFitnessData(
      gender: 'Female',
      weight: 60,
      height: 165,
      age: 25,
    )..focusAreas = {0, 1};

    await tester.pumpWidget(
      wrapCompact(
        TargetBodyTypeWidget(userData: data),
        tester,
        scale: 1.0,
      ),
    );
    const dpr = 2.0;
    tester.view.physicalSize = const Size(390 * dpr, 844 * dpr);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('14–17%'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('14–17%'));
    await tester.pump();
    await tester.tap(find.text('CONTINUE'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2500));

    expect(find.byType(PlanSetupScreen), findsOneWidget);
    expect(data.bodyFat, '16%');
  });
}
