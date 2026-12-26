import 'dart:ui';

import 'package:flutter/material.dart';
import '../widgets/micro_celebration_card.dart';
import '../widgets/onboarding_ken_burns_background.dart';
import '../widgets/onboarding_value_stepper.dart';
import 'onboarding_ques.dart';
import 'signup_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: OnboardingFlow(),
    );
  }
}

class MovementPage extends StatefulWidget {
  final Map<String, dynamic> onboardingData; // Add this
  MovementPage({super.key, required this.onboardingData});
  @override
  State<MovementPage> createState() => _MovementPageState();
}

class _MovementPageState extends State<MovementPage>
    with SingleTickerProviderStateMixin {
  // -------- CONDITIONS ANSWERS --------
  String? thyroidAnswer;
  String? cholesterolAnswer;
  String? gastricAnswer;
  String? pcodAnswer;
  String? foodQuality;
  String? eatingSchedule;
  String? fastingHabit;
  String? alcoholHabit;
  String? smokingHabit;
  String? energyLevel;
  String? stressLevel;
  String? sleepQuality;
  String? moodLevel;
  String? hobbyLevel;
  String? tongueColor;
  String? tongueCoating;
  String? tongueMoisture;
  String? tongueCracks;
  String? tongueShape;

  // ---------------- STEP ----------------
  int step = 1;

  // ---------------- MOVEMENT ----------------
  double steps = 6200;
  double jogging = 20;
  double running = 15;

  // ---------------- WORKOUT ----------------
  double gym = 30;
  double yoga = 20;

  double stressSlider = 30; // minutes / level
  double sleepSlider = 7; // hours

  late TextEditingController stressController;
  late TextEditingController sleepController;

  // ---------------- SPORTS ----------------
  double sports = 30;
  bool sportsTouched = false;
  final Map<String, double> sportsMinutes = {
    'Cricket': 0,
    'Football': 0,
    'Badminton': 0,
    'Basketball': 0,
    'Swimming': 0,
    'Tennis': 0,
    'Throwball': 0,
    'Volleyball': 0,
  };

  double get totalSportsTime {
    return sportsMinutes.values.fold(0, (sum, v) => sum + v);
  }

  final Set<String> selectedSports = {};

  static const List<String> _sportsGridOrder = [
    'Cricket',
    'Swimming',
    'Football',
    'Tennis',
    'Badminton',
    'Throwball',
    'Basketball',
    'Volleyball',
  ];

  final Map<String, IconData> sportsIcons = {
    'Cricket': Icons.sports_cricket,
    'Football': Icons.sports_soccer,
    'Badminton': Icons.sports_tennis,
    'Basketball': Icons.sports_basketball,
    'Swimming': Icons.pool,
    'Tennis': Icons.sports_tennis,
    'Throwball': Icons.sports_volleyball,
    'Volleyball': Icons.sports_volleyball,
  };

  // ---------------- SUGAR ----------------
  late TextEditingController fastingController;
  late TextEditingController pp1Controller;
  late TextEditingController pp2Controller;
  late TextEditingController pp3Controller;
  late TextEditingController hba1cController;

  // ---------------- CELEBRATION & COMMIT STATE ----------------
  final Map<String, int> _sportCelebrationCounts = <String, int>{};
  int? _committedSugarFasting;
  int? _committedSugarPp1;
  int? _committedSugarPp2;
  int? _committedSugarPp3;
  double? _committedHba1c;
  String? _committedBp;
  int? _committedHeartRate;
  double? _committedHemoglobin;
  int? _stressCelebrationVersion;
  int? _sleepCelebrationVersion;

  void _commitSugarInt(String raw, int? current, ValueChanged<int?> assign) {
    final trimmed = raw.trim();
    final int? parsed = int.tryParse(trimmed);
    final int? next =
        (trimmed.isNotEmpty && parsed != null && parsed > 0 && parsed <= 1500)
        ? parsed
        : null;
    if (next != current) {
      setState(() => assign(next));
    }
  }

  void _commitHba1c(String raw) {
    final trimmed = raw.trim();
    final double? parsed = double.tryParse(trimmed);
    final double? next =
        (trimmed.isNotEmpty && parsed != null && parsed > 0 && parsed <= 30)
        ? parsed
        : null;
    if (next != _committedHba1c) {
      setState(() => _committedHba1c = next);
    }
  }

  void _commitBloodPressure(String _) {
    final sys = int.tryParse(systolicController.text.trim());
    final dia = int.tryParse(diastolicController.text.trim());
    final String? next =
        (sys != null &&
            sys >= 40 &&
            sys <= 300 &&
            dia != null &&
            dia >= 20 &&
            dia <= 200)
        ? '$sys/$dia'
        : null;
    if (next != _committedBp) {
      setState(() => _committedBp = next);
    }
  }

  void _commitHeartRate(String raw) {
    final trimmed = raw.trim();
    final int? parsed = int.tryParse(trimmed);
    final int? next =
        (trimmed.isNotEmpty && parsed != null && parsed >= 20 && parsed <= 300)
        ? parsed
        : null;
    if (next != _committedHeartRate) {
      setState(() => _committedHeartRate = next);
    }
  }

  void _commitHemoglobin(String raw) {
    final trimmed = raw.trim();
    final double? parsed = double.tryParse(trimmed);
    final double? next =
        (trimmed.isNotEmpty && parsed != null && parsed > 0 && parsed <= 30)
        ? parsed
        : null;
    if (next != _committedHemoglobin) {
      setState(() => _committedHemoglobin = next);
    }
  }

  // ---------------- CONTROLLERS ----------------
  late TextEditingController stepsController;
  late TextEditingController joggingController;
  late TextEditingController runningController;
  late TextEditingController gymController;
  late TextEditingController yogaController;
  late TextEditingController sportsController;
  late AnimationController _fadeController;
  late TextEditingController systolicController;
  late TextEditingController diastolicController;
  late TextEditingController heartRateController;
  late TextEditingController hemoglobinController;

  @override
  void initState() {
    super.initState();

    stepsController = TextEditingController(text: steps.round().toString());
    joggingController = TextEditingController(text: jogging.round().toString());
    runningController = TextEditingController(text: running.round().toString());
    gymController = TextEditingController(text: gym.round().toString());
    yogaController = TextEditingController(text: yoga.round().toString());
    sportsController = TextEditingController(text: sports.round().toString());
    stressController = TextEditingController(
      text: stressSlider.round().toString(),
    );
    sleepController = TextEditingController(
      text: sleepSlider.round().toString(),
    );

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    fastingController = TextEditingController();
    pp1Controller = TextEditingController();
    pp2Controller = TextEditingController();
    pp3Controller = TextEditingController();
    hba1cController = TextEditingController();
    systolicController = TextEditingController();
    diastolicController = TextEditingController();
    heartRateController = TextEditingController();
    hemoglobinController = TextEditingController();
  }

  @override
  void dispose() {
    stepsController.dispose();
    joggingController.dispose();
    runningController.dispose();
    gymController.dispose();
    yogaController.dispose();
    sportsController.dispose();
    fastingController.dispose();
    pp1Controller.dispose();
    pp2Controller.dispose();
    pp3Controller.dispose();
    hba1cController.dispose();
    systolicController.dispose();
    diastolicController.dispose();
    heartRateController.dispose();
    hemoglobinController.dispose();
    stressController.dispose();
    sleepController.dispose();

    _fadeController.dispose();

    super.dispose();
  }

  Color valueColor(double value, double max) {
    if (value < max * 0.33) return Colors.lightBlueAccent;
    if (value < max * 0.66) return Colors.orangeAccent;
    return Colors.greenAccent;
  }

  Map<String, dynamic> _collectResponses() {
    final Map<String, dynamic> r = {
      'walking_steps': steps.round(),
      'jogging_mins': jogging.round(),
      'running_mins': running.round(),
      'gym_mins': gym.round(),
      'yoga_mins': yoga.round(),
      // Sports
      'cricket_mins': sportsMinutes['Cricket']?.round(),
      'football_mins': sportsMinutes['Football']?.round(),
      'badminton_mins': sportsMinutes['Badminton']?.round(),
      'basketball_mins': sportsMinutes['Basketball']?.round(),
      'swimming_mins': sportsMinutes['Swimming']?.round(),
      'tennis_mins': sportsMinutes['Tennis']?.round(),
      'throwball_mins': sportsMinutes['Throwball']?.round(),
      'volleyball_mins': sportsMinutes['Volleyball']?.round(),
      'total_sports_mins': totalSportsTime.round(),
      // Sugar
      'sugar_fasting': int.tryParse(fastingController.text.trim()),
      'sugar_pp1': int.tryParse(pp1Controller.text.trim()),
      'sugar_pp2': int.tryParse(pp2Controller.text.trim()),
      'sugar_pp3': int.tryParse(pp3Controller.text.trim()),
      'hba1c': double.tryParse(hba1cController.text.trim()),
      // Vitals
      'systolic': int.tryParse(systolicController.text),
      'diastolic': int.tryParse(diastolicController.text),
      'heart_rate': int.tryParse(heartRateController.text),
      'hemoglobin': double.tryParse(hemoglobinController.text),
      // Conditions
      'thyroid_status': thyroidAnswer,
      'cholesterol_status': cholesterolAnswer,
      'gastric_status': gastricAnswer,
      'pcod_status': pcodAnswer,
      // Diet
      'food_quality': foodQuality,
      'eating_schedule': eatingSchedule,
      'fasting_habit': fastingHabit,
      'alcohol_habit': alcoholHabit,
      'smoking_habit': smokingHabit,
      // Wellbeing
      'energy_level': energyLevel,
      'stress_level_percent': stressSlider.round(),
      'sleep_hours': sleepSlider.round(),
      'mood_level': moodLevel,
      'hobby_frequency': hobbyLevel,
      // Tongue
      'tongue_color': tongueColor,
      'tongue_coating': tongueCoating,
      'tongue_moisture': tongueMoisture,
      'tongue_cracks': tongueCracks,
      'tongue_shape': tongueShape,
    };
    // --- 2. Health Score Engine  ---
    // --- 2. Health Score Engine (Positive Skewing) ---
    // Start with Baseline Score: 250 (Total will sum to 1000)
    double score = 250;

    // PILLAR 1: ACTIVITY (Max: 225)
    // Cases: 225, 150, 75, 25
    if (r['walking_steps'] >= 10000 ||
        r['jogging_mins'] >= 60 ||
        r['running_mins'] >= 30 ||
        r['gym_mins'] >= 120 ||
        r['yoga_mins'] >= 90 ||
        r['total_sports_mins'] >= 120)
      score += 225;
    else if (r['walking_steps'] >= 7000 ||
        r['jogging_mins'] >= 30 ||
        r['running_mins'] >= 15 ||
        r['gym_mins'] >= 60 ||
        r['yoga_mins'] >= 45 ||
        r['total_sports_mins'] >= 60)
      score += 150;
    else if (r['walking_steps'] >= 4000 ||
        r['jogging_mins'] >= 15 ||
        r['running_mins'] >= 10 ||
        r['gym_mins'] >= 30 ||
        r['yoga_mins'] >= 20 ||
        r['total_sports_mins'] >= 30)
      score += 75;
    else
      score += 25;

    // PILLAR 2: VITALS (Max: 150)
    // Cases: 150, 100, 50, 20
    if ((r['systolic'] ?? 120) <= 120 ||
        (r['sugar_fasting'] ?? 90) <= 100 ||
        r['thyroid_status'] == 'No' ||
        r['cholesterol_status'] == 'No' ||
        r['pcod_status'] == 'No' ||
        r['gastric_status'] == 'No' ||
        (r['heart_rate'] ?? 72) <= 75 ||
        (r['hemoglobin'] ?? 14) >= 13)
      score += 150;
    else if ((r['systolic'] ?? 120) <= 135 ||
        (r['sugar_fasting'] ?? 90) <= 120 ||
        r['thyroid_status'] == 'Controlled' ||
        r['cholesterol_status'] == 'Borderline' ||
        (r['heart_rate'] ?? 72) <= 85)
      score += 100;
    else if ((r['systolic'] ?? 120) <= 145 ||
        (r['sugar_fasting'] ?? 90) <= 140 ||
        (r['heart_rate'] ?? 72) <= 100)
      score += 50;
    else
      score += 20;

    // PILLAR 3: DIET (Max: 150)
    // Cases: 150, 100, 60, 20
    if (r['food_quality'] == 'Excellent' ||
        r['alcohol_habit'] == 'No' ||
        r['smoking_habit'] == 'No' ||
        r['eating_schedule'] == 'Regular' ||
        r['fasting_habit'] == 'Regularly')
      score += 150;
    else if (r['food_quality'] == 'Good' ||
        r['alcohol_habit'] == 'Occasionally' ||
        r['eating_schedule'] == 'Mostly Regular')
      score += 100;
    else if (r['food_quality'] == 'Average' ||
        r['smoking_habit'] == 'Occasionally' ||
        r['fasting_habit'] == 'Occasionally')
      score += 60;
    else
      score += 20;

    // PILLAR 4: WELLBEING (Max: 112.5)
    // Cases: 112.5, 75, 40, 15
    if (r['stress_level_percent'] <= 20 ||
        r['sleep_hours'] >= 8 ||
        r['energy_level'] == 'High' ||
        r['mood_level'] == 'Very positive' ||
        r['hobby_frequency'] == 'Daily')
      score += 112.5;
    else if (r['stress_level_percent'] <= 50 ||
        r['sleep_hours'] >= 7 ||
        r['energy_level'] == 'Moderate' ||
        r['mood_level'] == 'Good' ||
        r['hobby_frequency'] == 'Often')
      score += 75;
    else if (r['stress_level_percent'] <= 75 ||
        r['sleep_hours'] >= 6 ||
        r['mood_level'] == 'Neutral' ||
        r['hobby_frequency'] == 'Sometimes')
      score += 40;
    else
      score += 15;

    // PILLAR 5: TONGUE (Max: 112.5)
    // Cases: 112.5, 75, 40, 15
    if (r['tongue_color'] == 'Pink' ||
        r['tongue_coating'] == 'None' ||
        r['tongue_cracks'] == 'None' ||
        r['tongue_shape'] == 'Normal' ||
        r['tongue_moisture'] == 'Normal')
      score += 112.5;
    else if (r['tongue_color'] == 'Light Pink' ||
        r['tongue_coating'] == 'Thin white' ||
        r['tongue_moisture'] == 'Slightly dry')
      score += 75;
    else if (r['tongue_color'] == 'Red' ||
        r['tongue_coating'] == 'Yellow' ||
        r['tongue_cracks'] == 'Small' ||
        r['tongue_shape'] == 'Slightly Swollen')
      score += 40;
    else
      score += 15;

    r['health_score'] = score.round();
    return r;
  }

  static const List<Shadow> _headingShadows = [
    Shadow(color: Color(0xCC000000), blurRadius: 10, offset: Offset(0, 2)),
  ];

  static const List<Shadow> _bodyShadows = [
    Shadow(color: Color(0xBF000000), blurRadius: 6, offset: Offset(0, 1)),
  ];

  BoxDecoration _cardDecoration({bool accentBorder = false}) {
    return BoxDecoration(
      color: accentBorder
          ? Colors.lightBlueAccent.withValues(alpha: 0.24)
          : const Color(0x36111722),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(
        color: accentBorder
            ? Colors.lightBlueAccent
            : Colors.white.withValues(alpha: 0.30),
      ),
      boxShadow: const [
        BoxShadow(
          color: Color(0x22000000),
          blurRadius: 14,
          offset: Offset(0, 6),
        ),
      ],
    );
  }

  BoxDecoration _chipDecoration(bool isSelected) {
    return BoxDecoration(
      color: isSelected
          ? Colors.lightBlueAccent.withOpacity(0.32)
          : const Color(0x73000000),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: isSelected
            ? Colors.lightBlueAccent
            : Colors.white.withOpacity(0.28),
        width: isSelected ? 1.4 : 1.0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          OnboardingKenBurnsBackground(currentPageIndex: step - 1),

          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12.0,
                        vertical: 4.0,
                      ),
                      child: Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.black.withOpacity(0.42),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.26),
                              ),
                            ),
                            child: step > 1
                                ? IconButton(
                                    iconSize: step == 3 ? 19 : 24,
                                    padding: const EdgeInsets.all(8),
                                    constraints: step == 3
                                        ? const BoxConstraints.tightFor(
                                            width: 40,
                                            height: 40,
                                          )
                                        : null,
                                    icon: const Icon(
                                      Icons.arrow_back_ios_new,
                                      color: Colors.white,
                                    ),
                                    onPressed: () {
                                      FocusManager.instance.primaryFocus
                                          ?.unfocus();
                                      setState(() {
                                        step--;
                                      });
                                    },
                                  )
                                : IconButton(
                                    icon: const Icon(
                                      Icons.close,
                                      color: Colors.white,
                                    ),
                                    onPressed: () => Navigator.pop(context),
                                  ),
                          ),
                          const Spacer(),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: step == 1
                          ? 6
                          : step == 3
                          ? 6
                          : (step == 4 || step == 5 || step == 6)
                          ? 8
                          : step >= 7
                          ? 4
                          : 20,
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        step == 1
                            ? 'Tell us about your daily movement'
                            : step == 2
                            ? 'Tell us about your workouts'
                            : step == 3
                            ? 'Tell us about your sports activity'
                            : step == 4
                            ? 'Tell us about your sugar levels'
                            : step == 5
                            ? 'Tell us about your vital readings'
                            : step == 6
                            ? 'Tell us about your health conditions'
                            : step == 7
                            ? 'Tell us about your diet'
                            : step == 8
                            ? 'Tell us about your wellbeing'
                            : 'Tell us about your Tongue',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: step == 3 ? 21 : 24,
                          fontWeight: FontWeight.w700,
                          height: 1.22,
                          shadows: _headingShadows,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    SizedBox(
                      height: step == 3
                          ? 4
                          : (step == 4 || step == 5 || step == 6)
                          ? 4
                          : step >= 7
                          ? 2
                          : 8,
                    ),

                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: step == 3 ? 16 : 24,
                      ),
                      child: Text(
                        step <= 3
                            ? 'Move each slider to match your routine'
                            : step <= 5
                            ? 'Enter the values if you know them'
                            : 'enter yes or No to know you',
                        style: TextStyle(
                          color: const Color(0xEBFFFFFF),
                          fontSize: step == 3 ? 14 : 15,
                          height: 1.35,
                          shadows: _bodyShadows,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    SizedBox(
                      height: step == 1
                          ? 10
                          : step == 3
                          ? 10
                          : step == 4
                          ? 10
                          : (step == 5 || step == 6)
                          ? 6
                          : step >= 7
                          ? 4
                          : 24,
                    ),

                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 350),
                        transitionBuilder: (child, animation) {
                          final offsetAnimation = Tween<Offset>(
                            begin: const Offset(1.0, 0.0),
                            end: Offset.zero,
                          ).animate(animation);

                          return SlideTransition(
                            position: offsetAnimation,
                            child: child,
                          );
                        },
                        child: step == 3
                            ? KeyedSubtree(
                                key: ValueKey(step),
                                child: _buildSportsGridSection(),
                              )
                            : step == 4
                            ? KeyedSubtree(
                                key: ValueKey(step),
                                child: _buildSugarSection(),
                              )
                            : step == 5
                            ? KeyedSubtree(
                                key: ValueKey(step),
                                child: _buildVitalsSection(),
                              )
                            : step == 6
                            ? KeyedSubtree(
                                key: ValueKey(step),
                                child: _buildConditionsSection(),
                              )
                            : step == 7
                            ? KeyedSubtree(
                                key: ValueKey(step),
                                child: _buildDietSection(),
                              )
                            : step == 8
                            ? KeyedSubtree(
                                key: ValueKey(step),
                                child: _buildWellbeingSection(),
                              )
                            : step == 9
                            ? KeyedSubtree(
                                key: ValueKey(step),
                                child: _buildTongueSection(),
                              )
                            : SingleChildScrollView(
                                key: ValueKey(step),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: step == 1
                                      ? movementQuestions()
                                      : movementQuestionsFallback(step),
                                ),
                              ),
                      ),
                    ),

                    Padding(
                      padding: step == 3
                          ? const EdgeInsets.fromLTRB(16, 8, 16, 12)
                          : step >= 7
                          ? const EdgeInsets.fromLTRB(16, 8, 16, 10)
                          : const EdgeInsets.all(16),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                          child: SizedBox(
                            height: 56,
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ButtonStyle(
                                backgroundColor:
                                    WidgetStateProperty.resolveWith((states) {
                                      if (states.contains(
                                        WidgetState.disabled,
                                      )) {
                                        return Colors.white.withValues(
                                          alpha: 0.04,
                                        );
                                      }
                                      if (states.contains(
                                        WidgetState.pressed,
                                      )) {
                                        return Colors.white.withValues(
                                          alpha: 0.16,
                                        );
                                      }
                                      return Colors.black.withValues(
                                        alpha: 0.16,
                                      );
                                    }),
                                foregroundColor:
                                    WidgetStateProperty.resolveWith((states) {
                                      if (states.contains(
                                        WidgetState.disabled,
                                      )) {
                                        return Colors.white38;
                                      }
                                      return Colors.white;
                                    }),
                                overlayColor: WidgetStatePropertyAll(
                                  Colors.white.withOpacity(0.12),
                                ),
                                elevation: const WidgetStatePropertyAll(0),
                                shadowColor: const WidgetStatePropertyAll(
                                  Colors.transparent,
                                ),
                                surfaceTintColor: const WidgetStatePropertyAll(
                                  Colors.transparent,
                                ),
                                side: WidgetStateProperty.resolveWith((states) {
                                  if (states.contains(WidgetState.disabled)) {
                                    return BorderSide(
                                      color: Colors.white.withOpacity(0.12),
                                    );
                                  }
                                  return BorderSide(
                                    color: Colors.white.withOpacity(0.32),
                                    width: 1.2,
                                  );
                                }),
                                shape: WidgetStatePropertyAll(
                                  RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(28),
                                  ),
                                ),
                              ),
                              onPressed: () {
                                FocusManager.instance.primaryFocus?.unfocus();
                                if (step < 9) {
                                  setState(() {
                                    step++;
                                    if (step == 3) {
                                      sportsTouched = false;
                                      selectedSports.clear();
                                      _fadeController.reset();
                                    }
                                  });
                                } else {
                                  // FINISH LOGIC
                                  final _responses = _collectResponses();

                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => SignUpPage(
                                        preLoginData: {
                                          'profile': widget.onboardingData,
                                          'health': _responses,
                                        },
                                      ),
                                    ),
                                  );
                                }
                              },

                              child: Text(
                                step < 9 ? 'Continue →' : 'Finish →',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- QUESTIONS (UNCHANGED) ----------------

  List<Widget> movementQuestions() => [
    activityCard(
      title: 'Walking',
      subtitle:
          'What is your typical daily step count for keeping active and energized?',
      value: steps,
      max: 30000,
      unit: 'steps',
      controller: stepsController,
      preserveTypography: true,
      bottomMargin: 12,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      stepperSpacingTop: 8,
      onChanged: (v) {
        setState(() {
          steps = v;
          stepsController.text = v.round().toString();
        });
      },
    ),
    activityCard(
      title: 'Jogging',
      subtitle:
          'How much time do you dedicate to keeping your heart strong and healthy?',
      value: jogging,
      max: 180,
      unit: 'min',
      controller: joggingController,
      preserveTypography: true,
      bottomMargin: 12,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      stepperSpacingTop: 8,
      onChanged: (v) {
        setState(() {
          jogging = v;
          joggingController.text = v.round().toString();
        });
      },
    ),
    activityCard(
      title: 'Running',
      subtitle:
          'What does your routine look like when you push your pace and endurance?',
      value: running,
      max: 180,
      unit: 'min',
      controller: runningController,
      preserveTypography: true,
      bottomMargin: 10,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      stepperSpacingTop: 8,
      onChanged: (v) {
        setState(() {
          running = v;
          runningController.text = v.round().toString();
        });
      },
    ),
  ];

  List<Widget> workoutQuestions() => [
    const SizedBox(height: 12),
    activityCard(
      title: 'Gym',
      subtitle: 'Time dedicated to building strength and fitness',
      value: gym,
      max: 180,
      unit: 'min',
      controller: gymController,
      preserveTypography: true,
      bottomMargin: 18,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      stepperSpacingTop: 14,
      onChanged: (v) {
        setState(() {
          gym = v;
          gymController.text = v.round().toString();
        });
      },
    ),
    activityCard(
      title: 'Yoga',
      subtitle: 'Time dedicated to flexibility, balance, and mindfulness',
      value: yoga,
      max: 180,
      unit: 'min',
      controller: yogaController,
      preserveTypography: true,
      bottomMargin: 14,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      stepperSpacingTop: 14,
      onChanged: (v) {
        setState(() {
          yoga = v;
          yogaController.text = v.round().toString();
        });
      },
    ),
  ];
  Widget _buildSportsGridSection() {
    final bool hasAnyInput = sportsMinutes.values.any((v) => v > 0);

    return LayoutBuilder(
      builder: (context, constraints) {
        const double crossAxisSpacing = 10.0;
        final double horizontalPadding = constraints.maxWidth < 340
            ? 12.0
            : 16.0;
        final double textScale =
            (MediaQuery.textScalerOf(context).scale(14) / 14.0).clamp(1.0, 1.5);
        final double mainAxisSpacing = constraints.maxHeight < 420 ? 8.0 : 12.0;
        final double totalBannerReserve = hasAnyInput
            ? (48.0 * textScale)
            : 0.0;
        final double totalBannerGap = hasAnyInput ? mainAxisSpacing : 0.0;
        final double gridAvailableHeight =
            (constraints.maxHeight - totalBannerReserve - totalBannerGap).clamp(
              0.0,
              constraints.maxHeight,
            );
        final double maxFitRowHeight =
            (gridAvailableHeight - (mainAxisSpacing * 3)) / 4;
        final double minUsableCardHeight = 96.0 * textScale;

        final bool fitsWithoutScroll = maxFitRowHeight >= minUsableCardHeight;
        final double cardHeight = fitsWithoutScroll
            ? maxFitRowHeight.clamp(minUsableCardHeight, 134.0)
            : minUsableCardHeight;

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: Column(
            children: [
              Expanded(
                child: GridView.builder(
                  key: const ValueKey<String>('sports_grid_view'),
                  padding: EdgeInsets.zero,
                  physics: fitsWithoutScroll
                      ? const NeverScrollableScrollPhysics()
                      : const BouncingScrollPhysics(),
                  itemCount: _sportsGridOrder.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: crossAxisSpacing,
                    mainAxisSpacing: mainAxisSpacing,
                    mainAxisExtent: cardHeight,
                  ),
                  itemBuilder: (context, index) {
                    final sport = _sportsGridOrder[index];
                    return sportMinuteCard(
                      title: sport,
                      icon: sportsIcons[sport]!,
                      value: sportsMinutes[sport] ?? 0,
                      compact: true,
                      celebrationToken: _sportCelebrationCounts[sport],
                      appreciationMaxLines: cardHeight >= 112 ? 2 : 1,
                      onChanged: (v) {
                        final prev = sportsMinutes[sport] ?? 0;
                        setState(() {
                          sportsMinutes[sport] = v;
                          if ((v - prev).abs() > 1e-6) {
                            _sportCelebrationCounts[sport] =
                                (_sportCelebrationCounts[sport] ?? 0) + 1;
                          }
                        });
                      },
                    );
                  },
                ),
              ),
              if (hasAnyInput) ...[
                SizedBox(height: mainAxisSpacing),
                sportTotalCard(value: totalSportsTime, compact: true),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget sportTotalCard({required double value, bool compact = false}) {
    return Container(
      margin: compact ? EdgeInsets.zero : const EdgeInsets.only(bottom: 20),
      padding: compact
          ? const EdgeInsets.symmetric(horizontal: 14, vertical: 10)
          : const EdgeInsets.all(16),
      decoration: _cardDecoration(accentBorder: true),
      child: Row(
        children: [
          Icon(Icons.timer, color: Colors.white, size: compact ? 18 : 24),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Total Sports Time',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: compact ? 14 : 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${value.round()} min',
            style: TextStyle(
              color: Colors.white,
              fontSize: compact ? 14 : 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVitalsSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double textScale =
            (MediaQuery.textScalerOf(context).scale(14) / 14.0).clamp(1.0, 1.6);
        final double cardGap = constraints.maxHeight >= 600
            ? 16.0
            : constraints.maxHeight >= 540
            ? 14.0
            : 12.0;
        final EdgeInsets cardPadding = constraints.maxHeight < 580
            ? const EdgeInsets.symmetric(horizontal: 16, vertical: 12)
            : const EdgeInsets.all(16);
        final int completedCount = [
          _committedBp,
          _committedHeartRate,
          _committedHemoglobin,
        ].where((v) => v != null).length;
        final double estimatedHeight =
            (468.0 + (cardGap * 3) + (completedCount * 16.0)) * textScale;
        final bool fitsWithoutScroll = constraints.maxHeight >= estimatedHeight;

        return SingleChildScrollView(
          key: const ValueKey<String>('vitals_compact_scroll'),
          physics: fitsWithoutScroll
              ? const NeverScrollableScrollPhysics()
              : const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'If you’re unsure, it’s okay to leave any field blank.',
                style: TextStyle(
                  color: Color(0xE6FFFFFF),
                  fontSize: 13.5,
                  height: 1.35,
                  shadows: _bodyShadows,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: cardGap),
              vitalsCard(
                icon: Icons.monitor_heart,
                title: 'Blood Pressure',
                subtitle:
                    'When was the last time you checked your blood pressure?',
                bottomMargin: 0,
                padding: cardPadding,
                celebrationValue: _committedBp,
                celebrationMessage: 'Thanks for sharing your health readings!',
                child: MicroCelebrationPulse(
                  triggerValue: _committedBp,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: vitalsField(
                          systolicController,
                          '120',
                          onCommit: _commitBloodPressure,
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text('/', style: TextStyle(color: Colors.white)),
                      ),
                      Flexible(
                        child: vitalsField(
                          diastolicController,
                          '80',
                          onCommit: _commitBloodPressure,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'mmHg',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: cardGap),
              vitalsCard(
                icon: Icons.favorite,
                title: 'Heart Rate',
                subtitle: 'Do you know your usual resting heart rate?',
                bottomMargin: 0,
                padding: cardPadding,
                celebrationValue: _committedHeartRate,
                celebrationMessage: 'Thanks for sharing your health readings!',
                child: MicroCelebrationPulse(
                  triggerValue: _committedHeartRate,
                  child: vitalsBigField(
                    heartRateController,
                    '72',
                    'bpm',
                    onCommit: _commitHeartRate,
                  ),
                ),
              ),
              SizedBox(height: cardGap),
              vitalsCard(
                icon: Icons.bloodtype,
                title: 'Hemoglobin',
                subtitle: 'Have you had a recent blood test?',
                bottomMargin: 0,
                padding: cardPadding,
                celebrationValue: _committedHemoglobin,
                celebrationMessage: 'Thanks for sharing your health readings!',
                child: MicroCelebrationPulse(
                  triggerValue: _committedHemoglobin,
                  child: vitalsBigField(
                    hemoglobinController,
                    '13.5',
                    'g/dL',
                    allowDecimal: true,
                    onCommit: _commitHemoglobin,
                  ),
                ),
              ),
              if (!fitsWithoutScroll) SizedBox(height: cardGap),
            ],
          ),
        );
      },
    );
  }

  Widget _buildConditionsSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double textScale =
            (MediaQuery.textScalerOf(context).scale(14) / 14.0).clamp(1.0, 1.6);
        final double cardGap = constraints.maxHeight >= 660
            ? 15.0
            : constraints.maxHeight >= 580
            ? 13.0
            : 12.0;
        final EdgeInsets cardPadding = constraints.maxHeight >= 720
            ? const EdgeInsets.all(16)
            : const EdgeInsets.symmetric(horizontal: 16, vertical: 12);
        final double chipGapTop = constraints.maxHeight >= 720 ? 12.0 : 10.0;
        final int completedCount = [
          thyroidAnswer,
          cholesterolAnswer,
          gastricAnswer,
          pcodAnswer,
        ].where((v) => v != null && v.isNotEmpty).length;
        final double estimatedHeight =
            (500.0 + (cardGap * 4) + (completedCount * 16.0)) * textScale;
        final bool fitsWithoutScroll = constraints.maxHeight >= estimatedHeight;

        return SingleChildScrollView(
          key: const ValueKey<String>('conditions_compact_scroll'),
          physics: fitsWithoutScroll
              ? const NeverScrollableScrollPhysics()
              : const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'You can skip anything you’re unsure about.',
                style: TextStyle(
                  color: Color(0xE6FFFFFF),
                  fontSize: 13.5,
                  height: 1.35,
                  shadows: _bodyShadows,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: cardGap),
              conditionCard(
                title: 'Thyroid',
                question:
                    'Have you ever been told you have a thyroid condition?',
                value: thyroidAnswer,
                onChanged: (v) => setState(() => thyroidAnswer = v),
                bottomMargin: 0,
                padding: cardPadding,
                chipSpacingTop: chipGapTop,
                enableCelebration: true,
                celebrationMessage: 'Thanks for sharing! Every detail helps.',
              ),
              SizedBox(height: cardGap),
              conditionCard(
                title: 'Cholesterol',
                question: 'Have you ever had high cholesterol levels?',
                value: cholesterolAnswer,
                onChanged: (v) => setState(() => cholesterolAnswer = v),
                bottomMargin: 0,
                padding: cardPadding,
                chipSpacingTop: chipGapTop,
                enableCelebration: true,
                celebrationMessage:
                    'Thanks for helping us understand your health!',
              ),
              SizedBox(height: cardGap),
              conditionCard(
                title: 'Gastric',
                question:
                    'Do you often experience acidity or stomach discomfort?',
                value: gastricAnswer,
                onChanged: (v) => setState(() => gastricAnswer = v),
                bottomMargin: 0,
                padding: cardPadding,
                chipSpacingTop: chipGapTop,
                enableCelebration: true,
                celebrationMessage:
                    'Thanks for helping us understand your health!',
              ),
              SizedBox(height: cardGap),
              conditionCard(
                title: 'PCOD / PCOS',
                question: 'Have you been diagnosed with PCOD or PCOS?',
                value: pcodAnswer,
                onChanged: (v) => setState(() => pcodAnswer = v),
                helper: 'This applies only if relevant to you',
                bottomMargin: 0,
                padding: cardPadding,
                chipSpacingTop: chipGapTop,
                enableCelebration: true,
                celebrationMessage:
                    'Thanks for helping us understand your health!',
              ),
              if (!fitsWithoutScroll) SizedBox(height: cardGap),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDietSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double textScale =
            (MediaQuery.textScalerOf(context).scale(14) / 14.0).clamp(1.0, 1.6);
        final double cardGap = constraints.maxHeight >= 690
            ? 14.0
            : constraints.maxHeight >= 630
            ? 12.0
            : 10.0;
        final EdgeInsets cardPadding = constraints.maxHeight >= 720
            ? const EdgeInsets.all(16)
            : constraints.maxHeight >= 640
            ? const EdgeInsets.symmetric(horizontal: 16, vertical: 10)
            : const EdgeInsets.symmetric(horizontal: 16, vertical: 8);
        final double titleGap = constraints.maxHeight >= 720 ? 6.0 : 3.0;
        final double chipGapTop = constraints.maxHeight >= 720
            ? 14.0
            : constraints.maxHeight >= 640
            ? 8.0
            : 6.0;
        final EdgeInsets chipPadding = constraints.maxHeight >= 720
            ? const EdgeInsets.symmetric(horizontal: 14, vertical: 10)
            : const EdgeInsets.symmetric(horizontal: 14, vertical: 6);
        final int completedCount = [
          foodQuality,
          eatingSchedule,
          fastingHabit,
          alcoholHabit,
          smokingHabit,
        ].where((v) => v != null && v.isNotEmpty).length;
        final double estimatedHeight =
            (535.0 + (cardGap * 5) + (completedCount * 16.0)) * textScale;
        final bool fitsWithoutScroll = constraints.maxHeight >= estimatedHeight;

        return SingleChildScrollView(
          key: const ValueKey<String>('diet_compact_scroll'),
          physics: fitsWithoutScroll
              ? const NeverScrollableScrollPhysics()
              : const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'This helps us understand your daily nutrition and lifestyle habits',
                style: TextStyle(
                  color: Color(0xE6FFFFFF),
                  height: 1.35,
                  shadows: _bodyShadows,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: cardGap),
              dietCard(
                icon: Icons.restaurant,
                title: 'Food Quality',
                question:
                    'How would you describe the overall quality of your daily meals?',
                options: const ['Poor', 'Average', 'Good', 'Excellent'],
                value: foodQuality,
                onChanged: (v) => setState(() => foodQuality = v),
                bottomMargin: 0,
                padding: cardPadding,
                titleGap: titleGap,
                chipSpacingTop: chipGapTop,
                chipPadding: chipPadding,
                chipSpacing: 8,
                chipRunSpacing: 6,
              ),
              SizedBox(height: cardGap),
              dietCard(
                icon: Icons.schedule,
                title: 'Eating Schedule',
                question: 'How regular is your daily meal timing?',
                options: const ['Regular', 'Somewhat regular', 'Irregular'],
                value: eatingSchedule,
                onChanged: (v) => setState(() => eatingSchedule = v),
                bottomMargin: 0,
                padding: cardPadding,
                titleGap: titleGap,
                chipSpacingTop: chipGapTop,
                chipPadding: chipPadding,
                chipSpacing: 8,
                chipRunSpacing: 6,
              ),
              SizedBox(height: cardGap),
              dietCard(
                icon: Icons.timelapse,
                title: 'Fasting Habits',
                question: 'Do you practice fasting as part of your routine?',
                options: const ['No', 'Occasionally', 'Yes'],
                value: fastingHabit,
                onChanged: (v) => setState(() => fastingHabit = v),
                bottomMargin: 0,
                padding: cardPadding,
                titleGap: titleGap,
                chipSpacingTop: chipGapTop,
                chipPadding: chipPadding,
                chipSpacing: 8,
                chipRunSpacing: 6,
              ),
              SizedBox(height: cardGap),
              dietCard(
                icon: Icons.local_bar,
                title: 'Alcohol Consumption',
                question: 'Do you consume alcohol?',
                options: const ['No', 'Occasionally', 'Yes'],
                value: alcoholHabit,
                onChanged: (v) => setState(() => alcoholHabit = v),
                bottomMargin: 0,
                padding: cardPadding,
                titleGap: titleGap,
                chipSpacingTop: chipGapTop,
                chipPadding: chipPadding,
                chipSpacing: 8,
                chipRunSpacing: 6,
              ),
              SizedBox(height: cardGap),
              dietCard(
                icon: Icons.smoking_rooms,
                title: 'Smoking',
                question: 'Do you smoke or use tobacco products?',
                options: const ['No', 'Occasionally', 'Yes'],
                value: smokingHabit,
                onChanged: (v) => setState(() => smokingHabit = v),
                bottomMargin: 0,
                padding: cardPadding,
                titleGap: titleGap,
                chipSpacingTop: chipGapTop,
                chipPadding: chipPadding,
                chipSpacing: 8,
                chipRunSpacing: 6,
              ),
              if (!fitsWithoutScroll) SizedBox(height: cardGap),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWellbeingSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double textScale =
            (MediaQuery.textScalerOf(context).scale(14) / 14.0).clamp(1.0, 1.6);
        final double cardGap = constraints.maxHeight >= 690
            ? 14.0
            : constraints.maxHeight >= 630
            ? 12.0
            : 10.0;
        final EdgeInsets cardPadding = constraints.maxHeight >= 730
            ? const EdgeInsets.all(16)
            : constraints.maxHeight >= 640
            ? const EdgeInsets.symmetric(horizontal: 16, vertical: 9)
            : const EdgeInsets.symmetric(horizontal: 16, vertical: 7.5);
        final double titleGap = constraints.maxHeight >= 730 ? 6.0 : 3.0;
        final double controlGapTop = constraints.maxHeight >= 730
            ? 14.0
            : constraints.maxHeight >= 640
            ? 7.5
            : 6.0;
        final EdgeInsets chipPadding = constraints.maxHeight >= 730
            ? const EdgeInsets.symmetric(horizontal: 14, vertical: 10)
            : const EdgeInsets.symmetric(horizontal: 14, vertical: 5.5);
        final bool useCompactStepper = constraints.maxHeight < 710;
        final int completedCount = [
          energyLevel,
          _stressCelebrationVersion != null ? 'y' : null,
          _sleepCelebrationVersion != null ? 'y' : null,
          moodLevel,
          hobbyLevel,
        ].where((v) => v != null && v.isNotEmpty).length;
        final double estimatedHeight =
            (545.0 + (cardGap * 5) + (completedCount * 16.0)) * textScale;
        final bool fitsWithoutScroll = constraints.maxHeight >= estimatedHeight;

        return SingleChildScrollView(
          key: const ValueKey<String>('wellbeing_compact_scroll'),
          physics: fitsWithoutScroll
              ? const NeverScrollableScrollPhysics()
              : const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'This helps us understand how you feel day to day',
                style: TextStyle(
                  color: Color(0xE6FFFFFF),
                  height: 1.35,
                  shadows: _bodyShadows,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: cardGap),
              wellbeingCard(
                icon: Icons.battery_charging_full,
                title: 'Energy Levels',
                question: 'How would you describe your energy most days?',
                options: const ['Very low', 'Low', 'Moderate', 'High'],
                emojiMap: const {
                  'Very low': '😔',
                  'Low': '😐',
                  'Moderate': '🙂',
                  'High': '😄',
                },
                value: energyLevel,
                onChanged: (v) => setState(() => energyLevel = v),
                bottomMargin: 0,
                padding: cardPadding,
                titleGap: titleGap,
                chipSpacingTop: controlGapTop,
                chipPadding: chipPadding,
                chipSpacing: 8,
                chipRunSpacing: 6,
                inlineEmoji: true,
              ),
              SizedBox(height: cardGap),
              activityCard(
                title: 'Stress Level',
                subtitle: 'How stressed do you feel most days?',
                value: stressSlider,
                max: 100,
                unit: '%',
                controller: stressController,
                compact: useCompactStepper,
                preserveTypography: true,
                bottomMargin: 0,
                padding: cardPadding,
                titleGap: titleGap,
                stepperSpacingTop: controlGapTop,
                enableCelebration: true,
                celebrationValue: _stressCelebrationVersion,
                celebrationMessage: 'Thanks for checking in with yourself!',
                onChanged: (v) {
                  final prev = stressSlider;
                  setState(() {
                    stressSlider = v;
                    stressController.text = v.round().toString();
                    if ((v - prev).abs() > 1e-6) {
                      _stressCelebrationVersion =
                          (_stressCelebrationVersion ?? 0) + 1;
                    }
                  });
                },
              ),
              SizedBox(height: cardGap),
              activityCard(
                title: 'Sleep Quality',
                subtitle: 'How many hours do you sleep on average?',
                value: sleepSlider,
                max: 12,
                unit: 'hrs',
                controller: sleepController,
                compact: useCompactStepper,
                preserveTypography: true,
                bottomMargin: 0,
                padding: cardPadding,
                titleGap: titleGap,
                stepperSpacingTop: controlGapTop,
                enableCelebration: true,
                celebrationValue: _sleepCelebrationVersion,
                celebrationMessage: 'Thanks for checking in with yourself!',
                onChanged: (v) {
                  final prev = sleepSlider;
                  setState(() {
                    sleepSlider = v;
                    sleepController.text = v.round().toString();
                    if ((v - prev).abs() > 1e-6) {
                      _sleepCelebrationVersion =
                          (_sleepCelebrationVersion ?? 0) + 1;
                    }
                  });
                },
              ),
              SizedBox(height: cardGap),
              wellbeingCard(
                icon: Icons.mood,
                title: 'Overall Mood',
                question: 'How has your mood been lately?',
                options: const ['Low', 'Neutral', 'Good', 'Very positive'],
                emojiMap: const {
                  'Low': '😞',
                  'Neutral': '😐',
                  'Good': '🙂',
                  'Very positive': '😄',
                },
                value: moodLevel,
                onChanged: (v) => setState(() => moodLevel = v),
                bottomMargin: 0,
                padding: cardPadding,
                titleGap: titleGap,
                chipSpacingTop: controlGapTop,
                chipPadding: chipPadding,
                chipSpacing: 8,
                chipRunSpacing: 6,
                inlineEmoji: true,
              ),
              SizedBox(height: cardGap),
              wellbeingCard(
                icon: Icons.interests,
                title: 'Hobbies & Skills',
                question: 'How often do you spend time on hobbies you enjoy?',
                options: const ['Rarely', 'Sometimes', 'Often', 'Very often'],
                emojiMap: const {
                  'Rarely': '😕',
                  'Sometimes': '🙂',
                  'Often': '😄',
                  'Very often': '🤩',
                },
                value: hobbyLevel,
                onChanged: (v) => setState(() => hobbyLevel = v),
                bottomMargin: 0,
                padding: cardPadding,
                titleGap: titleGap,
                chipSpacingTop: controlGapTop,
                chipPadding: chipPadding,
                chipSpacing: 8,
                chipRunSpacing: 6,
                inlineEmoji: true,
              ),
              if (!fitsWithoutScroll) SizedBox(height: cardGap),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTongueSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double textScale =
            (MediaQuery.textScalerOf(context).scale(14) / 14.0).clamp(1.0, 1.6);
        final double cardGap = constraints.maxHeight >= 690
            ? 14.0
            : constraints.maxHeight >= 630
            ? 12.0
            : 10.0;
        final EdgeInsets cardPadding = constraints.maxHeight >= 720
            ? const EdgeInsets.all(16)
            : constraints.maxHeight >= 640
            ? const EdgeInsets.symmetric(horizontal: 16, vertical: 10)
            : const EdgeInsets.symmetric(horizontal: 16, vertical: 8);
        final double titleGap = constraints.maxHeight >= 720 ? 6.0 : 3.0;
        final double chipGapTop = constraints.maxHeight >= 720
            ? 14.0
            : constraints.maxHeight >= 640
            ? 8.0
            : 6.0;
        final EdgeInsets chipPadding = constraints.maxHeight >= 720
            ? const EdgeInsets.symmetric(horizontal: 14, vertical: 10)
            : const EdgeInsets.symmetric(horizontal: 14, vertical: 6);
        final int completedCount = [
          tongueColor,
          tongueCoating,
          tongueMoisture,
          tongueCracks,
          tongueShape,
        ].where((v) => v != null && v.isNotEmpty).length;
        final double estimatedHeight =
            (530.0 + (cardGap * 5) + (completedCount * 16.0)) * textScale;
        final bool fitsWithoutScroll = constraints.maxHeight >= estimatedHeight;

        return SingleChildScrollView(
          key: const ValueKey<String>('tongue_compact_scroll'),
          physics: fitsWithoutScroll
              ? const NeverScrollableScrollPhysics()
              : const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'You can skip this if you’re unsure.',
                style: TextStyle(
                  color: Color(0xE6FFFFFF),
                  fontSize: 13.5,
                  height: 1.35,
                  shadows: _bodyShadows,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: cardGap),
              selectionCard(
                icon: Icons.face,
                title: 'Tongue Color',
                question: 'How does your tongue usually look?',
                options: const ['Pink', 'Pale', 'Red', 'Yellowish', 'Whitish'],
                value: tongueColor,
                onChanged: (v) => setState(() => tongueColor = v),
                bottomMargin: 0,
                padding: cardPadding,
                titleGap: titleGap,
                chipSpacingTop: chipGapTop,
                chipPadding: chipPadding,
                chipSpacing: 8,
                chipRunSpacing: 6,
              ),
              SizedBox(height: cardGap),
              selectionCard(
                icon: Icons.cleaning_services,
                title: 'Tongue Coating',
                question: 'Do you notice any coating on your tongue?',
                options: const ['None', 'Thin white', 'Thick white', 'Yellow'],
                value: tongueCoating,
                onChanged: (v) => setState(() => tongueCoating = v),
                bottomMargin: 0,
                padding: cardPadding,
                titleGap: titleGap,
                chipSpacingTop: chipGapTop,
                chipPadding: chipPadding,
                chipSpacing: 8,
                chipRunSpacing: 6,
              ),
              SizedBox(height: cardGap),
              selectionCard(
                icon: Icons.water_drop,
                title: 'Moisture',
                question: 'Does your tongue feel dry?',
                options: const ['No', 'Sometimes', 'Often'],
                value: tongueMoisture,
                onChanged: (v) => setState(() => tongueMoisture = v),
                bottomMargin: 0,
                padding: cardPadding,
                titleGap: titleGap,
                chipSpacingTop: chipGapTop,
                chipPadding: chipPadding,
                chipSpacing: 8,
                chipRunSpacing: 6,
              ),
              SizedBox(height: cardGap),
              selectionCard(
                icon: Icons.broken_image_outlined,
                title: 'Cracks',
                question: 'Do you notice any cracks on your tongue?',
                options: const ['None', 'Mild', 'Deep'],
                value: tongueCracks,
                onChanged: (v) => setState(() => tongueCracks = v),
                bottomMargin: 0,
                padding: cardPadding,
                titleGap: titleGap,
                chipSpacingTop: chipGapTop,
                chipPadding: chipPadding,
                chipSpacing: 8,
                chipRunSpacing: 6,
              ),
              SizedBox(height: cardGap),
              selectionCard(
                icon: Icons.crop_free,
                title: 'Tongue Shape',
                question: 'How would you describe the shape of your tongue?',
                options: const ['Normal', 'Swollen', 'Thin', 'Scalloped'],
                value: tongueShape,
                onChanged: (v) => setState(() => tongueShape = v),
                bottomMargin: 0,
                padding: cardPadding,
                titleGap: titleGap,
                chipSpacingTop: chipGapTop,
                chipPadding: chipPadding,
                chipSpacing: 8,
                chipRunSpacing: 6,
              ),
              if (!fitsWithoutScroll) SizedBox(height: cardGap),
            ],
          ),
        );
      },
    );
  }

  List<Widget> movementQuestionsFallback(int currentStep) =>
      currentStep == 2 ? workoutQuestions() : sugarQuestions();

  Widget _buildSugarSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double textScale =
            (MediaQuery.textScalerOf(context).scale(14) / 14.0).clamp(1.0, 1.6);
        final EdgeInsets cardPadding = constraints.maxHeight >= 580
            ? const EdgeInsets.symmetric(horizontal: 14, vertical: 12)
            : const EdgeInsets.symmetric(horizontal: 14, vertical: 10);
        final double headingGap = constraints.maxHeight >= 580 ? 10.0 : 8.0;
        final double rowSpacing = constraints.maxHeight >= 580 ? 6.0 : 5.0;
        final double inputHeight = constraints.maxHeight >= 580 ? 40.0 : 36.0;
        final int committedCount = [
          _committedSugarFasting,
          _committedSugarPp1,
          _committedSugarPp2,
          _committedSugarPp3,
          _committedHba1c,
        ].where((v) => v != null).length;
        final double estimatedHeight =
            (460.0 + (committedCount * 16.0)) * textScale;
        final bool fitsWithoutScroll = constraints.maxHeight >= estimatedHeight;

        return SingleChildScrollView(
          key: const ValueKey<String>('sugar_compact_scroll'),
          physics: fitsWithoutScroll
              ? const NeverScrollableScrollPhysics()
              : const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              sugarLevelCard(
                bottomMargin: 0,
                padding: cardPadding,
                headingGap: headingGap,
                rowSpacing: rowSpacing,
                inputHeight: inputHeight,
              ),
              if (!fitsWithoutScroll) const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  List<Widget> sugarQuestions() => [sugarLevelCard()];

  Widget sugarLevelCard({
    double bottomMargin = 20,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
    double headingGap = 16,
    double rowSpacing = 14,
    double inputHeight = 44,
  }) {
    return Container(
      key: const ValueKey<String>('sugar_level_card'),
      margin: EdgeInsets.only(bottom: bottomMargin),
      padding: padding,
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Blood Sugar Levels',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: headingGap),
          sugarRow(
            'Fasting (12 hour)',
            'Before food',
            fastingController,
            unit: 'mg/dL',
            bottomSpacing: rowSpacing,
            inputHeight: inputHeight,
            inputKey: const ValueKey<String>('sugar_input_fasting'),
            cardKey: const ValueKey<String>('sugar_card_fasting'),
            committedValue: _committedSugarFasting,
            onCommit: (raw) => _commitSugarInt(
              raw,
              _committedSugarFasting,
              (val) => _committedSugarFasting = val,
            ),
          ),
          sugarRow(
            'After breakfast (2 hour)',
            'PP1',
            pp1Controller,
            unit: 'mg/dL',
            bottomSpacing: rowSpacing,
            inputHeight: inputHeight,
            inputKey: const ValueKey<String>('sugar_input_pp1'),
            cardKey: const ValueKey<String>('sugar_card_pp1'),
            committedValue: _committedSugarPp1,
            onCommit: (raw) => _commitSugarInt(
              raw,
              _committedSugarPp1,
              (val) => _committedSugarPp1 = val,
            ),
          ),
          sugarRow(
            'After lunch (2 hours)',
            'PP2 • Recommended',
            pp2Controller,
            highlight: true,
            unit: 'mg/dL',
            bottomSpacing: rowSpacing,
            inputHeight: inputHeight,
            inputKey: const ValueKey<String>('sugar_input_pp2'),
            cardKey: const ValueKey<String>('sugar_card_pp2'),
            committedValue: _committedSugarPp2,
            onCommit: (raw) => _commitSugarInt(
              raw,
              _committedSugarPp2,
              (val) => _committedSugarPp2 = val,
            ),
          ),
          sugarRow(
            'After dinner (1 hours)',
            'PP3',
            pp3Controller,
            unit: 'mg/dL',
            bottomSpacing: rowSpacing,
            inputHeight: inputHeight,
            inputKey: const ValueKey<String>('sugar_input_pp3'),
            cardKey: const ValueKey<String>('sugar_card_pp3'),
            committedValue: _committedSugarPp3,
            onCommit: (raw) => _commitSugarInt(
              raw,
              _committedSugarPp3,
              (val) => _committedSugarPp3 = val,
            ),
          ),
          sugarRow(
            'HbA1c',
            'Long-term average blood sugar level.',
            hba1cController,
            unit: '%',
            allowDecimal: true,
            bottomSpacing: 0,
            inputHeight: inputHeight,
            inputKey: const ValueKey<String>('sugar_input_hba1c'),
            cardKey: const ValueKey<String>('sugar_card_hba1c'),
            committedValue: _committedHba1c,
            onCommit: _commitHba1c,
          ),
        ],
      ),
    );
  }

  Widget sugarRow(
    String title,
    String subtitle,
    TextEditingController controller, {
    bool highlight = false,
    String unit = 'mg/dL',
    bool allowDecimal = false,
    double bottomSpacing = 14,
    double inputHeight = 44,
    Key? inputKey,
    Key? cardKey,
    Object? committedValue,
    ValueChanged<String>? onCommit,
  }) {
    final bool hasBadge = committedValue != null;
    final inputColumn = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          unit,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 3),
        MicroCelebrationPulse(
          triggerValue: committedValue,
          child: Container(
            width: 110,
            height: inputHeight,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: highlight
                  ? Colors.greenAccent.withOpacity(0.25)
                  : Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: highlight ? Colors.greenAccent : Colors.white24,
              ),
            ),
            child: Center(
              child: CommitAwareTextField(
                fieldKey: inputKey,
                controller: controller,
                keyboardType: allowDecimal
                    ? const TextInputType.numberWithOptions(decimal: true)
                    : TextInputType.number,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
                onCommit: onCommit ?? (_) {},
              ),
            ),
          ),
        ),
      ],
    );

    return MicroCelebrationCard(
      key: cardKey,
      selectedValue: committedValue,
      appreciationMessage: 'Thanks for sharing your blood sugar readings!',
      margin: EdgeInsets.only(bottom: bottomSpacing),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      backgroundColor: highlight
          ? Colors.greenAccent.withValues(alpha: 0.08)
          : Colors.white.withValues(alpha: 0.04),
      borderColor: highlight
          ? Colors.greenAccent.withValues(alpha: 0.45)
          : Colors.white.withValues(alpha: 0.14),
      borderRadius: 16,
      baseShadows: const [],
      checkmarkSize: 16,
      sparkleIconSize: 11.5,
      appreciationFontSize: 10.5,
      appreciationPadding: const EdgeInsets.only(top: 4),
      child: Padding(
        padding: EdgeInsets.only(right: hasBadge ? 20 : 20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: highlight
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            inputColumn,
          ],
        ),
      ),
    );
  }

  List<Widget> vitalsQuestions() => [
    // -------- SCREEN LEVEL TEXT --------
    const SizedBox(height: 8),

    const SizedBox(height: 8),

    const Text(
      'If you’re unsure, it’s okay to leave any field blank.',
      style: TextStyle(
        color: Color(0xE6FFFFFF),
        fontSize: 13.5,
        height: 1.35,
        shadows: _bodyShadows,
      ),
      textAlign: TextAlign.center,
    ),

    const SizedBox(height: 24),

    // -------- BLOOD PRESSURE CARD --------
    vitalsCard(
      icon: Icons.monitor_heart,
      title: 'Blood Pressure',
      subtitle: 'When was the last time you checked your blood pressure?',
      child: Row(
        children: [
          vitalsField(systolicController, '120'),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Text('/', style: TextStyle(color: Colors.white)),
          ),
          vitalsField(diastolicController, '80'),
          const SizedBox(width: 8),
          const Text('mmHg', style: TextStyle(color: Colors.white70)),
        ],
      ),
    ),

    // -------- HEART RATE CARD --------
    vitalsCard(
      icon: Icons.favorite,
      title: 'Heart Rate',
      subtitle: 'Do you know your usual resting heart rate?',
      child: vitalsBigField(heartRateController, '72', 'bpm'),
    ),

    // -------- HEMOGLOBIN CARD --------
    vitalsCard(
      icon: Icons.bloodtype,
      title: 'Hemoglobin',
      subtitle: 'Have you had a recent blood test?',
      child: vitalsBigField(hemoglobinController, '13.5', 'g/dL'),
    ),
  ];

  Widget vitalsCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget child,
    double bottomMargin = 20,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
    Object? celebrationValue,
    String? celebrationMessage,
  }) {
    return MicroCelebrationCard(
      key: ValueKey<String>('vitals_card_$title'),
      selectedValue: celebrationValue,
      appreciationMessage: celebrationMessage,
      margin: EdgeInsets.only(bottom: bottomMargin),
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 24),
            child: Row(
              children: [
                Icon(icon, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget vitalsField(
    TextEditingController c,
    String hint, {
    ValueChanged<String>? onCommit,
  }) {
    return Container(
      width: 72,
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0x59000000),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white24),
      ),
      child: CommitAwareTextField(
        controller: c,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white60),
          border: InputBorder.none,
        ),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        onCommit: onCommit ?? (_) {},
      ),
    );
  }

  Widget vitalsBigField(
    TextEditingController c,
    String hint,
    String unit, {
    bool allowDecimal = false,
    ValueChanged<String>? onCommit,
  }) {
    return Container(
      width: 136,
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0x59000000),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white24),
      ),
      child: CommitAwareTextField(
        controller: c,
        keyboardType: allowDecimal
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.number,
        textAlign: TextAlign.center,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white60),
          suffixText: ' $unit',
          suffixStyle: const TextStyle(color: Colors.white70),
          border: InputBorder.none,
        ),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        onCommit: onCommit ?? (_) {},
      ),
    );
  }

  List<Widget> conditionsQuestions() => [
    // -------- SCREEN LEVEL TEXT --------

    const SizedBox(height: 8),

    const Text(
      'You can skip anything you’re unsure about.',
      style: TextStyle(
        color: Color(0xE6FFFFFF),
        fontSize: 13.5,
        height: 1.35,
        shadows: _bodyShadows,
      ),
      textAlign: TextAlign.center,
    ),

    const SizedBox(height: 24),

    // -------- THYROID --------
    conditionCard(
      title: 'Thyroid',
      question: 'Have you ever been told you have a thyroid condition?',
      value: thyroidAnswer,
      onChanged: (v) => setState(() => thyroidAnswer = v),
    ),

    // -------- CHOLESTEROL --------
    conditionCard(
      title: 'Cholesterol',
      question: 'Have you ever had high cholesterol levels?',
      value: cholesterolAnswer,
      onChanged: (v) => setState(() => cholesterolAnswer = v),
    ),

    // -------- GASTRIC --------
    conditionCard(
      title: 'Gastric',
      question: 'Do you often experience acidity or stomach discomfort?',
      value: gastricAnswer,
      onChanged: (v) => setState(() => gastricAnswer = v),
    ),

    // -------- PCOD --------
    conditionCard(
      title: 'PCOD / PCOS',
      question: 'Have you been diagnosed with PCOD or PCOS?',
      value: pcodAnswer,
      onChanged: (v) => setState(() => pcodAnswer = v),
      helper: 'This applies only if relevant to you',
    ),
  ];
  Widget conditionCard({
    required String title,
    required String question,
    required String? value,
    required ValueChanged<String> onChanged,
    String? helper,
    double bottomMargin = 20,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
    double chipSpacingTop = 14,
    bool enableCelebration = false,
    String? celebrationMessage,
  }) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.only(right: enableCelebration ? 24 : 0),
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(question, style: const TextStyle(color: Colors.white70)),

        if (helper != null) ...[
          const SizedBox(height: 4),
          Text(
            helper,
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],

        SizedBox(height: chipSpacingTop),

        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            choiceChip(
              'Yes',
              value,
              onChanged,
              animateSelection: enableCelebration,
            ),
            choiceChip(
              'No',
              value,
              onChanged,
              animateSelection: enableCelebration,
            ),
            choiceChip(
              'Not sure',
              value,
              onChanged,
              animateSelection: enableCelebration,
            ),
          ],
        ),
      ],
    );

    if (enableCelebration) {
      return MicroCelebrationCard(
        key: ValueKey<String>('choice_card_$title'),
        selectedValue: value,
        appreciationMessage: celebrationMessage,
        margin: EdgeInsets.only(bottom: bottomMargin),
        padding: padding,
        appreciationFontSize: 11.0,
        appreciationPadding: const EdgeInsets.only(top: 4),
        child: content,
      );
    }

    return Container(
      key: ValueKey<String>('choice_card_$title'),
      margin: EdgeInsets.only(bottom: bottomMargin),
      padding: padding,
      decoration: _cardDecoration(),
      child: content,
    );
  }

  Widget choiceChip(
    String label,
    String? selected,
    ValueChanged<String> onTap, {
    bool animateSelection = false,
  }) {
    final bool isSelected = selected == label;
    final labelText = Text(
      label,
      style: TextStyle(
        color: Colors.white,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
      ),
    );

    if (animateSelection) {
      return MicroCelebrationChip(
        isSelected: isSelected,
        onTap: () => onTap(label),
        decoration: _chipDecoration(isSelected),
        child: labelText,
      );
    }

    return GestureDetector(
      onTap: () => onTap(label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: _chipDecoration(isSelected),
        child: labelText,
      ),
    );
  }

  List<Widget> dietQuestions() => [
    const Text(
      'This helps us understand your daily nutrition and lifestyle habits',
      style: TextStyle(
        color: Color(0xE6FFFFFF),
        height: 1.35,
        shadows: _bodyShadows,
      ),
      textAlign: TextAlign.center,
    ),

    const SizedBox(height: 24),

    // 🍽 Food Quality
    dietCard(
      icon: Icons.restaurant,
      title: 'Food Quality',
      question:
          'How would you describe the overall quality of your daily meals?',
      options: const ['Poor', 'Average', 'Good', 'Excellent'],
      value: foodQuality,
      onChanged: (v) => setState(() => foodQuality = v),
    ),

    // ⏰ Eating Schedule
    dietCard(
      icon: Icons.schedule,
      title: 'Eating Schedule',
      question: 'How regular is your daily meal timing?',
      options: const ['Regular', 'Somewhat regular', 'Irregular'],
      value: eatingSchedule,
      onChanged: (v) => setState(() => eatingSchedule = v),
    ),

    // ⏳ Fasting Habits
    dietCard(
      icon: Icons.timelapse,
      title: 'Fasting Habits',
      question: 'Do you practice fasting as part of your routine?',
      options: const ['No', 'Occasionally', 'Yes'],
      value: fastingHabit,
      onChanged: (v) => setState(() => fastingHabit = v),
    ),

    // 🍺 Alcohol
    dietCard(
      icon: Icons.local_bar,
      title: 'Alcohol Consumption',
      question: 'Do you consume alcohol?',
      options: const ['No', 'Occasionally', 'Yes'],
      value: alcoholHabit,
      onChanged: (v) => setState(() => alcoholHabit = v),
    ),

    // 🚬 Smoking
    dietCard(
      icon: Icons.smoking_rooms,
      title: 'Smoking',
      question: 'Do you smoke or use tobacco products?',
      options: const ['No', 'Occasionally', 'Yes'],
      value: smokingHabit,
      onChanged: (v) => setState(() => smokingHabit = v),
    ),
  ];
  Widget dietCard({
    required IconData icon,
    required String title,
    required String question,
    required List<String> options,
    required String? value,
    required ValueChanged<String> onChanged,
    double bottomMargin = 20,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
    double titleGap = 6,
    double chipSpacingTop = 14,
    EdgeInsetsGeometry chipPadding = const EdgeInsets.symmetric(
      horizontal: 14,
      vertical: 10,
    ),
    double chipSpacing = 10,
    double chipRunSpacing = 10,
  }) {
    return MicroCelebrationCard(
      key: ValueKey<String>('choice_card_$title'),
      selectedValue: value,
      appreciationMessage: 'Great! Your lifestyle information is taking shape.',
      margin: EdgeInsets.only(bottom: bottomMargin),
      padding: padding,
      appreciationFontSize: 11.0,
      appreciationPadding: const EdgeInsets.only(top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 24),
            child: Row(
              children: [
                Icon(icon, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: titleGap),
          Text(question, style: const TextStyle(color: Colors.white70)),
          SizedBox(height: chipSpacingTop),
          Wrap(
            spacing: chipSpacing,
            runSpacing: chipRunSpacing,
            children: options
                .map((o) => dietChip(o, value, onChanged, padding: chipPadding))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget dietChip(
    String label,
    String? selected,
    ValueChanged<String> onTap, {
    EdgeInsetsGeometry padding = const EdgeInsets.symmetric(
      horizontal: 14,
      vertical: 10,
    ),
  }) {
    final bool isSelected = selected == label;

    return MicroCelebrationChip(
      isSelected: isSelected,
      onTap: () => onTap(label),
      padding: padding,
      decoration: _chipDecoration(isSelected),
      child: Text(
        label,
        style: TextStyle(
          color: Colors.white,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
    );
  }

  List<Widget> wellbeingQuestions() => [
    const SizedBox(height: 8),

    const Text(
      'This helps us understand how you feel day to day',
      style: TextStyle(
        color: Color(0xE6FFFFFF),
        height: 1.35,
        shadows: _bodyShadows,
      ),
      textAlign: TextAlign.center,
    ),

    const SizedBox(height: 24),

    // ✅ ENERGY (options – SAME AS BEFORE)
    wellbeingCard(
      icon: Icons.battery_charging_full,
      title: 'Energy Levels',
      question: 'How would you describe your energy most days?',
      options: const ['Very low', 'Low', 'Moderate', 'High'],
      emojiMap: const {
        'Very low': '😔',
        'Low': '😐',
        'Moderate': '🙂',
        'High': '😄',
      },
      value: energyLevel,
      onChanged: (v) => setState(() => energyLevel = v),
    ),

    // ✅ STRESS (SLIDER STYLE)
    activityCard(
      title: 'Stress Level',
      subtitle: 'How stressed do you feel most days?',
      value: stressSlider,
      max: 100,
      unit: '%',
      controller: stressController,
      onChanged: (v) {
        setState(() {
          stressSlider = v;
          stressController.text = v.round().toString();
        });
      },
    ),

    // ✅ SLEEP (SLIDER STYLE)
    activityCard(
      title: 'Sleep Quality',
      subtitle: 'How many hours do you sleep on average?',
      value: sleepSlider,
      max: 12,
      unit: 'hrs',
      controller: sleepController,
      onChanged: (v) {
        setState(() {
          sleepSlider = v;
          sleepController.text = v.round().toString();
        });
      },
    ),

    // ✅ MOOD (options – SAME)
    wellbeingCard(
      icon: Icons.mood,
      title: 'Overall Mood',
      question: 'How has your mood been lately?',
      options: const ['Low', 'Neutral', 'Good', 'Very positive'],
      emojiMap: const {
        'Low': '😞',
        'Neutral': '😐',
        'Good': '🙂',
        'Very positive': '😄',
      },
      value: moodLevel,
      onChanged: (v) => setState(() => moodLevel = v),
    ),

    // ✅ HOBBIES (options – SAME)
    wellbeingCard(
      icon: Icons.interests,
      title: 'Hobbies & Skills',
      question: 'How often do you spend time on hobbies you enjoy?',
      options: const ['Rarely', 'Sometimes', 'Often', 'Very often'],
      emojiMap: const {
        'Rarely': '😕',
        'Sometimes': '🙂',
        'Often': '😄',
        'Very often': '🤩',
      },
      value: hobbyLevel,
      onChanged: (v) => setState(() => hobbyLevel = v),
    ),
  ];

  Widget wellbeingCard({
    required IconData icon,
    required String title,
    required String question,
    required List<String> options,
    required Map<String, String> emojiMap,
    required String? value,
    required ValueChanged<String> onChanged,
    double bottomMargin = 20,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
    double titleGap = 6,
    double chipSpacingTop = 14,
    EdgeInsetsGeometry chipPadding = const EdgeInsets.symmetric(
      horizontal: 14,
      vertical: 10,
    ),
    double chipSpacing = 10,
    double chipRunSpacing = 10,
    bool inlineEmoji = false,
  }) {
    final String? selectedEmoji = value != null
        ? (emojiMap[value] ?? '')
        : null;
    return MicroCelebrationCard(
      key: ValueKey<String>('choice_card_$title'),
      selectedValue: value,
      appreciationMessage: 'Thanks for checking in with yourself!',
      margin: EdgeInsets.only(bottom: bottomMargin),
      padding: padding,
      appreciationFontSize: 11.0,
      appreciationPadding: const EdgeInsets.only(top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // 🔹 ICON + TITLE
          Padding(
            padding: const EdgeInsets.only(right: 24),
            child: Row(
              children: [
                Icon(icon, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (inlineEmoji && selectedEmoji != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    selectedEmoji,
                    style: const TextStyle(fontSize: 20, height: 1.0),
                  ),
                ],
              ],
            ),
          ),

          SizedBox(height: titleGap),

          // 🔹 QUESTION
          Text(question, style: const TextStyle(color: Colors.white70)),

          SizedBox(height: chipSpacingTop),

          // 🔹 EMOJI (ONLY AFTER SELECTION)
          if (!inlineEmoji && value != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AnimatedSlide(
                offset: const Offset(0, -0.15),
                duration: const Duration(milliseconds: 300),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 300),
                  opacity: 1,
                  child: Text(
                    selectedEmoji ?? '',
                    style: const TextStyle(fontSize: 36),
                  ),
                ),
              ),
            ),

          // 🔹 OPTIONS
          Wrap(
            spacing: chipSpacing,
            runSpacing: chipRunSpacing,
            children: options.map((o) {
              final bool selected = value == o;

              return MicroCelebrationChip(
                isSelected: selected,
                onTap: () => onChanged(o),
                padding: chipPadding,
                decoration: _chipDecoration(selected),
                child: Text(
                  o,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  List<Widget> tongueQuestions() => [
    const SizedBox(height: 8),

    const Text(
      'You can skip this if you’re unsure.',
      style: TextStyle(
        color: Color(0xE6FFFFFF),
        fontSize: 13.5,
        height: 1.35,
        shadows: _bodyShadows,
      ),
      textAlign: TextAlign.center,
    ),

    const SizedBox(height: 24),

    // 👅 Tongue Color
    selectionCard(
      icon: Icons.face,
      title: 'Tongue Color',
      question: 'How does your tongue usually look?',
      options: const ['Pink', 'Pale', 'Red', 'Yellowish', 'Whitish'],
      value: tongueColor,
      onChanged: (v) => setState(() => tongueColor = v),
    ),

    // 🧼 Tongue Coating
    selectionCard(
      icon: Icons.cleaning_services,
      title: 'Tongue Coating',
      question: 'Do you notice any coating on your tongue?',
      options: const ['None', 'Thin white', 'Thick white', 'Yellow'],
      value: tongueCoating,
      onChanged: (v) => setState(() => tongueCoating = v),
    ),

    // 💧 Tongue Moisture
    selectionCard(
      icon: Icons.water_drop,
      title: 'Moisture',
      question: 'Does your tongue feel dry?',
      options: const ['No', 'Sometimes', 'Often'],
      value: tongueMoisture,
      onChanged: (v) => setState(() => tongueMoisture = v),
    ),

    // 🧩 Tongue Cracks
    selectionCard(
      icon: Icons.broken_image_outlined,
      title: 'Cracks',
      question: 'Do you notice any cracks on your tongue?',
      options: const ['None', 'Mild', 'Deep'],
      value: tongueCracks,
      onChanged: (v) => setState(() => tongueCracks = v),
    ),

    // 👄 Tongue Shape
    selectionCard(
      icon: Icons.crop_free,
      title: 'Tongue Shape',
      question: 'How would you describe the shape of your tongue?',
      options: const ['Normal', 'Swollen', 'Thin', 'Scalloped'],
      value: tongueShape,
      onChanged: (v) => setState(() => tongueShape = v),
    ),
  ];
  Widget selectionCard({
    required IconData icon,
    required String title,
    required String question,
    required List<String> options,
    required String? value,
    required ValueChanged<String> onChanged,
    double bottomMargin = 20,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
    double titleGap = 6,
    double chipSpacingTop = 14,
    EdgeInsetsGeometry chipPadding = const EdgeInsets.symmetric(
      horizontal: 14,
      vertical: 10,
    ),
    double chipSpacing = 10,
    double chipRunSpacing = 10,
  }) {
    return MicroCelebrationCard(
      key: ValueKey<String>('choice_card_$title'),
      selectedValue: value,
      appreciationMessage: 'Thanks for completing this assessment!',
      margin: EdgeInsets.only(bottom: bottomMargin),
      padding: padding,
      appreciationFontSize: 11.0,
      appreciationPadding: const EdgeInsets.only(top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 24),
            child: Row(
              children: [
                Icon(icon, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: titleGap),
          Text(question, style: const TextStyle(color: Colors.white70)),
          SizedBox(height: chipSpacingTop),

          Wrap(
            spacing: chipSpacing,
            runSpacing: chipRunSpacing,
            children: options.map((o) {
              final selected = value == o;
              return MicroCelebrationChip(
                isSelected: selected,
                onTap: () => onChanged(o),
                padding: chipPadding,
                decoration: _chipDecoration(selected),
                child: Text(
                  o,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget sportMinuteCard({
    required String title,
    required IconData icon,
    required double value,
    required ValueChanged<double> onChanged,
    bool compact = false,
    int? celebrationToken,
    int appreciationMaxLines = 1,
  }) {
    final Widget stepper = MicroCelebrationPulse(
      triggerValue: celebrationToken,
      child: OnboardingValueStepper(
        value: value,
        min: 0,
        max: 9999,
        step: 5,
        unit: 'min',
        semanticsPrefix: '$title duration',
        inputKey: ValueKey<String>('sport_input_$title'),
        compact: compact,
        onChanged: onChanged,
      ),
    );

    return MicroCelebrationCard(
      key: ValueKey<String>('sport_card_$title'),
      selectedValue: celebrationToken,
      appreciationMessage: 'Great! Your activity routine is taking shape.',
      margin: compact ? EdgeInsets.zero : const EdgeInsets.only(bottom: 20),
      padding: compact
          ? const EdgeInsets.symmetric(horizontal: 10, vertical: 7)
          : const EdgeInsets.all(16),
      borderRadius: compact ? 18 : 22,
      checkmarkSize: compact ? 16 : 20,
      sparkleIconSize: compact ? 11 : 13,
      appreciationFontSize: compact ? 9.5 : 11.5,
      appreciationMaxLines: compact ? appreciationMaxLines : null,
      appreciationPadding: EdgeInsets.only(top: compact ? 2 : 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.only(right: compact ? 18 : 24),
            child: Row(
              children: [
                Icon(icon, color: Colors.white, size: compact ? 17 : 24),
                SizedBox(width: compact ? 6 : 8),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: compact ? 14 : 18,
                      fontWeight: FontWeight.w600,
                      height: compact ? 1.15 : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: compact ? 3 : 14),
          stepper,
        ],
      ),
    );
  }

  Widget activityCard({
    required String title,
    required String subtitle,
    required double value,
    required double max,
    required String unit,
    required TextEditingController controller,
    required ValueChanged<double> onChanged,
    double min = 0,
    double? stepSize,
    bool compact = false,
    bool preserveTypography = false,
    double bottomMargin = 20,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
    double titleGap = 4,
    double stepperSpacingTop = 14,
    bool enableCelebration = false,
    Object? celebrationValue,
    String? celebrationMessage,
  }) {
    final resolvedStep =
        stepSize ?? (unit == 'steps' ? 500 : (unit == 'hrs' ? 1 : 5));
    final stepper = OnboardingValueStepper(
      value: value,
      min: min,
      max: max,
      step: resolvedStep,
      unit: unit,
      semanticsPrefix: title,
      controller: controller,
      inputKey: ValueKey<String>('activity_input_$title'),
      compact: compact,
      onChanged: onChanged,
    );

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.only(right: enableCelebration ? 24 : 0),
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(height: preserveTypography ? titleGap : 4),
        Text(subtitle, style: const TextStyle(color: Colors.white70)),
        SizedBox(height: preserveTypography ? stepperSpacingTop : 14),
        enableCelebration
            ? MicroCelebrationPulse(
                triggerValue: celebrationValue,
                child: stepper,
              )
            : stepper,
      ],
    );

    if (enableCelebration) {
      return MicroCelebrationCard(
        key: ValueKey<String>('activity_card_$title'),
        selectedValue: celebrationValue,
        appreciationMessage: celebrationMessage,
        margin: preserveTypography
            ? EdgeInsets.only(bottom: bottomMargin)
            : const EdgeInsets.only(bottom: 20),
        padding: preserveTypography ? padding : const EdgeInsets.all(16),
        appreciationFontSize: 11.0,
        appreciationPadding: const EdgeInsets.only(top: 4),
        child: content,
      );
    }

    return Padding(
      key: ValueKey<String>('activity_card_$title'),
      padding: preserveTypography
          ? EdgeInsets.only(bottom: bottomMargin)
          : const EdgeInsets.only(bottom: 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: Container(
            padding: preserveTypography ? padding : const EdgeInsets.all(16),
            decoration: _cardDecoration(),
            child: content,
          ),
        ),
      ),
    );
  }
}
