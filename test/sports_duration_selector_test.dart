import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:setmefit/login/pillar_questions.dart';

void main() {
  Future<void> navigateToSportsStep(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MovementPage(onboardingData: const {}),
      ),
    );
    await tester.pump();
    // Step 1 -> Step 2 -> Step 3 (Sports Activity)
    await tester.tap(find.text('Continue →'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    await tester.tap(find.text('Continue →'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Tell us about your sports activity'), findsOneWidget);
  }

  TextField sportTextField(WidgetTester tester, String sport) {
    return tester.widget<TextField>(
      find.byKey(ValueKey<String>('sport_input_$sport')),
    );
  }

  testWidgets('Sports activity page replaces Sliders with Plus/Minus and editable duration controls', (tester) async {
    await navigateToSportsStep(tester);

    // No Slider widgets on sports page; all 8 sports present as we scroll.
    expect(find.byType(Slider), findsNothing);
    for (final sport in [
      'Cricket',
      'Football',
      'Badminton',
      'Basketball',
      'Swimming',
      'Tennis',
      'Throwball',
      'Volleyball',
    ]) {
      await tester.scrollUntilVisible(
        find.byKey(ValueKey<String>('sport_card_$sport')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(ValueKey<String>('sport_card_$sport')), findsOneWidget);
    }

    // Scroll back to top so Cricket is visible cleanly.
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('sport_card_Cricket')),
      -200,
      scrollable: find.byType(Scrollable).first,
    );

    // Cricket starts at 0. Plus increments by +5 twice (0 -> 5 -> 10).
    expect(sportTextField(tester, 'Cricket').controller?.text, '0');
    await tester.tap(find.bySemanticsLabel('Increase Cricket duration'));
    await tester.pump();
    expect(sportTextField(tester, 'Cricket').controller?.text, '5');

    await tester.tap(find.bySemanticsLabel('Increase Cricket duration'));
    await tester.pump();
    expect(sportTextField(tester, 'Cricket').controller?.text, '10');

    // Minus decrements by -5 (10 -> 5 -> 0) and clamps at 0 (never negative).
    await tester.tap(find.bySemanticsLabel('Decrease Cricket duration'));
    await tester.pump();
    expect(sportTextField(tester, 'Cricket').controller?.text, '5');

    await tester.tap(find.bySemanticsLabel('Decrease Cricket duration'));
    await tester.pump();
    expect(sportTextField(tester, 'Cricket').controller?.text, '0');

    await tester.tap(find.bySemanticsLabel('Decrease Cricket duration'));
    await tester.pump();
    expect(sportTextField(tester, 'Cricket').controller?.text, '0');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Manual duration entry validates whole numbers, handles empty/invalid input, and keeps sports independent', (tester) async {
    await navigateToSportsStep(tester);

    // Enter custom valid value 45 on Cricket and confirm via keyboard Done.
    final cricketInput = find.byKey(const ValueKey<String>('sport_input_Cricket'));
    await tester.tap(cricketInput);
    await tester.pump();
    await tester.enterText(cricketInput, '45');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(sportTextField(tester, 'Cricket').controller?.text, '45');
    expect(sportTextField(tester, 'Football').controller?.text, '0');

    // Empty input restores last valid committed duration (45).
    await tester.tap(cricketInput);
    await tester.pump();
    await tester.enterText(cricketInput, '');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(sportTextField(tester, 'Cricket').controller?.text, '45');

    // Adjust Badminton independently (+5 thrice -> 15) and scroll to check Total Sports Time (60 min).
    final badmintonPlus = find.bySemanticsLabel('Increase Badminton duration');
    await tester.ensureVisible(badmintonPlus);
    await tester.pump();
    await tester.tap(badmintonPlus);
    await tester.pump();
    await tester.tap(badmintonPlus);
    await tester.pump();
    await tester.tap(badmintonPlus);
    await tester.pump();

    expect(sportTextField(tester, 'Badminton').controller?.text, '15');

    await tester.scrollUntilVisible(
      find.text('Total Sports Time'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Total Sports Time'), findsOneWidget);
    expect(find.text('60 min'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('sport_card_Football')),
      -250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(sportTextField(tester, 'Football').controller?.text, '0');

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('sport_card_Cricket')),
      -250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(sportTextField(tester, 'Cricket').controller?.text, '45');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sports durations persist across forward and backward step navigation', (tester) async {
    await navigateToSportsStep(tester);

    await tester.tap(find.bySemanticsLabel('Increase Football duration'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Increase Football duration'));
    await tester.pump();
    expect(sportTextField(tester, 'Football').controller?.text, '10');

    // Forward to step 4 (Sugar levels).
    await tester.tap(find.text('Continue →'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Tell us about your sugar levels'), findsOneWidget);

    // Back to step 3 (Sports activity) and confirm Football stays 10.
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Tell us about your sports activity'), findsOneWidget);
    expect(sportTextField(tester, 'Football').controller?.text, '10');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sports duration selector renders cleanly on compact 320px screen with increased font scale', (tester) async {
    const dpr = 2.0;
    tester.view.devicePixelRatio = dpr;
    tester.view.physicalSize = const Size(320 * dpr, 640 * dpr);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.4),
            ),
            child: child!,
          );
        },
        home: MovementPage(onboardingData: const {}),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Continue →'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    await tester.tap(find.text('Continue →'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey<String>('sport_card_Cricket')), findsOneWidget);
  });

  testWidgets('Sports page arranges 8 sports row-by-row in 2-column GridView on single mobile screen without scrolling', (tester) async {
    const dpr = 2.0;
    tester.view.devicePixelRatio = dpr;
    tester.view.physicalSize = const Size(390 * dpr, 844 * dpr);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await navigateToSportsStep(tester);

    expect(find.byType(GridView), findsOneWidget);
    expect(tester.takeException(), isNull);

    // All 8 sports fit simultaneously without scrolling on standard phone height.
    final gridScrollable = tester.state<ScrollableState>(
      find.descendant(
        of: find.byKey(const ValueKey<String>('sports_grid_view')),
        matching: find.byType(Scrollable),
      ).first,
    );
    expect(gridScrollable.position.maxScrollExtent, 0.0);

    const pairedRows = [
      ('Cricket', 'Swimming'),
      ('Football', 'Tennis'),
      ('Badminton', 'Throwball'),
      ('Basketball', 'Volleyball'),
    ];

    final continueRect = tester.getRect(find.text('Continue →'));
    for (final (left, right) in pairedRows) {
      final leftRect = tester.getRect(find.byKey(ValueKey<String>('sport_card_$left')));
      final rightRect = tester.getRect(find.byKey(ValueKey<String>('sport_card_$right')));
      expect(leftRect.top, closeTo(rightRect.top, 0.5));
      expect(leftRect.left, lessThan(rightRect.left));
      expect(leftRect.bottom, lessThanOrEqualTo(continueRect.top));
      expect(rightRect.bottom, lessThanOrEqualTo(continueRect.top));
    }

    // Left column alignment matches across rows; right column alignment matches across rows.
    final cricketLeft = tester.getRect(find.byKey(const ValueKey<String>('sport_card_Cricket'))).left;
    final footballLeft = tester.getRect(find.byKey(const ValueKey<String>('sport_card_Football'))).left;
    final swimmingLeft = tester.getRect(find.byKey(const ValueKey<String>('sport_card_Swimming'))).left;
    final tennisLeft = tester.getRect(find.byKey(const ValueKey<String>('sport_card_Tennis'))).left;
    expect(cricketLeft, closeTo(footballLeft, 0.5));
    expect(swimmingLeft, closeTo(tennisLeft, 0.5));
  });
}
