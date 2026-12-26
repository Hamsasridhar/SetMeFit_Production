import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:setmefit/login/pillar_questions.dart';
import 'package:setmefit/login/signup_page.dart';

class _RouteCaptureObserver extends NavigatorObserver {
  Route<dynamic>? lastPushedRoute;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    lastPushedRoute = route;
    super.didPush(route, previousRoute);
  }
}

void main() {
  Widget buildHarness({
    required Size size,
    double textScale = 1.0,
  }) {
    return MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(textScale),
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

  Future<void> pumpStep(
    WidgetTester tester, {
    required int step,
    Size size = const Size(390, 844),
    double textScale = 1.0,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      buildHarness(size: size, textScale: textScale),
    );
    await tester.pump(const Duration(milliseconds: 450));

    for (var s = 1; s < step; s++) {
      await tester.tap(find.textContaining('Continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
    }
  }

  void expectFitsWithoutVerticalScroll(WidgetTester tester, String scrollKey) {
    final scrollableFinder = find.descendant(
      of: find.byKey(ValueKey<String>(scrollKey)),
      matching: find.byType(Scrollable),
    );
    expect(scrollableFinder, findsAtLeastNWidgets(1));
    final scrollableState = tester.state<ScrollableState>(scrollableFinder.first);
    expect(
      scrollableState.position.maxScrollExtent,
      0.0,
      reason: '$scrollKey should fit on a single screen without scrolling',
    );
  }

  void expectSingleColumnVerticalOrder(
    WidgetTester tester,
    String scrollKey,
    List<Key> cardKeys, {
    double? minCardHeight,
    bool expectBottomFill = true,
  }) {
    final scrollRect = tester.getRect(find.byKey(ValueKey<String>(scrollKey)));
    final rects = cardKeys.map((k) => tester.getRect(find.byKey(k))).toList();
    for (var i = 0; i < rects.length; i++) {
      expect(
        rects[i].width,
        greaterThan(290.0),
        reason: 'Card ${cardKeys[i]} should be full width, not 2-column',
      );
      if (minCardHeight != null) {
        expect(
          rects[i].height,
          greaterThanOrEqualTo(minCardHeight),
          reason: 'Card ${cardKeys[i]} should expand vertically (was ${rects[i].height})',
        );
      }
      if (i > 0) {
        expect(
          (rects[i].width - rects[0].width).abs(),
          lessThan(1.0),
          reason: 'All single-column cards should share the same full width',
        );
        expect(
          rects[i - 1].bottom,
          lessThanOrEqualTo(rects[i].top),
          reason: 'Card ${cardKeys[i]} should sit vertically below ${cardKeys[i - 1]}',
        );
      }
    }
    if (expectBottomFill) {
      expect(
        (scrollRect.bottom - rects.last.bottom).abs(),
        lessThanOrEqualTo(12.0),
        reason: '$scrollKey should distribute space down to the bottom without large unused gaps',
      );
    }
  }

  group('Single-column vertical compact onboarding pages 5-9', () {
    testWidgets(
        'Step 5 (Vital Readings) uses original typography, natural card height, and consistent 12-16px spacing',
        (tester) async {
      await pumpStep(tester, step: 5, size: const Size(412, 915));
      expect(tester.takeException(), isNull);
      expectFitsWithoutVerticalScroll(tester, 'vitals_compact_scroll');

      expect(find.text('Blood Pressure'), findsOneWidget);
      expect(find.text('Heart Rate'), findsOneWidget);
      expect(find.text('Hemoglobin'), findsOneWidget);
      expect(find.text('mmHg'), findsOneWidget);

      final heading = tester.widget<Text>(
        find.text('Tell us about your vital readings'),
      );
      expect(heading.style?.fontSize, 24);
      final headerSubtitle = tester.widget<Text>(
        find.text('Enter the values if you know them'),
      );
      expect(headerSubtitle.style?.fontSize, 15);
      final supporting = tester.widget<Text>(
        find.text('If you’re unsure, it’s okay to leave any field blank.'),
      );
      expect(supporting.style?.fontSize, 13.5);
      final bpHeading = tester.widget<Text>(find.text('Blood Pressure'));
      expect(bpHeading.style?.fontSize, 18);

      expectSingleColumnVerticalOrder(
        tester,
        'vitals_compact_scroll',
        const [
          ValueKey<String>('vitals_card_Blood Pressure'),
          ValueKey<String>('vitals_card_Heart Rate'),
          ValueKey<String>('vitals_card_Hemoglobin'),
        ],
        expectBottomFill: false,
      );

      final bpRect = tester.getRect(
        find.byKey(const ValueKey<String>('vitals_card_Blood Pressure')),
      );
      final hrRect = tester.getRect(
        find.byKey(const ValueKey<String>('vitals_card_Heart Rate')),
      );
      final hbRect = tester.getRect(
        find.byKey(const ValueKey<String>('vitals_card_Hemoglobin')),
      );

      final gap12 = hrRect.top - bpRect.bottom;
      final gap23 = hbRect.top - hrRect.bottom;
      expect(gap12, inInclusiveRange(12.0, 16.0));
      expect(gap23, inInclusiveRange(12.0, 16.0));
      expect((gap12 - gap23).abs(), lessThan(0.5));
      expect(bpRect.height, lessThan(190.0));
      expect(hrRect.height, lessThan(175.0));
      expect(hbRect.height, lessThan(175.0));

      final fields = find.descendant(
        of: find.byKey(const ValueKey<String>('vitals_compact_scroll')),
        matching: find.byType(TextField),
      );
      expect(fields, findsNWidgets(4));
      expect(
        tester.widget<TextField>(fields.at(2)).decoration?.suffixText,
        ' bpm',
      );
      expect(
        tester.widget<TextField>(fields.at(3)).decoration?.suffixText,
        ' g/dL',
      );

      await tester.enterText(fields.at(0), '118');
      await tester.enterText(fields.at(1), '76');
      await tester.enterText(fields.at(2), '68');
      await tester.enterText(fields.at(3), '14.2');
      await tester.pump();

      await tester.tap(find.textContaining('Continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      expect(find.text('Tell us about your health conditions'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      expect(find.text('118'), findsOneWidget);
      expect(find.text('76'), findsOneWidget);
      expect(find.text('68'), findsOneWidget);
      expect(find.text('14.2'), findsOneWidget);
    });

    testWidgets(
        'Step 6 (Health Conditions) uses original typography, natural card height, and consistent 12-16px spacing',
        (tester) async {
      await pumpStep(tester, step: 6, size: const Size(412, 915));
      expect(tester.takeException(), isNull);

      expect(find.text('Thyroid'), findsOneWidget);
      expect(find.text('Cholesterol'), findsOneWidget);
      expect(find.text('Gastric'), findsOneWidget);
      expect(find.text('PCOD / PCOS'), findsOneWidget);
      expect(find.text('This applies only if relevant to you'), findsOneWidget);

      final heading = tester.widget<Text>(
        find.text('Tell us about your health conditions'),
      );
      expect(heading.style?.fontSize, 24);
      final headerSubtitle = tester.widget<Text>(
        find.text('enter yes or No to know you'),
      );
      expect(headerSubtitle.style?.fontSize, 15);
      final supporting = tester.widget<Text>(
        find.text('You can skip anything you’re unsure about.'),
      );
      expect(supporting.style?.fontSize, 13.5);
      final thyroidTitle = tester.widget<Text>(find.text('Thyroid'));
      expect(thyroidTitle.style?.fontSize, 18);
      final pcodHelper = tester.widget<Text>(
        find.text('This applies only if relevant to you'),
      );
      expect(pcodHelper.style?.fontSize, 12);

      expectSingleColumnVerticalOrder(
        tester,
        'conditions_compact_scroll',
        const [
          ValueKey<String>('choice_card_Thyroid'),
          ValueKey<String>('choice_card_Cholesterol'),
          ValueKey<String>('choice_card_Gastric'),
          ValueKey<String>('choice_card_PCOD / PCOS'),
        ],
        expectBottomFill: false,
      );

      final thyroidRect = tester.getRect(
        find.byKey(const ValueKey<String>('choice_card_Thyroid')),
      );
      final cholRect = tester.getRect(
        find.byKey(const ValueKey<String>('choice_card_Cholesterol')),
      );
      final gastricRect = tester.getRect(
        find.byKey(const ValueKey<String>('choice_card_Gastric')),
      );
      final pcodRect = tester.getRect(
        find.byKey(const ValueKey<String>('choice_card_PCOD / PCOS')),
      );

      final gap12 = cholRect.top - thyroidRect.bottom;
      final gap23 = gastricRect.top - cholRect.bottom;
      final gap34 = pcodRect.top - gastricRect.bottom;
      expect(gap12, inInclusiveRange(12.0, 16.0));
      expect(gap23, inInclusiveRange(12.0, 16.0));
      expect(gap34, inInclusiveRange(12.0, 16.0));
      expect((gap12 - gap23).abs(), lessThan(0.5));
      expect((gap23 - gap34).abs(), lessThan(0.5));
      expect(thyroidRect.height, lessThan(185.0));
      expect(cholRect.height, lessThan(180.0));
      expect(gastricRect.height, lessThan(195.0));
      expect(pcodRect.height, lessThan(205.0));
      expect(
        find.descendant(
          of: find.byKey(const ValueKey<String>('conditions_compact_scroll')),
          matching: find.byType(Expanded),
        ),
        findsNothing,
      );

      await tester.tap(
        find.descendant(
          of: find.byKey(const ValueKey<String>('choice_card_Thyroid')),
          matching: find.text('No'),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      await tester.tap(find.textContaining('Continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      expect(find.text('Tell us about your diet'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      final noChipText = tester.widget<Text>(
        find.descendant(
          of: find.byKey(const ValueKey<String>('choice_card_Thyroid')),
          matching: find.text('No'),
        ),
      );
      expect(noChipText.style?.fontWeight, FontWeight.w600);
    });

    testWidgets(
        'Step 7 (Diet) uses capitalized heading, original typography, natural card height, and consistent 10-14px spacing',
        (tester) async {
      await pumpStep(tester, step: 7, size: const Size(412, 915));
      expect(tester.takeException(), isNull);

      expect(find.text('Tell us about your diet'), findsOneWidget);
      expect(find.text('tell us about your diet'), findsNothing);

      final heading = tester.widget<Text>(find.text('Tell us about your diet'));
      expect(heading.style?.fontSize, 24);
      final headerSubtitle = tester.widget<Text>(
        find.text('enter yes or No to know you'),
      );
      expect(headerSubtitle.style?.fontSize, 15);
      final foodTitle = tester.widget<Text>(find.text('Food Quality'));
      expect(foodTitle.style?.fontSize, 18);

      expectSingleColumnVerticalOrder(
        tester,
        'diet_compact_scroll',
        const [
          ValueKey<String>('choice_card_Food Quality'),
          ValueKey<String>('choice_card_Eating Schedule'),
          ValueKey<String>('choice_card_Fasting Habits'),
          ValueKey<String>('choice_card_Alcohol Consumption'),
          ValueKey<String>('choice_card_Smoking'),
        ],
        expectBottomFill: false,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey<String>('diet_compact_scroll')),
          matching: find.byWidgetPredicate(
            (widget) => widget is Expanded && widget.child is Container,
          ),
        ),
        findsNothing,
      );

      final foodRect = tester.getRect(
        find.byKey(const ValueKey<String>('choice_card_Food Quality')),
      );
      final scheduleRect = tester.getRect(
        find.byKey(const ValueKey<String>('choice_card_Eating Schedule')),
      );
      final fastingRect = tester.getRect(
        find.byKey(const ValueKey<String>('choice_card_Fasting Habits')),
      );
      final alcoholRect = tester.getRect(
        find.byKey(const ValueKey<String>('choice_card_Alcohol Consumption')),
      );
      final smokingRect = tester.getRect(
        find.byKey(const ValueKey<String>('choice_card_Smoking')),
      );

      final gaps = <double>[
        scheduleRect.top - foodRect.bottom,
        fastingRect.top - scheduleRect.bottom,
        alcoholRect.top - fastingRect.bottom,
        smokingRect.top - alcoholRect.bottom,
      ];
      for (final gap in gaps) {
        expect(gap, inInclusiveRange(10.0, 14.0));
        expect((gap - gaps.first).abs(), lessThan(0.5));
      }

      await tester.tap(find.text('Excellent'));
      await tester.pump();
      expect(tester.takeException(), isNull);

      await tester.tap(find.textContaining('Continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      expect(find.text('Tell us about your wellbeing'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      final selectedChipText = tester.widget<Text>(find.text('Excellent'));
      expect(selectedChipText.style?.fontWeight, FontWeight.w600);
    });

    testWidgets(
        'Step 8 (Wellbeing) uses original typography, natural card height, and consistent 10-14px spacing',
        (tester) async {
      await pumpStep(tester, step: 8, size: const Size(412, 915));
      expect(tester.takeException(), isNull);

      final heading = tester.widget<Text>(
        find.text('Tell us about your wellbeing'),
      );
      expect(heading.style?.fontSize, 24);
      final headerSubtitle = tester.widget<Text>(
        find.text('enter yes or No to know you'),
      );
      expect(headerSubtitle.style?.fontSize, 15);
      final energyTitle = tester.widget<Text>(find.text('Energy Levels'));
      expect(energyTitle.style?.fontSize, 18);
      final stressTitle = tester.widget<Text>(find.text('Stress Level'));
      expect(stressTitle.style?.fontSize, 18);

      expectSingleColumnVerticalOrder(
        tester,
        'wellbeing_compact_scroll',
        const [
          ValueKey<String>('choice_card_Energy Levels'),
          ValueKey<String>('activity_card_Stress Level'),
          ValueKey<String>('activity_card_Sleep Quality'),
          ValueKey<String>('choice_card_Overall Mood'),
          ValueKey<String>('choice_card_Hobbies & Skills'),
        ],
        expectBottomFill: false,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey<String>('wellbeing_compact_scroll')),
          matching: find.byWidgetPredicate(
            (widget) => widget is Expanded && widget.child is Container,
          ),
        ),
        findsNothing,
      );

      final energyRect = tester.getRect(
        find.byKey(const ValueKey<String>('choice_card_Energy Levels')),
      );
      final stressRect = tester.getRect(
        find.byKey(const ValueKey<String>('activity_card_Stress Level')),
      );
      final sleepRect = tester.getRect(
        find.byKey(const ValueKey<String>('activity_card_Sleep Quality')),
      );
      final moodRect = tester.getRect(
        find.byKey(const ValueKey<String>('choice_card_Overall Mood')),
      );
      final hobbiesRect = tester.getRect(
        find.byKey(const ValueKey<String>('choice_card_Hobbies & Skills')),
      );

      final gaps = <double>[
        stressRect.top - energyRect.bottom,
        sleepRect.top - stressRect.bottom,
        moodRect.top - sleepRect.bottom,
        hobbiesRect.top - moodRect.bottom,
      ];
      for (final gap in gaps) {
        expect(gap, inInclusiveRange(10.0, 14.0));
        expect((gap - gaps.first).abs(), lessThan(0.5));
      }

      await tester.tap(find.text('Moderate'));
      await tester.tap(find.bySemanticsLabel('Increase Sleep Quality'));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('🙂'), findsOneWidget);

      await tester.tap(find.textContaining('Continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      expect(find.text('Tell us about your Tongue'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      expect(find.text('🙂'), findsOneWidget);
      final selectedChip = tester.widget<Text>(find.text('Moderate'));
      expect(selectedChip.style?.fontWeight, FontWeight.w600);
    });

    testWidgets(
        'Step 9 (Tongue Assessment) uses original typography, natural card height, and consistent 10-14px spacing',
        (tester) async {
      await pumpStep(tester, step: 9, size: const Size(412, 915));
      expect(tester.takeException(), isNull);

      final heading = tester.widget<Text>(
        find.text('Tell us about your Tongue'),
      );
      expect(heading.style?.fontSize, 24);
      final headerSubtitle = tester.widget<Text>(
        find.text('enter yes or No to know you'),
      );
      expect(headerSubtitle.style?.fontSize, 15);
      final supporting = tester.widget<Text>(
        find.text('You can skip this if you’re unsure.'),
      );
      expect(supporting.style?.fontSize, 13.5);
      final colorTitle = tester.widget<Text>(find.text('Tongue Color'));
      expect(colorTitle.style?.fontSize, 18);

      expectSingleColumnVerticalOrder(
        tester,
        'tongue_compact_scroll',
        const [
          ValueKey<String>('choice_card_Tongue Color'),
          ValueKey<String>('choice_card_Tongue Coating'),
          ValueKey<String>('choice_card_Moisture'),
          ValueKey<String>('choice_card_Cracks'),
          ValueKey<String>('choice_card_Tongue Shape'),
        ],
        expectBottomFill: false,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey<String>('tongue_compact_scroll')),
          matching: find.byWidgetPredicate(
            (widget) => widget is Expanded && widget.child is Container,
          ),
        ),
        findsNothing,
      );
      expect(find.textContaining('Finish'), findsOneWidget);

      final colorRect = tester.getRect(
        find.byKey(const ValueKey<String>('choice_card_Tongue Color')),
      );
      final coatingRect = tester.getRect(
        find.byKey(const ValueKey<String>('choice_card_Tongue Coating')),
      );
      final moistureRect = tester.getRect(
        find.byKey(const ValueKey<String>('choice_card_Moisture')),
      );
      final cracksRect = tester.getRect(
        find.byKey(const ValueKey<String>('choice_card_Cracks')),
      );
      final shapeRect = tester.getRect(
        find.byKey(const ValueKey<String>('choice_card_Tongue Shape')),
      );

      final gaps = <double>[
        coatingRect.top - colorRect.bottom,
        moistureRect.top - coatingRect.bottom,
        cracksRect.top - moistureRect.bottom,
        shapeRect.top - cracksRect.bottom,
      ];
      for (final gap in gaps) {
        expect(gap, inInclusiveRange(10.0, 14.0));
        expect((gap - gaps.first).abs(), lessThan(0.5));
      }

      await tester.tap(find.text('Pink'));
      await tester.pump();
      expect(tester.takeException(), isNull);
      final selectedChip = tester.widget<Text>(find.text('Pink'));
      expect(selectedChip.style?.fontWeight, FontWeight.w600);
    });

    testWidgets(
        'Step 4 (Sugar Levels) shows updated heading, external units above inputs, HbA1c field, and fits without scrolling',
        (tester) async {
      await pumpStep(tester, step: 4, size: const Size(390, 844));
      expect(tester.takeException(), isNull);

      expect(find.text('Tell us about your sugar levels'), findsOneWidget);
      final cardTitle = tester.widget<Text>(find.text('Blood Sugar Levels'));
      expect(cardTitle.style?.fontSize, 18);
      expect(cardTitle.style?.fontWeight, FontWeight.w600);
      expect(find.textContaining('Blood Sugar Levels (mg/dL)'), findsNothing);

      expect(find.text('Fasting (12 hour)'), findsOneWidget);
      expect(find.text('After breakfast (2 hour)'), findsOneWidget);
      expect(find.text('After lunch (2 hours)'), findsOneWidget);
      expect(find.text('After dinner (1 hours)'), findsOneWidget);
      expect(find.text('HbA1c'), findsOneWidget);
      expect(
        find.text('Long-term average blood sugar level.'),
        findsOneWidget,
      );

      final inputKeys = const [
        ValueKey<String>('sugar_input_fasting'),
        ValueKey<String>('sugar_input_pp1'),
        ValueKey<String>('sugar_input_pp2'),
        ValueKey<String>('sugar_input_pp3'),
        ValueKey<String>('sugar_input_hba1c'),
      ];

      final inputRects = inputKeys.map((k) => tester.getRect(find.byKey(k))).toList();
      for (var i = 1; i < inputRects.length; i++) {
        expect(
          inputRects[i - 1].bottom,
          lessThan(inputRects[i].top),
          reason: '${inputKeys[i]} should sit vertically below ${inputKeys[i - 1]}',
        );
      }

      final mgDlLabels = find.text('mg/dL');
      expect(mgDlLabels, findsNWidgets(4));
      for (var i = 0; i < 4; i++) {
        final unitRect = tester.getRect(mgDlLabels.at(i));
        expect(
          unitRect.bottom,
          lessThanOrEqualTo(inputRects[i].top + 0.5),
          reason: 'mg/dL label $i should sit above input box $i',
        );
      }

      final percentLabel = find.text('%');
      expect(percentLabel, findsOneWidget);
      final percentRect = tester.getRect(percentLabel);
      expect(
        percentRect.bottom,
        lessThanOrEqualTo(inputRects[4].top + 0.5),
        reason: '% label should sit above HbA1c input box',
      );

      for (final key in inputKeys) {
        final field = tester.widget<TextField>(find.byKey(key));
        expect(field.decoration?.suffixText, isNull);
        expect(field.decoration?.suffix, isNull);
        expect(field.decoration?.prefixText, isNull);
      }

      expectFitsWithoutVerticalScroll(tester, 'sugar_compact_scroll');

      await tester.enterText(find.byKey(inputKeys[0]), '95');
      await tester.enterText(find.byKey(inputKeys[1]), '125');
      await tester.enterText(find.byKey(inputKeys[2]), '130');
      await tester.enterText(find.byKey(inputKeys[3]), '118');
      await tester.enterText(find.byKey(inputKeys[4]), '6.4');
      await tester.pump();
      expect(tester.takeException(), isNull);

      expect(find.text('mg/dL'), findsNWidgets(4));
      expect(find.text('%'), findsOneWidget);
      expect(find.text('6.4'), findsOneWidget);

      await tester.tap(find.textContaining('Continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      expect(find.text('Tell us about your vital readings'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      expect(find.text('Blood Sugar Levels'), findsOneWidget);
      expect(find.text('95'), findsOneWidget);
      expect(find.text('6.4'), findsOneWidget);
    });

    testWidgets(
        'Step 4 passes separate HbA1c measurement alongside blood sugar readings to SignUpPage',
        (tester) async {
      final observer = _RouteCaptureObserver();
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
            navigatorObservers: [observer],
            home: MovementPage(
              key: UniqueKey(),
              onboardingData: <String, dynamic>{},
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 450));

      for (var s = 1; s < 4; s++) {
        await tester.tap(find.textContaining('Continue'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));
      }

      await tester.enterText(
        find.byKey(const ValueKey<String>('sugar_input_fasting')),
        '95',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('sugar_input_pp1')),
        '125',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('sugar_input_pp2')),
        '130',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('sugar_input_pp3')),
        '118',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('sugar_input_hba1c')),
        '5.8',
      );
      await tester.pump();

      for (var s = 4; s <= 8; s++) {
        await tester.tap(find.textContaining('Continue'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));
      }

      await tester.tap(find.textContaining('Finish'));
      expect(observer.lastPushedRoute, isA<MaterialPageRoute<dynamic>>());
      final route = observer.lastPushedRoute! as MaterialPageRoute<dynamic>;
      final pushedWidget =
          route.builder(tester.element(find.byType(MovementPage)));
      expect(pushedWidget, isA<SignUpPage>());
      final signUp = pushedWidget as SignUpPage;
      final health = signUp.preLoginData['health'] as Map<String, dynamic>;
      expect(health['sugar_fasting'], 95);
      expect(health['sugar_pp1'], 125);
      expect(health['sugar_pp2'], 130);
      expect(health['sugar_pp3'], 118);
      expect(health['hba1c'], 5.8);

      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('All 5 vertical pages fit cleanly without overflow on 360x780 and 412x915 phones',
        (tester) async {
      await pumpStep(tester, step: 4, size: const Size(412, 915));
      expect(tester.takeException(), isNull);
      expectFitsWithoutVerticalScroll(tester, 'sugar_compact_scroll');

      await pumpStep(tester, step: 5, size: const Size(412, 915));
      expect(tester.takeException(), isNull);
      expectFitsWithoutVerticalScroll(tester, 'vitals_compact_scroll');

      for (final size in const [Size(360, 780), Size(412, 915)]) {
        for (var step = 4; step <= 9; step++) {
          await pumpStep(tester, step: step, size: size);
          expect(tester.takeException(), isNull);
        }
      }
    });

    testWidgets('Compact 320x568 with 1.3x font scale falls back safely without overflow',
        (tester) async {
      for (var step = 4; step <= 9; step++) {
        await pumpStep(
          tester,
          step: step,
          size: const Size(320, 568),
          textScale: 1.3,
        );
        expect(
          tester.takeException(),
          isNull,
          reason: 'Step $step should not throw RenderFlex overflow on 320x568 @1.3x',
        );
      }
    });
  });
}
