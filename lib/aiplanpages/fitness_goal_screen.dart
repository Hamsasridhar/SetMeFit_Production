import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'dart:math';
import '../widgets/onboarding_value_stepper.dart';
import 'ai_planner.dart';
import 'body_results_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserFitnessData {
  // Supabase values
  final String gender;
  final double weight;
  final double height;
  final double age;

  // Flow values
  //Map<String, dynamic>? results;
  String? fitnessGoal;
  double? currentWeight;
  double? targetWeight;
  int? weeksToTarget;
  String? bodyFat;
  Set<int> focusAreas = {};
  String? activityIndex;
  int? workoutPlace;
  Set<int> selectedInjuries = {};

  UserFitnessData({

    required this.gender,
    required this.weight,
    required this.height,
    required this.age,
  });
}

/// Shared obsidian-and-amber backdrop consistent with ZainWelcomeScreen.
class _ZainQuestionnaireBackdrop extends StatelessWidget {
  final Widget child;

  const _ZainQuestionnaireBackdrop({required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.65),
          radius: 1.45,
          colors: [
            Color(0xFF241104),
            Color(0xFF0A0A0E),
            Colors.black,
          ],
          stops: [0.0, 0.48, 1.0],
        ),
      ),
      child: child,
    );
  }
}

/// Unified header bar with working Back button, app logo, and 5-step progress indicator.
class _ZainQuestionnaireHeader extends StatelessWidget {
  final int currentStep;
  static const int _totalSteps = 5;

  const _ZainQuestionnaireHeader({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    final orangeLight = Colors.orange.shade400;
    final orangeDark = Colors.orange.shade800;

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Back',
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 18,
                  color: Colors.white70,
                ),
                onPressed: () => Navigator.maybePop(context),
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const ZainAppLogo(size: 24),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'SetMeFit',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        softWrap: false,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF261406),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: orangeLight.withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  '$currentStep / $_totalSteps',
                  maxLines: 1,
                  softWrap: false,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.orange.shade300,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_totalSteps, (index) {
              final active = index == currentStep - 1;
              final completed = index < currentStep;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                margin: const EdgeInsets.symmetric(horizontal: 5),
                width: active ? 28 : 18,
                height: 4.5,
                decoration: BoxDecoration(
                  gradient: completed
                      ? LinearGradient(colors: [orangeLight, orangeDark])
                      : null,
                  color: completed ? null : Colors.white12,
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class FitnessGoalScreen extends StatefulWidget {
  // ✅ ADD THESE FIELDS
  //final Map<String, dynamic> results;
  final String gender;
  final double weight;
  final double height;
  final double age;

  const FitnessGoalScreen({
    super.key,
    //required this.results,
    required this.gender,
    required this.weight,
    required this.height,
    required this.age,
  });

  @override
  State<FitnessGoalScreen> createState() => _FitnessGoalScreenState();
}

class _FitnessGoalScreenState extends State<FitnessGoalScreen> {
  late UserFitnessData userData;
  int selectedIndex = -1;

  @override
  void initState() {
    super.initState();
    // Initialize the shared data object with Supabase values
    userData = UserFitnessData(
      gender: widget.gender,
      weight: widget.weight,
      height: widget.height,
      age: widget.age,
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;

    return Scaffold(
      backgroundColor: Colors.black,
      body: _ZainQuestionnaireBackdrop(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _ZainQuestionnaireHeader(currentStep: 1),
                const SizedBox(height: 22),

                // ===== TITLE =====
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(text: "What's your "),
                            TextSpan(
                              text: 'fitness goal?',
                              style: TextStyle(color: Colors.orange.shade400),
                            ),
                          ],
                        ),
                        style: GoogleFonts.poppins(
                          fontSize: (screenWidth * 0.068).clamp(22.0, 26.0),
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Your goal shapes every workout, macro, and target.',
                        style: GoogleFonts.poppins(
                          fontSize: (screenWidth * 0.036).clamp(13.0, 14.5),
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      const double cardSpacing = 14.0;
                      final double cardWidth =
                          ((constraints.maxWidth - cardSpacing) / 2)
                              .clamp(124.0, 220.0);
                      final double cardHeight =
                          (cardWidth * 1.48).clamp(205.0, 272.0);

                      return Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: cardWidth,
                                child: GoalCard(
                                  title: 'Weight Loss',
                                  subtitle: 'Burn fat & lean down',
                                  tag: 'FAT BURN',
                                  icon: Icons.local_fire_department_rounded,
                                  height: cardHeight,
                                  imagePath: widget.gender == 'Male'
                                      ? 'assets/weight_loss_boy.png'
                                      : 'assets/weight_lossgirls.png',
                                  selected: selectedIndex == 0,
                                  onTap: () {
                                    setState(() => selectedIndex = 0);
                                    userData.fitnessGoal = 'Weight Loss';
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => TargetWeightScreen(
                                          userData: userData,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: cardSpacing),
                              SizedBox(
                                width: cardWidth,
                                child: GoalCard(
                                  title: 'Muscle Build',
                                  subtitle: 'Strength & lean mass',
                                  tag: 'STRENGTH',
                                  icon: Icons.fitness_center_rounded,
                                  height: cardHeight,
                                  imagePath: widget.gender == 'Male'
                                      ? 'assets/muscle_buildboys.png'
                                      : 'assets/muscle_buildgirls.png',
                                  selected: selectedIndex == 1,
                                  onTap: () {
                                    setState(() => selectedIndex = 1);
                                    userData.fitnessGoal = 'Muscle Build';
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => TargetWeightScreen(
                                          userData: userData,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Center(
                            child: SizedBox(
                              width: cardWidth,
                              child: GoalCard(
                                title: 'Keep Fit',
                                subtitle: 'Stamina & daily energy',
                                tag: 'VITALITY',
                                icon: Icons.favorite_rounded,
                                height: cardHeight,
                                imagePath: widget.gender == 'Male'
                                    ? 'assets/keep_fitboys.png'
                                    : 'assets/keep_fitgirls.png',
                                selected: selectedIndex == 2,
                                onTap: () {
                                  setState(() => selectedIndex = 2);
                                  userData.fitnessGoal = 'Keep Fit';
                                  userData.currentWeight = userData.weight;
                                  userData.targetWeight = userData.weight;
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => FocusAreaScreen(
                                        userData: userData,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GoalCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? tag;
  final IconData? icon;
  final String imagePath;
  final bool selected;
  final VoidCallback onTap;
  final double height;

  const GoalCard({
    super.key,
    required this.title,
    required this.imagePath,
    required this.selected,
    required this.onTap,
    this.height = 240,
    this.subtitle,
    this.tag,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        height: height,
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF3A1A06),
                    Color(0xFF1F0E04),
                  ],
                )
              : null,
          color: selected ? null : const Color(0xFF141419),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected
                ? Colors.orange.shade400
                : Colors.white.withValues(alpha: 0.11),
            width: selected ? 1.8 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: selected
                  ? Colors.orange.shade700.withValues(alpha: 0.30)
                  : Colors.black.withValues(alpha: 0.35),
              blurRadius: selected ? 18 : 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(21),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    if (tag != null)
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? Colors.orange.withValues(alpha: 0.22)
                                : Colors.white.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            tag!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                              color: selected
                                  ? Colors.orange.shade300
                                  : Colors.white60,
                            ),
                          ),
                        ),
                      )
                    else
                      const Spacer(),
                    const SizedBox(width: 4),
                    Icon(
                      selected
                          ? Icons.check_circle_rounded
                          : (icon ?? Icons.circle_outlined),
                      size: 16,
                      color: selected ? Colors.orange.shade400 : Colors.white38,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: Image.asset(
                    imagePath,
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomCenter,
                    filterQuality: FilterQuality.high,
                    errorBuilder: (_, __, ___) => Center(
                      child: Icon(
                        icon ?? Icons.fitness_center_rounded,
                        size: 42,
                        color: selected
                            ? Colors.orange.shade400
                            : Colors.white38,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: (height * 0.062).clamp(13.5, 16.0),
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.orange.shade300 : Colors.white,
                    ),
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: Colors.white60,
                      height: 1.2,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
enum GoalType { loss, gain, keepFit }


class TargetWeightScreen extends StatefulWidget {
  final UserFitnessData userData;

  const TargetWeightScreen({
    super.key,
    required this.userData,
  });

  @override
  State<TargetWeightScreen> createState() => _TargetWeightScreenState();
}

class _TargetWeightScreenState extends State<TargetWeightScreen> {
  final Color orangeLight = Colors.orange.shade400;
  final Color orangeDark = Colors.orange.shade800;

  final double minWeight = 20;
  final double maxWeight = 120;
  final double tickWidth = 22;

  late double currentWeight;
  late double targetWeight;
  late double heightCm;

  bool _syncingCurrentScale = false;
  bool _syncingTargetScale = false;

  double get currentBmi {
    final h = heightCm / 100;
    return currentWeight / (h * h);
  }

  double get targetBmi {
    final h = heightCm / 100;
    return targetWeight / (h * h);
  }

  double get _targetMinWeight =>
      widget.userData.fitnessGoal == 'Muscle Build' ? currentWeight : minWeight;

  double get _targetMaxWeight =>
      widget.userData.fitnessGoal == 'Weight Loss' ? currentWeight : maxWeight;

  String bmiLabel(double bmi) {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25) return 'Normal';
    if (bmi < 30) return 'Overweight';
    return 'Obese';
  }

  Color bmiColor(double bmi) {
    if (bmi < 18.5) return Colors.orange.shade300;
    if (bmi < 25) return const Color(0xFF34D399);
    if (bmi < 30) return Colors.orangeAccent;
    return Colors.redAccent;
  }

  final ScrollController _currentController = ScrollController();
  final ScrollController _targetController = ScrollController();

  @override
  void initState() {
    super.initState();

    currentWeight = widget.userData.weight.clamp(minWeight, maxWeight).roundToDouble();
    targetWeight = widget.userData.weight.clamp(minWeight, maxWeight).roundToDouble();
    heightCm = widget.userData.height;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _jumpScale(_currentController, currentWeight);
      _jumpScale(_targetController, targetWeight);
    });

    _currentController.addListener(() {
      if (_syncingCurrentScale) return;
      final index = (_currentController.offset / tickWidth).round();
      final value = (minWeight + index).clamp(minWeight, maxWeight);
      if (value != currentWeight) {
        _applyCurrentWeight(value, syncCurrentRuler: false);
      }
    });

    _targetController.addListener(() {
      if (_syncingTargetScale) return;
      final index = (_targetController.offset / tickWidth).round();
      final value = (minWeight + index).clamp(minWeight, maxWeight);
      if (widget.userData.fitnessGoal == 'Weight Loss' && value > currentWeight) {
        return;
      }
      if (widget.userData.fitnessGoal == 'Muscle Build' && value < currentWeight) {
        return;
      }
      if (value != targetWeight) {
        setState(() => targetWeight = value);
      }
    });
  }

  @override
  void dispose() {
    _currentController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  void _jumpScale(ScrollController controller, double weight) {
    if (!controller.hasClients) return;
    final offset =
        ((weight - minWeight) * tickWidth).clamp(0.0, controller.position.maxScrollExtent);
    controller.jumpTo(offset);
  }

  void _applyCurrentWeight(double next, {bool syncCurrentRuler = true}) {
    final safeCurrent = next.clamp(minWeight, maxWeight).roundToDouble();
    double safeTarget = targetWeight;
    if (widget.userData.fitnessGoal == 'Weight Loss' && safeTarget > safeCurrent) {
      safeTarget = safeCurrent;
    } else if (widget.userData.fitnessGoal == 'Muscle Build' &&
        safeTarget < safeCurrent) {
      safeTarget = safeCurrent;
    }

    setState(() {
      currentWeight = safeCurrent;
      targetWeight = safeTarget;
    });

    if (syncCurrentRuler) {
      _syncingCurrentScale = true;
      _jumpScale(_currentController, safeCurrent);
      _syncingCurrentScale = false;
    }
    _syncingTargetScale = true;
    _jumpScale(_targetController, safeTarget);
    _syncingTargetScale = false;
  }

  void _applyTargetWeight(double next) {
    final safeTarget = next.clamp(_targetMinWeight, _targetMaxWeight).roundToDouble();
    setState(() => targetWeight = safeTarget);
    _syncingTargetScale = true;
    _jumpScale(_targetController, safeTarget);
    _syncingTargetScale = false;
  }

  double get weightDiff => targetWeight - currentWeight;
  bool get isWeightLoss => weightDiff < 0;
  bool get isWeightGain => weightDiff > 0;

  String get insightTitle {
    if (weightDiff == 0) return 'Maintaining your weight';
    if (isWeightLoss) return 'Healthy weight loss goal';
    return 'Lean muscle gain goal';
  }

  String get insightMessage {
    if (weightDiff == 0) return 'Staying steady helps lock in strength and consistency.';
    if (isWeightLoss) {
      return 'You are aiming to lose ${weightDiff.abs().round()} kg safely.';
    }
    return 'You are aiming to gain ${weightDiff.round()} kg gradually.';
  }

  Widget buildScale(ScrollController controller, double selectedValue) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final halfWidth = constraints.maxWidth / 2;
        return Container(
          height: 76,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              alignment: Alignment.center,
              children: [
                ListView.builder(
                  controller: controller,
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: (maxWeight - minWeight + 1).toInt(),
                  padding: EdgeInsets.symmetric(
                    horizontal: (halfWidth - tickWidth / 2).clamp(0.0, 600.0),
                  ),
                  itemBuilder: (context, index) {
                    final value = minWeight + index;
                    final isSelected = value.round() == selectedValue.round();
                    final isMajor = value % 10 == 0;

                    return SizedBox(
                      width: tickWidth,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (isMajor)
                            Text(
                              value.toInt().toString(),
                              maxLines: 1,
                              softWrap: false,
                              style: GoogleFonts.poppins(
                                fontSize: 11.5,
                                fontWeight:
                                    isSelected ? FontWeight.w700 : FontWeight.w500,
                                color: isSelected ? orangeLight : Colors.white54,
                              ),
                            ),
                          const SizedBox(height: 6),
                          Container(
                            height: isMajor ? 28 : 16,
                            width: isSelected ? 3.5 : 2,
                            decoration: BoxDecoration(
                              gradient: isSelected
                                  ? LinearGradient(colors: [orangeLight, orangeDark])
                                  : null,
                              color: isSelected ? null : Colors.white38,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(height: 6),
                        ],
                      ),
                    );
                  },
                ),
                Positioned(
                  bottom: 2,
                  child: Container(
                    height: 54,
                    width: 3.5,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [orangeLight, orangeDark]),
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [
                        BoxShadow(
                          color: orangeLight.withValues(alpha: 0.45),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildWeightControlCard({
    required String label,
    required String badge,
    required double value,
    required double min,
    required double max,
    required Key inputKey,
    required ScrollController scaleController,
    required ValueChanged<double> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF141419),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.11)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badge,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.orange.shade300,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          OnboardingValueStepper(
            value: value,
            min: min,
            max: max,
            step: 1,
            unit: 'kg',
            semanticsPrefix: label,
            inputKey: inputKey,
            onChanged: onChanged,
          ),
          const SizedBox(height: 12),
          buildScale(scaleController, value),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;

    return Scaffold(
      backgroundColor: Colors.black,
      body: _ZainQuestionnaireBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _ZainQuestionnaireHeader(currentStep: 2),
                      const SizedBox(height: 20),
                      Text(
                        widget.userData.fitnessGoal == 'Weight Loss'
                            ? 'Set your weight loss goal'
                            : 'Set your muscle gain goal',
                        style: GoogleFonts.poppins(
                          fontSize: (screenWidth * 0.062).clamp(20.0, 25.0),
                          fontWeight: FontWeight.w700,
                          color: orangeLight,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Slide the ruler, use − / +, or tap the number to type directly.',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 18),
                      _buildWeightControlCard(
                        label: 'Current Weight',
                        badge: 'Baseline',
                        value: currentWeight,
                        min: minWeight,
                        max: maxWeight,
                        inputKey:
                            const ValueKey<String>('target_current_weight_input'),
                        scaleController: _currentController,
                        onChanged: (val) => _applyCurrentWeight(val),
                      ),
                      const SizedBox(height: 14),
                      _buildWeightControlCard(
                        label: 'Target Weight',
                        badge: weightDiff == 0
                            ? 'Maintain'
                            : '${weightDiff > 0 ? '+' : ''}${weightDiff.round()} kg',
                        value: targetWeight,
                        min: _targetMinWeight,
                        max: _targetMaxWeight,
                        inputKey:
                            const ValueKey<String>('target_goal_weight_input'),
                        scaleController: _targetController,
                        onChanged: _applyTargetWeight,
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: const Color(0xFF141419),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: orangeLight.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.analytics_outlined,
                                  color: orangeLight,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    insightTitle,
                                    style: GoogleFonts.poppins(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              insightMessage,
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                color: Colors.white70,
                              ),
                            ),
                            Divider(
                              height: 22,
                              color: Colors.white.withValues(alpha: 0.10),
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Current BMI',
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          color: Colors.white60,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Row(
                                        children: [
                                          Text(
                                            currentBmi.toStringAsFixed(1),
                                            style: GoogleFonts.poppins(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w700,
                                              color: bmiColor(currentBmi),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Flexible(
                                            child: Text(
                                              bmiLabel(currentBmi),
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.poppins(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w600,
                                                color: bmiColor(currentBmi),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        'Target BMI',
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          color: Colors.white60,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          Text(
                                            targetBmi.toStringAsFixed(1),
                                            style: GoogleFonts.poppins(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w700,
                                              color: bmiColor(targetBmi),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Flexible(
                                            child: Text(
                                              bmiLabel(targetBmi),
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.poppins(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w600,
                                                color: bmiColor(targetBmi),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                child: LiquidGlassPlanButton(
                  label: 'CONTINUE',
                  useZenDots: false,
                  onPressed: () async {
                    FocusManager.instance.primaryFocus?.unfocus();
                    try {
                      widget.userData.currentWeight = currentWeight;
                      widget.userData.targetWeight = targetWeight;

                      final supabase = Supabase.instance.client;
                      final userId = supabase.auth.currentUser?.id;

                      if (userId != null) {
                        await supabase
                            .schema('setmefit')
                            .from('profiles')
                            .update({
                          'weight': currentWeight,
                          'bmi': currentBmi.toStringAsFixed(1),
                        }).eq('id', userId);
                      }

                      if (context.mounted) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => WeightPredictionScreen(
                              userData: widget.userData,
                            ),
                          ),
                        );
                      }
                    } catch (e) {
                      debugPrint('Supabase Update Error: $e');
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Cloud sync failed, but proceeding with your plan...',
                            ),
                            backgroundColor: Colors.orange,
                          ),
                        );
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => WeightPredictionScreen(
                              userData: widget.userData,
                            ),
                          ),
                        );
                      }
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

///---------2---------------
class FocusAreaScreen extends StatefulWidget {
  final UserFitnessData userData;
  const FocusAreaScreen({super.key, required this.userData});

  @override
  State<FocusAreaScreen> createState() => _FocusAreaScreenState();
}

class _FocusAreaScreenState extends State<FocusAreaScreen> {
  // Use the gender passed from the previous screens/Supabase
  late String gender;

  final Color orangeLight = Colors.orange.shade400;
  final Color orangeDark = Colors.orange.shade800;
  final Color grey = Colors.grey.shade400;

  Set<int> selectedFocusIndexes = {};

  final List<String> focusAreas = [
    "Arms",
    "Abs",
    "Butt",
    "Legs",
    "Full Body",
  ];

  @override
  void initState() {
    super.initState();
    // Initialize gender from the userData object
    gender = widget.userData.gender.toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final bool isMale = gender == 'male';

    Widget buildModelAsset(String assetPath, {bool showFallback = false}) {
      return Image.asset(
        assetPath,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => showFallback
            ? const Icon(
                Icons.accessibility_new_rounded,
                size: 72,
                color: Colors.white24,
              )
            : const SizedBox.shrink(),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: _ZainQuestionnaireBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              const _ZainQuestionnaireHeader(currentStep: 3),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          const TextSpan(text: 'Which areas do you want to '),
                          TextSpan(
                            text: 'focus on?',
                            style: TextStyle(color: orangeLight),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: (screenWidth * 0.060).clamp(20.0, 24.0),
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Select one or more target zones to tailor your training.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 6,
                        child: ListView.builder(
                          itemCount: focusAreas.length,
                          itemBuilder: (context, index) {
                            final bool selected =
                                selectedFocusIndexes.contains(index);
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  if (index == 4) {
                                    if (selectedFocusIndexes.contains(0) &&
                                        selectedFocusIndexes.contains(1) &&
                                        selectedFocusIndexes.contains(2) &&
                                        selectedFocusIndexes.contains(3)) {
                                      selectedFocusIndexes.clear();
                                    } else {
                                      selectedFocusIndexes = {0, 1, 2, 3, 4};
                                    }
                                  } else {
                                    if (selectedFocusIndexes.contains(index)) {
                                      selectedFocusIndexes.remove(index);
                                      selectedFocusIndexes.remove(4);
                                    } else {
                                      selectedFocusIndexes.add(index);
                                      if (selectedFocusIndexes.contains(0) &&
                                          selectedFocusIndexes.contains(1) &&
                                          selectedFocusIndexes.contains(2) &&
                                          selectedFocusIndexes.contains(3)) {
                                        selectedFocusIndexes.add(4);
                                      }
                                    }
                                  }
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  gradient: selected
                                      ? const LinearGradient(
                                          colors: [
                                            Color(0xFF3A1A06),
                                            Color(0xFF1F0E04),
                                          ],
                                        )
                                      : null,
                                  color:
                                      selected ? null : const Color(0xFF141419),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: selected
                                        ? orangeLight
                                        : Colors.white.withValues(alpha: 0.12),
                                    width: selected ? 1.6 : 1.0,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        focusAreas[index],
                                        style: GoogleFonts.poppins(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w600,
                                          color: selected
                                              ? Colors.orange.shade300
                                              : Colors.white,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      selected
                                          ? Icons.check_circle_rounded
                                          : Icons.circle_outlined,
                                      size: 18,
                                      color:
                                          selected ? orangeLight : Colors.white30,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 5,
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF141419),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.10),
                            ),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              buildModelAsset(
                                isMale
                                    ? 'assets/model1boys.png'
                                    : 'assets/model1girls.png',
                                showFallback: true,
                              ),
                              if (selectedFocusIndexes.contains(0))
                                buildModelAsset(
                                  isMale
                                      ? 'assets/armsboys.png'
                                      : 'assets/armsgirls.png',
                                ),
                              if (selectedFocusIndexes.contains(1))
                                buildModelAsset(
                                  isMale
                                      ? 'assets/bellyboys.png'
                                      : 'assets/bellygirls.png',
                                ),
                              if (selectedFocusIndexes.contains(2))
                                buildModelAsset(
                                  isMale
                                      ? 'assets/buttboys.png'
                                      : 'assets/buttgirls.png',
                                ),
                              if (selectedFocusIndexes.contains(3))
                                buildModelAsset(
                                  isMale
                                      ? 'assets/legsboys.png'
                                      : 'assets/legsgirls.png',
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
                child: LiquidGlassPlanButton(
                  label: 'CONTINUE',
                  useZenDots: false,
                  onPressed: selectedFocusIndexes.isEmpty
                      ? null
                      : () {
                          widget.userData.focusAreas = selectedFocusIndexes;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TargetBodyTypeWidget(
                                userData: widget.userData,
                              ),
                            ),
                          );
                        },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TargetBodyTypeWidget extends StatefulWidget {
  // ✅ Change this to accept the full data object
  final UserFitnessData userData;

  const TargetBodyTypeWidget({
    super.key,
    required this.userData,
  });

  @override
  State<TargetBodyTypeWidget> createState() => _TargetBodyTypeWidgetState();
}

class _TargetBodyTypeWidgetState extends State<TargetBodyTypeWidget> {
  late final String gender = widget.userData.gender.toLowerCase();

  double _targetBodyFatPct = 20.0;

  int get bodyIndex {
    if (_targetBodyFatPct <= 13) return 0;
    if (_targetBodyFatPct <= 17) return 1;
    if (_targetBodyFatPct <= 25) return 2;
    if (_targetBodyFatPct <= 30) return 3;
    return 4;
  }

  String get bodyTypeTitle {
    switch (bodyIndex) {
      case 0:
        return 'Athletic & Lean';
      case 1:
        return 'Fit & Toned';
      case 2:
        return 'Balanced Body';
      case 3:
        return 'Fat Loss Focus';
      case 4:
        return 'Long-Term Wellness';
      default:
        return '';
    }
  }

  String get bodyTypeDesc {
    switch (bodyIndex) {
      case 0:
        return 'Very low body fat. Focus on muscle tone, strength, and athletic conditioning.';
      case 1:
        return 'A healthy and fit range. Maintain consistency and sharpen muscle definition.';
      case 2:
        return 'A balanced body type. A mix of cardio and resistance training works best here.';
      case 3:
        return 'Focus on steady fat reduction with structured workouts and mindful nutrition.';
      case 4:
        return 'Start steady, build sustainable daily habits, and focus on long-term health.';
      default:
        return '';
    }
  }

  double? get _estimatedCurrentBodyFat {
    final w = widget.userData.currentWeight ?? widget.userData.weight;
    final h = widget.userData.height;
    final a = widget.userData.age;
    if (w <= 0 || h <= 0 || a <= 0) return null;
    final int genderValue = gender == 'male' ? 1 : 0;
    final double bmi = w / pow(h / 100, 2);
    final double bmiSq = bmi * bmi;
    final double bodyFat = -44.988 +
        (0.503 * a) +
        (10.689 * genderValue) +
        (3.172 * bmi) -
        (0.026 * bmiSq) +
        (0.181 * bmi * genderValue) -
        (0.02 * bmi * a) -
        (0.005 * bmiSq * genderValue) +
        (0.00021 * bmiSq * a);
    return bodyFat.clamp(3.0, 50.0);
  }

  final List<String> bodyFatLabels = [
    '10–13%',
    '14–17%',
    '18–22%',
    '26–30%',
    '30–35%',
  ];

  final List<double> _tierDefaults = [12, 16, 20, 28, 33];

  List<String> get bodyImages => [
        gender == 'male'
            ? 'assets/body_10_13_boys.png'
            : 'assets/body_10_13_girls.png',
        gender == 'male'
            ? 'assets/body_14_17_boys.png'
            : 'assets/body_14_17_girls.png',
        gender == 'male'
            ? 'assets/body_18_22_boys.png'
            : 'assets/body_18_22_girls.png',
        gender == 'male'
            ? 'assets/body_26_30_boys.png'
            : 'assets/body_26_30_girls.png',
        gender == 'male'
            ? 'assets/body_30_35_boys.png'
            : 'assets/body_30_35_girls.png',
      ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final currentEst = _estimatedCurrentBodyFat;

    return Scaffold(
      backgroundColor: Colors.black,
      body: _ZainQuestionnaireBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _ZainQuestionnaireHeader(currentStep: 4),
                      const SizedBox(height: 20),
                      Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(text: 'Your target '),
                            TextSpan(
                              text: 'body fat %',
                              style: TextStyle(color: Colors.orange.shade400),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: (screenWidth * 0.062).clamp(20.0, 24.0),
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Select a tier or fine-tune with − / + and direct input.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        height: 220,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF141419),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: Colors.orange.shade400.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Image.asset(
                          bodyImages[bodyIndex],
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Center(
                            child: Icon(
                              Icons.accessibility_new_rounded,
                              size: 72,
                              color: Colors.orange.shade400,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF141419),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.11),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Target Body Fat',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '${_targetBodyFatPct.round()}% (${bodyFatLabels[bodyIndex]})',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.orange.shade300,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            OnboardingValueStepper(
                              value: _targetBodyFatPct,
                              min: 10,
                              max: 35,
                              step: 1,
                              unit: '%',
                              semanticsPrefix: 'target body fat',
                              inputKey:
                                  const ValueKey<String>('target_body_fat_input'),
                              onChanged: (next) {
                                setState(() => _targetBodyFatPct = next);
                              },
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 8,
                              runSpacing: 8,
                              children:
                                  List.generate(bodyFatLabels.length, (idx) {
                                final isSelected = bodyIndex == idx;
                                return ChoiceChip(
                                  label: Text(bodyFatLabels[idx]),
                                  selected: isSelected,
                                  showCheckmark: false,
                                  selectedColor:
                                      Colors.orange.withValues(alpha: 0.25),
                                  backgroundColor: const Color(0xFF1D1D24),
                                  side: BorderSide(
                                    color: isSelected
                                        ? Colors.orange.shade400
                                        : Colors.white.withValues(alpha: 0.12),
                                  ),
                                  labelStyle: GoogleFonts.poppins(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected
                                        ? Colors.orange.shade300
                                        : Colors.white70,
                                  ),
                                  onSelected: (_) {
                                    setState(
                                      () => _targetBodyFatPct = _tierDefaults[idx],
                                    );
                                  },
                                );
                              }),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: const Color(0xFF141419),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.10),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    bodyTypeTitle,
                                    style: GoogleFonts.poppins(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.orange.shade300,
                                    ),
                                  ),
                                ),
                                if (currentEst != null)
                                  Text(
                                    'Est. now: ${currentEst.toStringAsFixed(1)}%',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white60,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              bodyTypeDesc,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: Colors.white70,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                child: LiquidGlassPlanButton(
                  label: 'CONTINUE',
                  useZenDots: false,
                  onPressed: () {
                    FocusManager.instance.primaryFocus?.unfocus();
                    widget.userData.bodyFat = '${_targetBodyFatPct.round()}%';
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PlanSetupScreen(
                          userData: widget.userData,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
class ActivityLevelScreen extends StatefulWidget {
  final UserFitnessData userData;
  const ActivityLevelScreen({super.key, required this.userData});

  @override
  State<ActivityLevelScreen> createState() => _ActivityLevelScreenState();
}

class _ActivityLevelScreenState extends State<ActivityLevelScreen> {
  // Use the gender from our data object to pick the right background
  late String gender;
  int activityIndex = 1;

  final List<String> activityLevels = [
    "Beginner",
    "Lightly Active",
    "Moderately Active",
    "Very Active",
  ];

  final List<String> activityDesc = [
    "rarely exercise or just starting out",
    "work out 1–2 days a week",
    "work out 3–4 days a week",
    "work out 5+ days a week",
  ];

  @override
  void initState() {
    super.initState();
    // Initialize gender from the userData object (originally from Supabase)
    gender = widget.userData.gender.toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    final orangeLight = Colors.orange.shade400;
    final orangeDark = Colors.orange.shade800;

    return Scaffold(
      backgroundColor: const Color(0xFF343434),
      body: Stack(
        children: [
          // 🔹 DYNAMIC BACKGROUND IMAGE (Boys or Girls)
          Positioned.fill(
            child: Image.asset(
              "assets/bg_activitygirls.png",
              fit: BoxFit.cover,
            ),
          ),

          // 🔹 DARK OVERLAY
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.55),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 12),

                // ===== HEADER + PROGRESS =====
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back_ios, size: 18, color: Colors.white),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 28, height: 28,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [orangeLight, orangeDark]),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "SetMe FiT",
                            style: GoogleFonts.poppins(
                              fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Progress bar (STEP 4)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (i) {
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            width: i == 3 ? 26 : 18,
                            height: 4,
                            decoration: BoxDecoration(
                              gradient: i <= 3 ? LinearGradient(colors: [orangeLight, orangeDark]) : null,
                              color: i <= 3 ? null : Colors.grey.shade600,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // ===== TITLE =====
                ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [orangeLight, orangeDark],
                  ).createShader(bounds),
                  child: Text(
                    "How active do you want to be?",
                    style: GoogleFonts.poppins(
                      fontSize: 26, fontWeight: FontWeight.w700, color: Colors.white,
                    ),
                  ),
                ),

                const SizedBox(height: 6),
                Text(
                  "This helps us personalize your workout intensity",
                  style: GoogleFonts.poppins(fontSize: 14, color: Colors.white70),
                ),

                const SizedBox(height: 32),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ListView.builder(
                      itemCount: activityLevels.length,
                      itemBuilder: (context, index) {
                        final bool selected = activityIndex == index;
                        return GestureDetector(
                          onTap: () => setState(() => activityIndex = index),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                            decoration: BoxDecoration(
                              gradient: selected ? LinearGradient(colors: [orangeLight, orangeDark]) : null,
                              color: selected ? null : const Color(0xFFFAF3E1),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: selected ? orangeDark.withOpacity(0.45) : Colors.black.withOpacity(0.08),
                                  blurRadius: 16, offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  activityLevels[index],
                                  style: GoogleFonts.poppins(
                                    fontSize: 18, fontWeight: FontWeight.w600,
                                    color: selected ? Colors.white : Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  activityDesc[index],
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: selected ? Colors.white.withOpacity(0.8) : Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // ===== CONTINUE =====
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    height: 56,
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () {
                        // ✅ STORE SELECTION IN TEMPORARY OBJECT
                        widget.userData.activityIndex = activityDesc[activityIndex];

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => WorkoutPlaceScreen(userData: widget.userData),
                          ),
                        );
                      },
                      child: ShaderMask(
                        shaderCallback: (bounds) => LinearGradient(
                          colors: [orangeLight, orangeDark],
                        ).createShader(bounds),
                        child: Text(
                          "CONTINUE",
                          style: GoogleFonts.poppins(
                            fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class WorkoutPlaceScreen extends StatefulWidget {
  final UserFitnessData userData;

  const WorkoutPlaceScreen({
    super.key,
    required this.userData,
  });

  @override
  State<WorkoutPlaceScreen> createState() => _WorkoutPlaceScreenState();
}

class _WorkoutPlaceScreenState extends State<WorkoutPlaceScreen> {
  int selectedPlace = -1; // 0 = Home, 1 = Gym, 2 = Both
  late String gender;

  @override
  void initState() {
    super.initState();
    // Initialize gender from the carry-over data object (default to female if null)
    gender = widget.userData.gender.toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    final orangeLight = Colors.orange.shade400;
    final orangeDark = Colors.orange.shade800;

    return Scaffold(
      body: Stack(
        children: [
          // ===== DYNAMIC BACKGROUND IMAGE BASED ON GENDER =====
          Positioned.fill(
            child: Image.asset(
              "assets/bg_workout_placegirls.png",
              fit: BoxFit.cover,
            ),
          ),

          // ===== DARK OVERLAY =====
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.55),
            ),
          ),

          // ===== MAIN UI =====
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 12),

                // ===== HEADER + PROGRESS (STEP 5) =====
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back_ios, size: 18, color: Colors.white),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [orangeLight, orangeDark]),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "SetMe FiT",
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Progress bar (Final Step highlight)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (i) {
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            width: i == 4 ? 26 : 18,
                            height: 4,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [orangeLight, orangeDark]),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // ===== TITLE =====
                ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [orangeLight, orangeDark],
                  ).createShader(bounds),
                  child: Text(
                    "Where do you work out?",
                    style: GoogleFonts.poppins(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),

                const SizedBox(height: 8),
                Text(
                  "Choose your primary workout place",
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),

                const SizedBox(height: 40),

                // ===== OPTIONS =====
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _placeCard(
                              title: "Home",
                              icon: Icons.home_rounded,
                              isSelected: selectedPlace == 0,
                              onTap: () => setState(() => selectedPlace = 0),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _placeCard(
                              title: "Gym",
                              icon: Icons.fitness_center_rounded,
                              isSelected: selectedPlace == 1,
                              onTap: () => setState(() => selectedPlace = 1),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.45,
                        child: _placeCard(
                          title: "Both",
                          icon: Icons.all_inclusive_rounded,
                          isSelected: selectedPlace == 2,
                          onTap: () => setState(() => selectedPlace = 2),
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // ===== CONTINUE =====
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    height: 56,
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: selectedPlace == -1
                          ? null
                          : () {
                        // ✅ Save selection to the shared object
                        widget.userData.workoutPlace = selectedPlace;

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => InjuryScreen(userData: widget.userData),
                          ),
                        );
                      },
                      child: ShaderMask(
                        shaderCallback: (bounds) => LinearGradient(
                          colors: [orangeLight, orangeDark],
                        ).createShader(bounds),
                        child: Text(
                          "CONTINUE",
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===== HELPER CARD WIDGET (Fixed: Now inside the State class) =====
  Widget _placeCard({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: isSelected ? 1.05 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          height: 160, // Adjusted height for better fit
          decoration: BoxDecoration(
            gradient: isSelected
                ? LinearGradient(colors: [Colors.orange.shade400, Colors.orange.shade800])
                : null,
            color: isSelected ? null : const Color(0xFFFAF3E1),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: isSelected ? Colors.orange.shade800.withOpacity(0.4) : Colors.black.withOpacity(0.08),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 42,
                color: isSelected ? Colors.white : Colors.black,
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : Colors.black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

//------6-----

class InjuryScreen extends StatefulWidget {
  final UserFitnessData userData;

  const InjuryScreen({
    super.key,
    required this.userData,
  }); // Added missing parenthesis and semicolon

  @override
  State<InjuryScreen> createState() => _InjuryScreenState();
}

class _InjuryScreenState extends State<InjuryScreen> {
  late String gender; // Use dynamic gender from model
  Set<int> selectedInjuries = {};

  @override
  void initState() {
    super.initState();
    // Fetch gender from the carry-over data object
    gender = widget.userData.gender.toLowerCase();
  }

  final Color orangeLight = Colors.orange.shade400;
  final Color orangeDark = Colors.orange.shade800;

  List<Map<String, String>> get injuries {
    String suffix = gender == "male" ? "boys" : "girls";

    return [
      {"title": "No Injuries", "image": "assets/injury_none_$suffix.png"},
      {"title": "Shoulder", "image": "assets/injury_shoulder_$suffix.png"},
      {"title": "Back", "image": "assets/injury_back_$suffix.png"},
      {"title": "Waist", "image": "assets/injury_waist_$suffix.png"},
      {"title": "Wrist", "image": "assets/injury_wrist_$suffix.png"},
      {"title": "Knee", "image": "assets/injury_knee_$suffix.png"},
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF343434),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),

            // ===== HEADER + PROGRESS (STEP 6) =====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios, size: 18, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 28, height: 28,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [orangeLight, orangeDark]),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "SetMe FiT",
                        style: GoogleFonts.poppins(
                          fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Progress bar (Finalizing Step 6)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(6, (i) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        width: i == 5 ? 26 : 18,
                        height: 4,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [orangeLight, orangeDark]),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ===== TITLE =====
            ShaderMask(
              shaderCallback: (bounds) => LinearGradient(
                colors: [orangeLight, orangeDark],
              ).createShader(bounds),
              child: Text(
                "Have you suffered any\ninjuries recently?",
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 23, fontWeight: FontWeight.w700, color: Colors.white,
                ),
              ),
            ),

            const SizedBox(height: 8),
            Text(
              "Select all that apply",
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.white70),
            ),

            const SizedBox(height: 32),

            // ===== 3x2 GRID =====
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: GridView.builder(
                  itemCount: injuries.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.1,
                  ),
                  itemBuilder: (context, index) {
                    final bool selected = selectedInjuries.contains(index);

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (index == 0) {
                            selectedInjuries = {0}; // Selecting "None" clears others
                          } else {
                            selectedInjuries.remove(0); // Selecting an injury clears "None"
                            if (selected) {
                              selectedInjuries.remove(index);
                            } else {
                              selectedInjuries.add(index);
                            }
                          }
                          // If everything is deselected, default back to nothing
                        });
                      },
                      child: AnimatedScale(
                        scale: selected ? 1.05 : 1.0,
                        duration: const Duration(milliseconds: 200),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: selected
                                ? LinearGradient(colors: [orangeLight, orangeDark])
                                : null,
                            color: selected ? null : const Color(0xFFFAF3E1),
                            borderRadius: BorderRadius.circular(26),
                            boxShadow: [
                              BoxShadow(
                                color: selected ? orangeDark.withOpacity(0.4) : Colors.black12,
                                blurRadius: 15, offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              // TITLE
                              Positioned(
                                top: 16, left: 16, right: 10,
                                child: Text(
                                  injuries[index]["title"]!,
                                  style: GoogleFonts.poppins(
                                    fontSize: 15, fontWeight: FontWeight.w600,
                                    color: selected ? Colors.white : Colors.black,
                                  ),
                                ),
                              ),
                              // IMAGE
                              Positioned(
                                bottom: -10, right: -5,
                                child: SizedBox(
                                  height: 130,
                                  child: Image.asset(
                                    injuries[index]["image"]!,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // ===== CONTINUE =====
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                height: 56,
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: selectedInjuries.isEmpty ? null : () {
                    // ✅ 1. Store the final answers
                    widget.userData.selectedInjuries = selectedInjuries;

                    // ✅ 2. Navigate to the results/planning screen
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PlanFinalizationScreen(
                          userData: widget.userData,
                        ),
                      ),
                    );
                  },
                  child: Text(
                    "CONTINUE",
                    style: GoogleFonts.poppins(
                      fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WeightPredictionScreen extends StatefulWidget {
  final UserFitnessData userData; // Changed to accept our data object

  const WeightPredictionScreen({
    super.key,
    required this.userData,
  });

  @override
  State<WeightPredictionScreen> createState() =>
      _WeightPredictionScreenState();
}

class _WeightPredictionScreenState extends State<WeightPredictionScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Calculate target date based on weeks entered in weight screen
  int get _weeks => widget.userData.weeksToTarget ?? 12;

  String get targetDateText {
    final date = DateTime.now().add(Duration(days: _weeks * 7));
    return '${_month(date.month)} ${date.day}';
  }

  String _month(int m) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[m - 1];
  }

  double get heightCm => widget.userData.height;

  double get _startWeight => widget.userData.currentWeight ?? widget.userData.weight;
  double get _targetWeight => widget.userData.targetWeight ?? _startWeight;

  double get currentBmi {
    final h = heightCm / 100;
    return _startWeight / (h * h);
  }

  double get targetBmi {
    final h = heightCm / 100;
    return _targetWeight / (h * h);
  }

  String get _weeklyChangeText {
    final diff = _targetWeight - _startWeight;
    if (diff.abs() < 0.05) return '0.0 kg/wk';
    final perWeek = diff / (_weeks > 0 ? _weeks : 12);
    final sign = perWeek > 0 ? '+' : '';
    return '$sign${perWeek.toStringAsFixed(2)} kg/wk';
  }

  @override
  Widget build(BuildContext context) {
    final orangeLight = Colors.orange.shade400;
    final orangeDark = Colors.orange.shade800;
    final screenWidth = MediaQuery.sizeOf(context).width;

    return Scaffold(
      backgroundColor: Colors.black,
      body: _ZainQuestionnaireBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _ZainQuestionnaireHeader(currentStep: 2),
                      const SizedBox(height: 20),
                      Text(
                        "We predict that you'll reach",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 6),
                      RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: GoogleFonts.poppins(
                            fontSize: (screenWidth * 0.068).clamp(22.0, 28.0),
                            fontWeight: FontWeight.w700,
                          ),
                          children: [
                            TextSpan(
                              text: '${_targetWeight.round()} kg ',
                              style: TextStyle(color: orangeLight),
                            ),
                            TextSpan(
                              text: 'on $targetDateText',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF141419),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.11),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Weight Trajectory',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '$_weeks weeks',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.orange.shade300,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            LayoutBuilder(
                              builder: (context, constraints) {
                                return SizedBox(
                                  height: 210,
                                  width: constraints.maxWidth,
                                  child: AnimatedBuilder(
                                    animation: _controller,
                                    builder: (context, _) {
                                      return CustomPaint(
                                        size: Size(constraints.maxWidth, 210),
                                        painter: AnimatedWeightCurvePainter(
                                          progress: _controller.value,
                                          lightColor: orangeLight,
                                          darkColor: orangeDark,
                                          targetDateText: targetDateText,
                                          startWeightLabel:
                                              '${_startWeight.round()} kg',
                                          targetWeightLabel:
                                              '${_targetWeight.round()} kg',
                                          isGain: _targetWeight > _startWeight,
                                        ),
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _predictionStatTile(
                              title: 'Weekly Pace',
                              value: _weeklyChangeText,
                              color: orangeLight,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _predictionStatTile(
                              title: 'Target Date',
                              value: targetDateText,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: const Color(0xFF141419),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.10),
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _bmiValue(
                                    title: 'Current BMI',
                                    value: currentBmi,
                                    color: Colors.white,
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 36,
                                  color: Colors.white.withValues(alpha: 0.10),
                                ),
                                Expanded(
                                  child: _bmiValue(
                                    title: 'Target BMI',
                                    value: targetBmi,
                                    color: orangeLight,
                                  ),
                                ),
                              ],
                            ),
                            Divider(
                              height: 22,
                              color: Colors.white.withValues(alpha: 0.10),
                            ),
                            Text(
                              'Excellent!',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'We’ve mapped a realistic milestone schedule for your body.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                child: LiquidGlassPlanButton(
                  label: 'CONTINUE',
                  useZenDots: false,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            FocusAreaScreen(userData: widget.userData),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _predictionStatTile({
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF141419),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(fontSize: 12, color: Colors.white60),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bmiValue({
    required String title,
    required double value,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(fontSize: 12, color: Colors.white60),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value.toStringAsFixed(1),
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class AnimatedWeightCurvePainter extends CustomPainter {
  final double progress;
  final Color lightColor;
  final Color darkColor;
  final String targetDateText;
  final String startWeightLabel;
  final String targetWeightLabel;
  final bool isGain;

  AnimatedWeightCurvePainter({
    required this.progress,
    required this.lightColor,
    required this.darkColor,
    required this.targetDateText,
    this.startWeightLabel = '',
    this.targetWeightLabel = '',
    this.isGain = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const double padLeft = 34.0;
    const double padRight = 38.0;
    const double padTop = 44.0;
    const double padBottom = 34.0;

    final double startX = padLeft;
    final double endX = (size.width - padRight).clamp(padLeft + 40, size.width);
    final double usableHeight =
        (size.height - padTop - padBottom).clamp(40.0, size.height);

    final double startY =
        isGain ? padTop + usableHeight * 0.80 : padTop + usableHeight * 0.20;
    final double endY =
        isGain ? padTop + usableHeight * 0.20 : padTop + usableHeight * 0.80;
    final double baselineY = size.height - padBottom;

    final guidePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(startX, startY), Offset(endX, startY), guidePaint);
    canvas.drawLine(Offset(startX, endY), Offset(endX, endY), guidePaint);

    final path = Path()
      ..moveTo(startX, startY)
      ..cubicTo(
        startX + (endX - startX) * 0.35,
        startY,
        startX + (endX - startX) * 0.65,
        endY,
        endX,
        endY,
      );

    final metric = path.computeMetrics().first;
    final drawPath = metric.extractPath(0, metric.length * progress);

    final linePaint = Paint()
      ..shader = LinearGradient(
        colors: [lightColor, darkColor],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(Rect.fromLTWH(startX, 0, endX - startX, size.height))
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(drawPath, linePaint);

    final currentTangent =
        metric.getTangentForOffset(metric.length * progress)?.position;
    if (currentTangent != null) {
      final fillPath = Path.from(drawPath)
        ..lineTo(currentTangent.dx, baselineY)
        ..lineTo(startX, baselineY)
        ..close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          colors: [
            lightColor.withValues(alpha: 0.24),
            darkColor.withValues(alpha: 0.02),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, padTop, size.width, usableHeight));
      canvas.drawPath(fillPath, fillPaint);
    }

    // Start marker & clamped label
    canvas.drawCircle(
      Offset(startX, startY),
      6,
      Paint()..color = lightColor.withValues(alpha: 0.25),
    );
    canvas.drawCircle(Offset(startX, startY), 4, Paint()..color = lightColor);

    if (startWeightLabel.isNotEmpty) {
      _drawCenteredText(
        canvas,
        startWeightLabel,
        Offset(startX, (startY - 22).clamp(2.0, size.height - 20)),
        Colors.white,
        size.width,
        fontWeight: FontWeight.w700,
      );
    }
    _drawCenteredText(
      canvas,
      'Today',
      Offset(startX, baselineY + 8),
      lightColor,
      size.width,
    );

    if (progress > 0.95) {
      final endPoint = metric.getTangentForOffset(metric.length)!.position;

      final dashPaint = Paint()
        ..color = lightColor.withValues(alpha: 0.45)
        ..strokeWidth = 1.2;

      double y = endPoint.dy + 8;
      while (y < baselineY) {
        canvas.drawLine(
          Offset(endPoint.dx, y),
          Offset(endPoint.dx, (y + 5).clamp(0.0, baselineY)),
          dashPaint,
        );
        y += 10;
      }

      canvas.drawCircle(
        endPoint,
        7,
        Paint()..color = lightColor.withValues(alpha: 0.25),
      );
      canvas.drawCircle(endPoint, 4.5, Paint()..color = Colors.white);

      final trophyPainter = TextPainter(
        text: const TextSpan(
          text: '🏆',
          style: TextStyle(fontSize: 22),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final trophyX = (endPoint.dx - trophyPainter.width / 2)
          .clamp(0.0, size.width - trophyPainter.width);
      final trophyY = (endPoint.dy - trophyPainter.height - 10)
          .clamp(0.0, size.height - trophyPainter.height);
      trophyPainter.paint(canvas, Offset(trophyX, trophyY));

      if (targetWeightLabel.isNotEmpty) {
        _drawCenteredText(
          canvas,
          targetWeightLabel,
          Offset(endPoint.dx, trophyY - 16 < 0 ? endPoint.dy + 12 : trophyY - 16),
          lightColor,
          size.width,
          fontWeight: FontWeight.w700,
        );
      }

      _drawCenteredText(
        canvas,
        targetDateText,
        Offset(endPoint.dx, baselineY + 8),
        Colors.white,
        size.width,
      );
    }
  }

  void _drawCenteredText(
    Canvas canvas,
    String text,
    Offset centerTop,
    Color color,
    double maxWidth, {
    FontWeight fontWeight = FontWeight.w500,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: GoogleFonts.poppins(
          fontSize: 11.5,
          color: color,
          fontWeight: fontWeight,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final clampedX =
        (centerTop.dx - painter.width / 2).clamp(0.0, maxWidth - painter.width);
    painter.paint(canvas, Offset(clampedX, centerTop.dy));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class PlanSetupScreen extends StatefulWidget {
  final UserFitnessData userData; // Changed to accept the full data object

  const PlanSetupScreen({
    super.key,
    required this.userData,
  });

  @override
  State<PlanSetupScreen> createState() => _PlanSetupScreenState();
}

class _PlanSetupScreenState extends State<PlanSetupScreen>
    with SingleTickerProviderStateMixin {
  int currentStep = 0;
  late AnimationController _cardController;

  late Animation<Offset> card1Slide;
  late Animation<Offset> card2Slide;
  late Animation<Offset> card3Slide;

  late Animation<double> glow1;
  late Animation<double> glow2;
  late Animation<double> glow3;

  @override
  void initState() {
    super.initState();
    _cardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..forward();

    card1Slide = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _cardController,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
    ));

    card2Slide = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _cardController,
      curve: const Interval(0.3, 0.7, curve: Curves.easeOut),
    ));

    card3Slide = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _cardController,
      curve: const Interval(0.6, 1.0, curve: Curves.easeOut),
    ));

    glow1 = Tween<double>(begin: 0, end: 18).animate(
      CurvedAnimation(parent: _cardController, curve: const Interval(0.0, 0.4)),
    );

    glow2 = Tween<double>(begin: 0, end: 18).animate(
      CurvedAnimation(parent: _cardController, curve: const Interval(0.3, 0.7)),
    );

    glow3 = Tween<double>(begin: 0, end: 18).animate(
      CurvedAnimation(parent: _cardController, curve: const Interval(0.6, 1.0)),
    );

    // Simulated step progression
    _startStepProgression();
  }

  void _startStepProgression() async {
    for (int i = 1; i <= 4; i++) {
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) setState(() => currentStep = i);
    }
  }

  @override
  void dispose() {
    _cardController.dispose();
    super.dispose();
  }

  // Helper methods to display user choices in the UI
  String get focusText {
    final areas = widget.userData.focusAreas;
    if (areas == null || areas.isEmpty) return "Full Body";
    if (areas.contains(4)) return "Full Body";

    final hasUpper = areas.contains(0) || areas.contains(1);
    final hasLower = areas.contains(2) || areas.contains(3);

    if (hasUpper && hasLower) return "Full Body";
    if (hasUpper) return "Upper Body";
    if (hasLower) return "Lower Body";

    return "Full Body";
  }

  @override
  Widget build(BuildContext context) {
    final orangeLight = Colors.orange.shade400;
    final orangeDark = Colors.orange.shade800;

    return Scaffold(
      backgroundColor: const Color(0xFF343434),
      body: SafeArea(
        child: Stack(
          children: [
            // 🔥 BACKGROUND ANIMATION
            Positioned.fill(
              child: Opacity(
                opacity: 0.2, // Slightly lowered for better text readability
                child: Lottie.asset(
                  "assets/fitness_glow.json",
                  fit: BoxFit.cover,
                ),
              ),
            ),

            Column(
              children: [
                const SizedBox(height: 12),

                // ===== HEADER =====
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back_ios, size: 18, color: Colors.white),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 28, height: 28,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [orangeLight, orangeDark]),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "SetMe FiT",
                            style: GoogleFonts.poppins(
                              fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      // Progress bar (Step 3/5)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (i) {
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            width: i == 2 ? 26 : 18,
                            height: 4,
                            decoration: BoxDecoration(
                              gradient: i <= 2 ? LinearGradient(colors: [orangeLight, orangeDark]) : null,
                              color: i <= 2 ? null : Colors.grey.shade600,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // ===== TITLE =====
                Text(
                  "Setting up your fitness plan",
                  style: GoogleFonts.poppins(
                    fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white,
                  ),
                ),

                const SizedBox(height: 30),

                // ===== ANIMATED CARDS =====
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      buildAnimatedCard(
                        slide: card1Slide,
                        glow: glow1,
                        icon: Icons.psychology,
                        text: "Identifying your body type",
                      ),
                      buildAnimatedCard(
                        slide: card2Slide,
                        glow: glow2,
                        icon: Icons.flag,
                        text: "Connecting to your goals",
                      ),
                      buildAnimatedCard(
                        slide: card3Slide,
                        glow: glow3,
                        icon: Icons.auto_awesome,
                        text: "Tailoring a personalized plan",
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Progress Indicator Text
                if (currentStep >= 1 && currentStep < 4)
                  Text(
                    "Processing data...",
                    style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14),
                  ),

                if (currentStep >= 4)
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 500),
                    builder: (context, value, child) => Opacity(
                      opacity: value,
                      child: Text(
                        "Plan Ready for $focusText",
                        style: GoogleFonts.poppins(
                          fontSize: 18, fontWeight: FontWeight.w600, color: orangeLight,
                        ),
                      ),
                    ),
                  ),

                const Spacer(),

                // ===== CONTINUE BUTTON =====
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    height: 56, width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: currentStep >= 4
                          ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ActivityLevelScreen(userData: widget.userData),
                          ),
                        );
                      }
                          : null,
                      child: ShaderMask(
                        shaderCallback: (bounds) => LinearGradient(
                          colors: [orangeLight, orangeDark],
                        ).createShader(bounds),
                        child: Text(
                          "CONTINUE",
                          style: GoogleFonts.poppins(
                            fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildAnimatedCard({
    required Animation<Offset> slide,
    required Animation<double> glow,
    required IconData icon,
    required String text,
  }) {
    final orangeLight = Colors.orange.shade400;

    return SlideTransition(
      position: slide,
      child: AnimatedBuilder(
        animation: glow,
        builder: (_, __) {
          return Container(
            margin: const EdgeInsets.only(bottom: 18),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.black54,
              border: Border.all(color: orangeLight.withOpacity(0.3)),
              boxShadow: [
                if (glow.value > 0)
                  BoxShadow(
                    color: orangeLight.withOpacity(0.3),
                    blurRadius: glow.value,
                    spreadRadius: glow.value / 4,
                  )
              ],
            ),
            child: Row(
              children: [
                Icon(icon, color: orangeLight, size: 26),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    text,
                    style: GoogleFonts.poppins(
                      color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class PlanFinalizationScreen extends StatefulWidget {
  final UserFitnessData userData;

  const PlanFinalizationScreen({super.key, required this.userData});

  @override
  State<PlanFinalizationScreen> createState() => _PlanFinalizationScreenState();
}

class _PlanFinalizationScreenState extends State<PlanFinalizationScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  int currentStep = 0;

  void _onViewPlanPressed() {
    final focusAreaNames = ["Arms", "Abs", "Butt", "Legs", "Full Body"];
    final injuryNames = ["None", "Shoulder", "Back", "waist", "Wrist","knee"];

    final selectedAreas = widget.userData.focusAreas
        .map((index) => focusAreaNames[index])
        .toList();

    final selectedInjuries = widget.userData.selectedInjuries
        .map((index) => index < injuryNames.length ? injuryNames[index] : "Other")
        .toList();

    final Map<String, dynamic> resultsMap = {
      'goal': widget.userData.fitnessGoal ?? "General Fitness",
      'fat': widget.userData.bodyFat,
      //'current_weight': widget.userData.currentWeight ?? widget.userData.weight,
      'target_weight': widget.userData.targetWeight,
      'focus_areas': selectedAreas,
      'activity_level': widget.userData.activityIndex,
      'location': widget.userData.workoutPlace == 0 ? "Home" : "Gym",
      'injuries': selectedInjuries.isEmpty ? ["None"] : selectedInjuries,
    };

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => AIPlanQuestionnaireScreen(
          results: resultsMap,
          gender: widget.userData.gender,
          weight: widget.userData.currentWeight ?? widget.userData.weight,
          height: widget.userData.height,
          age: widget.userData.age,
        ),
      ),
    );
  }
  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..forward();

    // Sequence the loading steps
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => currentStep = 1);
    });
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => currentStep = 2);
    });
    Future.delayed(const Duration(milliseconds: 2100), () {
      if (mounted) setState(() => currentStep = 3);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ✅ FIXED: Accessing data through widget.userData
  String get intensityInsight {
    final activity = widget.userData.activityIndex ?? 1;
    switch (activity) {
      case 0:
        return "⚡ Training intensity set to Low\nGentle workouts to help you build consistency.";
      case 1:
        return "⚡ Training intensity set to Moderate\nBalanced workouts tailored to your routine.";
      case 2:
        return "⚡ Training intensity set to Active\nChallenging sessions to boost strength and stamina.";
      case 3:
        return "⚡ Training intensity set to High\nHigh-energy workouts for maximum performance.";
      default:
        return "⚡ Training intensity optimized for you.";
    }
  }

  String get environmentInsight {
    final place = widget.userData.workoutPlace ?? 0;
    switch (place) {
      case 0:
        return "🏠 Workout environment: Home\nBodyweight and space-friendly workouts included.";
      case 1:
        return "🏋️ Workout environment: Gym\nEquipment-based workouts unlocked.";
      case 2:
        return "🏠🏋️ Flexible workout environment\nTrain seamlessly at home or in the gym.";
      default:
        return "🏠 Workout environment optimized for you.";
    }
  }

  String get safetyInsight {
    final injuries = widget.userData.selectedInjuries ?? {};
    if (injuries.isEmpty || injuries.contains(0)) {
      return "🛡️ No injury restrictions\nFull exercise range enabled for faster progress.";
    }
    if (injuries.length == 1) {
      return "🛡️ Safety adjustments applied\nExercises modified to protect selected areas.";
    }
    return "🛡️ Advanced safety adjustments applied\nYour plan avoids strain on sensitive areas.";
  }

  Widget buildStep(String text, int step) {
    return AnimatedOpacity(
      opacity: currentStep >= step ? 1 : 0,
      duration: const Duration(milliseconds: 400),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              currentStep > step ? "✅" : "⏳",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: GoogleFonts.poppins(
                  color: Colors.white.withOpacity(0.85),
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orangeLight = Colors.orange.shade400;
    final orangeDark = Colors.orange.shade800;

    return Scaffold(
      backgroundColor: const Color(0xFF343434),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                const SizedBox(height: 12),
                // ===== HEADER =====
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back_ios, size: 18, color: Colors.white),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        "SetMe FiT",
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 14),
                      // Progress bar (Final Step)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (i) {
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            width: i == 4 ? 26 : 18,
                            height: 4,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [orangeLight, orangeDark]),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                Text(
                  "Finalizing your training plan",
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 40),

                // ===== CIRCULAR VISUAL =====
                SizedBox(
                  height: 180,
                  width: 180,
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (_, __) {
                      return CustomPaint(
                        painter: _RingPainter(_controller.value),
                        child: Center(
                          child: Text(
                            "${(_controller.value * 100).toInt()}%",
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 40),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    children: [
                      buildStep(intensityInsight, 1),
                      buildStep(environmentInsight, 2),
                      buildStep(safetyInsight, 3),
                    ],
                  ),
                ),

                const Spacer(),

                // ===== VIEW PLAN BUTTON =====
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    height: 56,
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: currentStep >= 3 ? _onViewPlanPressed : null,
                      child: ShaderMask(
                        shaderCallback: (bounds) => LinearGradient(
                          colors: [orangeLight, orangeDark],
                        ).createShader(bounds),
                        child: Text(
                          "VIEW PLAN",
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;

  _RingPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = 68.0;
    final stroke = 14.0;

    final baseAngle = -1.57; // top
    final gap = 0.22;

    final segments = [
      _RingSegment(
        color: Colors.greenAccent,
        icon: "⚡",
        label: "Intensity",
        start: baseAngle,
      ),
      _RingSegment(
        color: Colors.orangeAccent,
        icon: "🏠",
        label: "Environment",
        start: baseAngle + 1.8 + gap,
      ),
      _RingSegment(
        color: Colors.lightBlueAccent,
        icon: "🛡️",
        label: "Safety",
        start: baseAngle + 3.6 + gap * 2,
      ),
    ];

    for (int i = 0; i < segments.length; i++) {
      final isVisible = progress >= (i + 1) / segments.length;
      if (!isVisible) continue;

      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          colors: [
            segments[i].color.withOpacity(0.6),
            segments[i].color,
          ],
        ).createShader(
          Rect.fromCircle(center: center, radius: radius),
        );

      // Glow
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        segments[i].start,
        1.4,
        false,
        paint..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );

      // Main arc
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        segments[i].start,
        1.4,
        false,
        paint..maskFilter = null,
      );

      // Label
      _drawLabel(
        canvas,
        center,
        radius + 26,
        segments[i],
      );
    }

    // Center check
    if (progress > 0.95) {
      final tp = TextPainter(
        text: const TextSpan(
          text: "✔",
          style: TextStyle(
            fontSize: 42,
            color: Colors.orangeAccent,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      tp.paint(
        canvas,
        Offset(
          center.dx - tp.width / 2,
          center.dy - tp.height / 2,
        ),
      );
    }
  }

  void _drawLabel(
      Canvas canvas,
      Offset center,
      double distance,
      _RingSegment segment,
      ) {
    final angle = segment.start + 0.7;
    final position = Offset(
      center.dx + distance * cos(angle),
      center.dy + distance * sin(angle),
    );

    final painter = TextPainter(
      text: TextSpan(
        text: "${segment.icon} ${segment.label}",
        style: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.white70,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    painter.paint(
      canvas,
      position.translate(-painter.width / 2, -painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _RingSegment {
  final Color color;
  final String icon;
  final String label;
  final double start;

  _RingSegment({
    required this.color,
    required this.icon,
    required this.label,
    required this.start,
  });
}
class CelebrationPopups extends StatefulWidget {
  const CelebrationPopups({super.key});

  @override
  State<CelebrationPopups> createState() => _CelebrationPopupsState();
}

class _CelebrationPopupsState extends State<CelebrationPopups>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late double centerX; // ✅ stored safely

  final emojis = ["🎉", "💪", "🔥", "🏆"];

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // ✅ SAFE place to read MediaQuery
    centerX = MediaQuery.of(context).size.width / 2;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          return Stack(
            children: List.generate(emojis.length, (i) {
              final progress = _controller.value;
              final offsetX = (i - 1.5) * 40;
              final offsetY = -progress * 120;

              return Positioned(
                left: centerX + offsetX,
                bottom: 160 + offsetY,
                child: Opacity(
                  opacity: 1 - progress,
                  child: Transform.scale(
                    scale: 0.6 + progress,
                    child: Text(
                      emojis[i],
                      style: const TextStyle(fontSize: 28),
                    ),
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
