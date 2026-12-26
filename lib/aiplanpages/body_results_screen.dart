import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../providers/profile_provider.dart';
import 'fitness_goal_screen.dart';

class BodyResultsScreen extends StatefulWidget {
  final Future<void> Function(double weight, double bmi)? onSaveWeight;

  const BodyResultsScreen({super.key, this.onSaveWeight});

  @override
  State<BodyResultsScreen> createState() => _BodyResultsScreenState();
}

class _BodyResultsScreenState extends State<BodyResultsScreen>
    with TickerProviderStateMixin {
  // Logic variables
  Map<String, dynamic> _results = {};
  bool _showResults = false;
  bool _isLoading = true;

  // Storing fetched values for navigation to questionnaire
  double? _fetchedWeight;
  double? _fetchedHeight;
  double? _fetchedAge;
  String _fetchedGender = 'Male';

  late AnimationController _dashboardController;
  bool _reduceMotion = false;

  final Map<String, bool> _expandedCategories = {
    'composition': true,
    'strength': true,
    'metabolism': true,
    'classification': true,
  };

  /// Tracks per-category re-expand count so expanding a collapsed category
  /// replays its card & ring animation without restarting the full dashboard.
  final Map<String, int> _categoryExpandNonce = {
    'composition': 0,
    'strength': 0,
    'metabolism': 0,
    'classification': 0,
  };

  /// Tracks at most one expanded detailed metric card per category.
  final Map<String, String?> _expandedCardByCategory = {
    'composition': null,
    'strength': null,
    'metabolism': null,
    'classification': null,
  };

  String? _selectedSummaryKey;
  final Map<String, GlobalKey> _metricCardKeys = {};

  static const Map<String, String> _metricCategoryMap = {
    'Body Fat Rate (%)': 'composition',
    'Subcutaneous Fat %': 'composition',
    'Visceral Fat': 'composition',
    'Body Moisture Rate (%)': 'composition',
    'Muscle Mass (kg)': 'strength',
    'Lean Mass (kg)': 'strength',
    'Bone Mass (kg)': 'strength',
    'BMR (kcal/day)': 'metabolism',
    'Protein (kg)': 'metabolism',
    'Standard Weight (kg)': 'metabolism',
    'BMI': 'classification',
    'Obesity Levels': 'classification',
    'Body Type': 'classification',
  };

  @override
  void initState() {
    super.initState();
    _dashboardController = AnimationController(
      duration: const Duration(milliseconds: 1650),
      vsync: this,
    );

    for (final key in _metricCategoryMap.keys) {
      _metricCardKeys[key] = GlobalKey();
    }

    // Trigger automatic data fetch
    _fetchProfileAndCalculate();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_reduceMotion && _dashboardController.value < 1.0 && _showResults) {
      _dashboardController.value = 1.0;
    }
  }

  @override
  void dispose() {
    _dashboardController.dispose();
    super.dispose();
  }

  Future<void> _fetchProfileAndCalculate() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      _fetchedWeight = 68.0;
      _fetchedHeight = 172.0;
      _fetchedAge = 25.0;
      _fetchedGender = 'Male';
      _calculate(
        _fetchedWeight!,
        _fetchedHeight!,
        _fetchedAge!,
        _fetchedGender,
      );
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      // 1. Fetch from profiles using maybeSingle() to avoid PGRST116 when 0 rows exist
      final data = await Supabase.instance.client
          .schema('setmefit')
          .from('profiles')
          .select('weight, height, age, gender')
          .eq('id', user.id)
          .maybeSingle();

      double? weight = (data?['weight'] as num?)?.toDouble();
      double? height = (data?['height'] as num?)?.toDouble();
      double? age = (data?['age'] as num?)?.toDouble();
      String gender = data?['gender']?.toString() ?? '';

      // 2. If weight, height or age missing, check user_details table as fallback
      if (weight == null ||
          weight <= 0 ||
          height == null ||
          height <= 0 ||
          age == null ||
          age <= 0) {
        final userDetails = await Supabase.instance.client
            .schema('setmefit')
            .from('user_details')
            .select('weight_kg, height_cm, dob, gender')
            .eq('id', user.id)
            .maybeSingle();

        if (userDetails != null) {
          if (weight == null || weight <= 0) {
            weight = (userDetails['weight_kg'] as num?)?.toDouble();
          }
          if (height == null || height <= 0) {
            height = (userDetails['height_cm'] as num?)?.toDouble();
          }
          if (gender.isEmpty && userDetails['gender'] != null) {
            gender = userDetails['gender'].toString();
          }
          if ((age == null || age <= 0) && userDetails['dob'] != null) {
            final dob = DateTime.tryParse(userDetails['dob'].toString());
            if (dob != null) {
              age = (DateTime.now().difference(dob).inDays / 365.25);
            }
          }
        }
      }

      // 3. Fallback defaults if still zero or null so calculation never divides by zero
      _fetchedWeight = (weight != null && weight > 0) ? weight : 68.0;
      _fetchedHeight = (height != null && height > 0) ? height : 172.0;
      _fetchedAge = (age != null && age > 0) ? age : 25.0;
      _fetchedGender =
          (gender.isNotEmpty && (gender == 'Male' || gender == 'Female'))
          ? gender
          : 'Male';

      // 4. If profiles row did not exist, auto-create/upsert so future reads find it immediately
      if (data == null) {
        try {
          await Supabase.instance.client
              .schema('setmefit')
              .from('profiles')
              .upsert({
                'id': user.id,
                'weight': _fetchedWeight,
                'height': _fetchedHeight,
                'age': _fetchedAge,
                'gender': _fetchedGender,
                'updated_at': DateTime.now().toIso8601String(),
              });
        } catch (_) {}
      }

      _calculate(
        _fetchedWeight!,
        _fetchedHeight!,
        _fetchedAge!,
        _fetchedGender,
      );
    } catch (e) {
      debugPrint("Fetch Error: $e");
      // Fallback calculation so screen is never blank or throwing error banner
      _fetchedWeight = 68.0;
      _fetchedHeight = 172.0;
      _fetchedAge = 25.0;
      _fetchedGender = 'Male';
      _calculate(
        _fetchedWeight!,
        _fetchedHeight!,
        _fetchedAge!,
        _fetchedGender,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _calculate(
    double weight,
    double height,
    double age,
    String gender, {
    bool replayEntrance = true,
  }) {
    final int genderValue = gender == 'Male' ? 1 : 0;
    final double safeWeight = weight > 0 ? weight : 68.0;
    final double safeHeight = height > 0 ? height : 172.0;
    final double safeAge = age > 0 ? age : 25.0;

    // Logic kept identical to your provided code
    double bmi = safeWeight / math.pow(safeHeight / 100, 2);
    double bmiSq = bmi * bmi;
    double bodyFat =
        -44.988 +
        (0.503 * safeAge) +
        (10.689 * genderValue) +
        (3.172 * bmi) -
        (0.026 * bmiSq) +
        (0.181 * bmi * genderValue) -
        (0.02 * bmi * safeAge) -
        (0.005 * bmiSq * genderValue) +
        (0.00021 * bmiSq * safeAge);
    bodyFat = bodyFat.clamp(3, 50);

    double leanMass = genderValue == 1
        ? (0.407 * safeWeight) + (0.267 * safeHeight) - 19.2
        : (0.252 * safeWeight) + (0.473 * safeHeight) - 48.3;

    double asm =
        (0.244 * safeWeight) +
        (7.8 * (safeHeight / 100)) -
        (0.098 * safeAge) +
        (6.6 * genderValue) -
        3.3;
    double muscleMass = asm / 0.75;

    double tbw = genderValue == 1
        ? 2.447 -
              (0.09156 * safeAge) +
              (0.1074 * safeHeight) +
              (0.3362 * safeWeight)
        : -2.097 + (0.1069 * safeHeight) + (0.2466 * safeWeight);
    double bodyMoisture = (tbw / safeWeight) * 100;

    double boneMass = leanMass * 0.07;
    double protein = leanMass - tbw - boneMass;
    if (protein < 0) protein = leanMass * 0.17;

    double bmr =
        (10 * weight) +
        (6.25 * height) -
        (5 * age) +
        (genderValue == 1 ? 5 : -161);

    double visceralThreshold =
        (bmi * 0.35) + (age * 0.05) - (genderValue == 1 ? 5 : 8);
    String visceralFat = visceralThreshold < 10
        ? 'Normal'
        : visceralThreshold < 15
        ? 'High'
        : 'Very High';

    double subFat = bodyFat * 0.88;
    String obesityLevel = bmi < 18.5
        ? 'Underweight'
        : bmi < 25
        ? 'Normal'
        : bmi < 30
        ? 'Overweight'
        : 'Obese';

    double athleteThreshold = genderValue == 1 ? 13 : 20;
    double fitThreshold = genderValue == 1 ? 17 : 24;
    double averageThreshold = genderValue == 1 ? 24 : 31;
    String bodyType = bodyFat <= athleteThreshold
        ? 'Athlete'
        : bodyFat <= fitThreshold
        ? 'Fit'
        : bodyFat <= averageThreshold
        ? 'Average'
        : 'Obese';

    double heightInches = height / 2.54;
    double inchOverFiveFeet = math.max(0, heightInches - 60);
    double standardWeight = genderValue == 1
        ? 52 + (1.9 * inchOverFiveFeet)
        : 49 + (1.7 * inchOverFiveFeet);

    _applyCalculatedResults(
      bmi: bmi,
      bodyFat: bodyFat,
      muscleMass: muscleMass,
      bodyMoisture: bodyMoisture,
      visceralFat: visceralFat,
      boneMass: boneMass,
      bmr: bmr,
      protein: protein,
      obesityLevel: obesityLevel,
      subFat: subFat,
      leanMass: leanMass,
      bodyType: bodyType,
      standardWeight: standardWeight,
      replayEntrance: replayEntrance,
    );
  }

  void _applyCalculatedResults({
    required double bmi,
    required double bodyFat,
    required double muscleMass,
    required double bodyMoisture,
    required String visceralFat,
    required double boneMass,
    required double bmr,
    required double protein,
    required String obesityLevel,
    required double subFat,
    required double leanMass,
    required String bodyType,
    required double standardWeight,
    required bool replayEntrance,
  }) {
    setState(() {
      _results = {
        'BMI': bmi.toStringAsFixed(1),
        'Body Fat Rate (%)': bodyFat.toStringAsFixed(2),
        'Muscle Mass (kg)': muscleMass.toStringAsFixed(2),
        'Body Moisture Rate (%)': bodyMoisture.toStringAsFixed(2),
        'Visceral Fat': visceralFat,
        'Bone Mass (kg)': boneMass.toStringAsFixed(2),
        'BMR (kcal/day)': bmr.toStringAsFixed(0),
        'Protein (kg)': protein.toStringAsFixed(2),
        'Obesity Levels': obesityLevel,
        'Subcutaneous Fat %': subFat.toStringAsFixed(2),
        'Lean Mass (kg)': leanMass.toStringAsFixed(2),
        'Body Type': bodyType,
        'Standard Weight (kg)': standardWeight.toStringAsFixed(2),
      };
      _showResults = true;
    });

    if (_reduceMotion || !replayEntrance) {
      _dashboardController.value = 1.0;
    } else {
      _dashboardController.forward(from: 0.0);
    }
  }

  Animation<double> _staggerInterval(
    double begin,
    double end, {
    Curve curve = Curves.easeOutCubic,
  }) {
    return CurvedAnimation(
      parent: _dashboardController,
      curve: Interval(
        begin.clamp(0.0, 0.99),
        end.clamp(0.01, 1.0),
        curve: curve,
      ),
    );
  }

  Widget _buildStaggeredReveal({
    required double begin,
    required double end,
    required Offset beginOffset,
    required Widget child,
  }) {
    if (_reduceMotion) return child;
    final curved = _staggerInterval(begin, end);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: beginOffset,
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }

  void _navigateToMetric(String metricKey) {
    final categoryId = _metricCategoryMap[metricKey];
    if (categoryId == null) return;

    setState(() {
      _selectedSummaryKey = metricKey;
      _expandedCategories[categoryId] = true;
      _expandedCardByCategory[categoryId] = metricKey;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final targetContext = _metricCardKeys[metricKey]?.currentContext;
      if (targetContext != null && mounted) {
        final reduceMotion =
            MediaQuery.maybeDisableAnimationsOf(context) ?? false;
        Scrollable.ensureVisible(
          targetContext,
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 360),
          curve: Curves.easeOutCubic,
          alignment: 0.2,
        );
      }
    });
  }

  void _toggleMetricCard(String categoryId, String metricKey) {
    setState(() {
      final currentlyExpanded =
          _expandedCardByCategory[categoryId] == metricKey;
      _expandedCardByCategory[categoryId] = currentlyExpanded
          ? null
          : metricKey;
      if (currentlyExpanded && _selectedSummaryKey == metricKey) {
        _selectedSummaryKey = null;
      } else if (!currentlyExpanded &&
          _metricCategoryMap.containsKey(metricKey)) {
        _selectedSummaryKey = metricKey;
      }
    });
  }

  Future<void> _persistWeightUpdate(double updatedWeight) async {
    final safeHeight = (_fetchedHeight != null && _fetchedHeight! > 0)
        ? _fetchedHeight!
        : 172.0;
    final safeAge = (_fetchedAge != null && _fetchedAge! > 0)
        ? _fetchedAge!
        : 25.0;
    final updatedBmi = double.parse(
      (updatedWeight / math.pow(safeHeight / 100, 2)).toStringAsFixed(1),
    );

    if (widget.onSaveWeight != null) {
      await widget.onSaveWeight!(updatedWeight, updatedBmi);
    } else {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        await Supabase.instance.client
            .schema('setmefit')
            .from('profiles')
            .update({
              'weight': updatedWeight,
              'bmi': updatedBmi,
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('id', user.id);
      }
    }

    if (!mounted) return;
    try {
      ProviderScope.containerOf(context, listen: false)
          .read(userProfileProvider.notifier)
          .updateProfileLocally({'weight': updatedWeight, 'bmi': updatedBmi});
    } catch (_) {
      // Screen may be mounted outside ProviderScope in standalone tests.
    }

    setState(() {
      _fetchedWeight = updatedWeight;
    });
    _calculate(
      updatedWeight,
      safeHeight,
      safeAge,
      _fetchedGender,
      replayEntrance: false,
    );
  }

  Future<void> _openWeightEditor() async {
    final currentWeight = (_fetchedWeight != null && _fetchedWeight! > 0)
        ? _fetchedWeight!
        : 68.0;

    final updated = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _WeightEditSheet(
        currentWeight: currentWeight,
        onSave: _persistWeightUpdate,
      ),
    );

    if (updated != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF1F160A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: Colors.orange.shade400.withValues(alpha: 0.45),
            ),
          ),
          content: Text(
            'Weight updated to ${updated.toStringAsFixed(1)} kg',
            style: GoogleFonts.poppins(
              color: Colors.orange.shade200,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }
  }

  _MetricVisualMeta _metricMeta(String key, dynamic rawValue) {
    final safeWeight = (_fetchedWeight != null && _fetchedWeight! > 0)
        ? _fetchedWeight!
        : 68.0;
    final safeHeight = (_fetchedHeight != null && _fetchedHeight! > 0)
        ? _fetchedHeight!
        : 172.0;
    final parsed = double.tryParse(rawValue?.toString() ?? '');
    final strVal = rawValue?.toString() ?? 'N/A';

    switch (key) {
      case 'BMI':
        return _MetricVisualMeta(
          icon: Icons.speed_rounded,
          unit: 'kg/m²',
          indicator: 'Height-Weight Ratio',
          progress: ((parsed ?? 22.0) / 40.0).clamp(0.08, 1.0),
          ringText: strVal,
          description:
              'Body Mass Index estimated from your ${safeWeight.toStringAsFixed(1)} kg weight and ${safeHeight.round()} cm height.',
          referenceInfo:
              'BMI tiers: <18.5 Underweight • 18.5–24.9 Normal • 25–29.9 Overweight • ≥30 Obese',
        );
      case 'Body Fat Rate (%)':
        final bfRange = _fetchedGender == 'Male'
            ? 'Athlete ≤13% • Fit ≤17% • Average ≤24%'
            : 'Athlete ≤20% • Fit ≤24% • Average ≤31%';
        return _MetricVisualMeta(
          icon: Icons.donut_large_rounded,
          unit: '%',
          indicator: 'Total Adipose',
          progress: ((parsed ?? 0.0) / 50.0).clamp(0.06, 1.0),
          ringText: parsed != null ? '${parsed.toStringAsFixed(0)}%' : strVal,
          description:
              'Estimated percentage of total body weight composed of adipose tissue.',
          referenceInfo: '$_fetchedGender profile tiers: $bfRange',
        );
      case 'Muscle Mass (kg)':
        return _MetricVisualMeta(
          icon: Icons.fitness_center_rounded,
          unit: 'kg',
          indicator: 'Skeletal Muscle',
          progress: ((parsed ?? 0.0) / (safeWeight * 0.65)).clamp(0.08, 1.0),
          ringText: strVal,
          description:
              'Estimated skeletal muscle mass derived from appendicular lean tissue modeling.',
          referenceInfo:
              'Based on ${safeWeight.toStringAsFixed(1)} kg weight and ${safeHeight.round()} cm height.',
        );
      case 'Body Moisture Rate (%)':
        return _MetricVisualMeta(
          icon: Icons.water_drop_rounded,
          unit: '%',
          indicator: 'Total Body Water',
          progress: ((parsed ?? 0.0) / 100.0).clamp(0.08, 1.0),
          ringText: parsed != null ? '${parsed.toStringAsFixed(0)}%' : strVal,
          description:
              'Estimated share of your body weight made up of total body water.',
          referenceInfo:
              'Computed relative to ${safeWeight.toStringAsFixed(1)} kg total weight.',
        );
      case 'Visceral Fat':
        final p = strVal == 'Normal' ? 0.34 : (strVal == 'High' ? 0.68 : 0.94);
        return _MetricVisualMeta(
          icon: Icons.shield_outlined,
          unit: 'Tier',
          indicator: 'Central Fat Tier',
          progress: p,
          ringText: strVal,
          description:
              'Estimated abdominal fat classification around central organs.',
          referenceInfo: 'Tiers: Normal • High • Very High',
        );
      case 'Bone Mass (kg)':
        return _MetricVisualMeta(
          icon: Icons.architecture_rounded,
          unit: 'kg',
          indicator: 'Mineral Matrix',
          progress: ((parsed ?? 0.0) / (safeWeight * 0.10)).clamp(0.08, 1.0),
          ringText: strVal,
          description:
              'Estimated skeletal mineral mass derived as 7% of estimated lean body mass.',
          referenceInfo:
              'Lean Mass reference: ${_results['Lean Mass (kg)'] ?? 'N/A'} kg',
        );
      case 'BMR (kcal/day)':
        return _MetricVisualMeta(
          icon: Icons.local_fire_department_rounded,
          unit: 'kcal/day',
          indicator: 'Resting Burn',
          progress: ((parsed ?? 1600.0) / 3200.0).clamp(0.10, 1.0),
          ringText: strVal,
          description:
              'Basal Metabolic Rate — daily energy your body expends at complete rest.',
          referenceInfo:
              'Calculated via Mifflin-St Jeor equation ($_fetchedGender profile).',
        );
      case 'Protein (kg)':
        return _MetricVisualMeta(
          icon: Icons.science_outlined,
          unit: 'kg',
          indicator: 'Tissue Reserve',
          progress: ((parsed ?? 0.0) / (safeWeight * 0.25)).clamp(0.08, 1.0),
          ringText: strVal,
          description:
              'Estimated body protein content remaining after water and bone mass.',
          referenceInfo:
              'Lean Mass reference: ${_results['Lean Mass (kg)'] ?? 'N/A'} kg',
        );
      case 'Obesity Levels':
        final p = strVal == 'Underweight'
            ? 0.22
            : strVal == 'Normal'
            ? 0.48
            : strVal == 'Overweight'
            ? 0.72
            : 0.94;
        return _MetricVisualMeta(
          icon: Icons.bar_chart_rounded,
          unit: 'Status',
          indicator: 'BMI Tier',
          progress: p,
          ringText: strVal,
          description:
              'Weight status classification grouped directly from your calculated BMI.',
          referenceInfo: 'Current BMI: ${_results['BMI'] ?? 'N/A'} kg/m²',
        );
      case 'Subcutaneous Fat %':
        return _MetricVisualMeta(
          icon: Icons.layers_outlined,
          unit: '%',
          indicator: 'Surface Layer',
          progress: ((parsed ?? 0.0) / 50.0).clamp(0.06, 1.0),
          ringText: parsed != null ? '${parsed.toStringAsFixed(0)}%' : strVal,
          description:
              'Estimated fat stored directly beneath the skin (88% of total body fat rate).',
          referenceInfo:
              'Body Fat Rate: ${_results['Body Fat Rate (%)'] ?? 'N/A'} %',
        );
      case 'Lean Mass (kg)':
        return _MetricVisualMeta(
          icon: Icons.accessibility_new_rounded,
          unit: 'kg',
          indicator: 'Fat-Free Mass',
          progress: ((parsed ?? 0.0) / safeWeight).clamp(0.10, 1.0),
          ringText: strVal,
          description:
              'Estimated fat-free mass combining muscle, bone, water, and organs.',
          referenceInfo:
              'Total weight input: ${safeWeight.toStringAsFixed(1)} kg',
        );
      case 'Body Type':
        final p = strVal == 'Athlete'
            ? 0.92
            : strVal == 'Fit'
            ? 0.76
            : strVal == 'Average'
            ? 0.56
            : 0.34;
        return _MetricVisualMeta(
          icon: Icons.person_outline_rounded,
          unit: 'Profile',
          indicator: 'Body Fat Tier',
          progress: p,
          ringText: strVal,
          description:
              'Overall body composition classification matched to your body fat rate.',
          referenceInfo:
              'Body Fat Rate: ${_results['Body Fat Rate (%)'] ?? 'N/A'} %',
        );
      case 'Standard Weight (kg)':
        final stdW = parsed ?? safeWeight;
        final proximity =
            (1.0 - ((safeWeight - stdW).abs() / math.max(stdW, 1.0))).clamp(
              0.18,
              1.0,
            );
        return _MetricVisualMeta(
          icon: Icons.track_changes_rounded,
          unit: 'kg',
          indicator: 'Height Reference',
          progress: proximity,
          ringText: strVal,
          description:
              'Height-based reference weight estimate for ${safeHeight.round()} cm ($_fetchedGender).',
          referenceInfo: 'Current weight: ${safeWeight.toStringAsFixed(1)} kg',
        );
      default:
        return _MetricVisualMeta(
          icon: Icons.analytics_outlined,
          unit: '',
          indicator: 'Measured',
          progress: 0.5,
          ringText: strVal,
          description: 'Body measurement derived from your profile.',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final canPop = Navigator.canPop(context);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        key: const ValueKey<String>('zain_body_insights_page'),
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.55),
            radius: 1.5,
            colors: [Color(0xFF281204), Color(0xFF0A0A0D), Colors.black],
            stops: [0.0, 0.50, 1.0],
          ),
        ),
        child: SafeArea(
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.orange),
                )
              : Stack(
                  children: [
                    Positioned.fill(
                      child: SingleChildScrollView(
                        key: const ValueKey<String>('body_insights_scroll'),
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 118),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // A. Dashboard Header (slides down + fades in with subtle orange glow badge)
                            _buildStaggeredReveal(
                              begin: 0.0,
                              end: 0.24,
                              beginOffset: const Offset(0.0, -0.20),
                              child: Row(
      body: Stack(
        children: [
          if (!_showIntro)
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: RadialGradient(center: Alignment.center, radius: 1.5, colors: [Colors.grey.shade900, Colors.black]),
              ),
              child: SafeArea(
                bottom: false,
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: Colors.orange))
                    : Stack(
                        children: [
                          Positioned.fill(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.only(bottom: 96),
                              child: Column(
                                children: [
                                  if (canPop)
                                    IconButton(
                                      key: const ValueKey<String>(
                                        'body_insights_back_button',
                                      ),
                                      tooltip: 'Back',
                                      padding: EdgeInsets.zero,
                                      constraints:
                                          const BoxConstraints.tightFor(
                                            width: 38,
                                            height: 38,
                                          ),
                                      icon: const Icon(
                                        Icons.arrow_back_ios_new_rounded,
                                        color: Colors.white70,
                                        size: 20,
                                      ),
                                      onPressed: () =>
                                          Navigator.maybePop(context),
                                    )
                                  else
                                    const ZainAppLogo(size: 32),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Zain from SetMeFit',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.poppins(
                                            fontSize: (screenWidth * 0.05)
                                                .clamp(18.0, 22.0),
                                            fontWeight: FontWeight.w700,
                                            color: Colors.orange.shade400,
                                          ),
                                        ),
                                        Text(
                                          'YOUR BODY INSIGHTS',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.poppins(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 1.4,
                                            color: Colors.white60,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  AnimatedBuilder(
                                    animation: _dashboardController,
                                    builder: (context, badgeChild) {
                                      final t = _staggerInterval(
                                        0.05,
                                        0.30,
                                      ).value;
                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.orange.shade900
                                              .withValues(alpha: 0.22),
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                          border: Border.all(
                                            color: Colors.orange.shade400
                                                .withValues(
                                                  alpha: 0.25 + 0.15 * t,
                                                ),
                                          ),
                                          boxShadow: t > 0.05
                                              ? [
                                                  BoxShadow(
                                                    color: Colors
                                                        .orange
                                                        .shade500
                                                        .withValues(
                                                          alpha:
                                                              0.20 *
                                                              (1.0 -
                                                                      (t - 0.5)
                                                                              .abs() *
                                                                          2)
                                                                  .clamp(
                                                                    0.0,
                                                                    1.0,
                                                                  ),
                                                        ),
                                                    blurRadius: 12,
                                                  ),
                                                ]
                                              : null,
                                        ),
                                        child: badgeChild,
                                      );
                                    },
                                    child: Text(
                                      '${_results.length} METRICS',
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.8,
                                        color: Colors.orange.shade200,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 16),

                            if (_showResults) ...[
                              // B. Dynamic Body Analysis Summary (slides upward + fades)
                              _buildStaggeredReveal(
                                begin: 0.08,
                                end: 0.34,
                                beginOffset: const Offset(0.0, 0.08),
                                child: _buildAnalysisSummaryCard(),
                              ),

                              const SizedBox(height: 20),

                              // C. Body Metrics Overview
                              _buildStaggeredReveal(
                                begin: 0.24,
                                end: 0.44,
                                beginOffset: const Offset(-0.06, 0.0),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.insights_rounded,
                                        size: 16,
                                        color: Colors.orange.shade400,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'BODY METRICS OVERVIEW',
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 1.2,
                                            color: Colors.white70,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        'Tap card to expand',
                                        style: GoogleFonts.poppins(
                                          fontSize: 10.5,
                                          color: Colors.white38,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 10),

                              _buildExpandableCategory(
                                id: 'composition',
                                categoryIndex: 0,
                                title: 'Body Composition',
                                icon: Icons.accessibility_new_rounded,
                                metricKeys: const [
                                  'Body Fat Rate (%)',
                                  'Subcutaneous Fat %',
                                  'Visceral Fat',
                                  'Body Moisture Rate (%)',
                                ],
                              ),
                              const SizedBox(height: 12),
                              _buildExpandableCategory(
                                id: 'strength',
                                categoryIndex: 1,
                                title: 'Strength & Structure',
                                icon: Icons.fitness_center_rounded,
                                metricKeys: const [
                                  'Muscle Mass (kg)',
                                  'Lean Mass (kg)',
                                  'Bone Mass (kg)',
                                ],
                              ),
                              const SizedBox(height: 12),
                              _buildExpandableCategory(
                                id: 'metabolism',
                                categoryIndex: 2,
                                title: 'Metabolism & Reference',
                                icon: Icons.local_fire_department_rounded,
                                metricKeys: const [
                                  'BMR (kcal/day)',
                                  'Protein (kg)',
                                  'Standard Weight (kg)',
                                ],
                              ),
                              const SizedBox(height: 12),
                              _buildExpandableCategory(
                                id: 'classification',
                                categoryIndex: 3,
                                title: 'Weight & Classification',
                                icon: Icons.monitor_weight_rounded,
                                metricKeys: const [
                                  'BMI',
                                  'Obesity Levels',
                                  'Body Type',
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    // D. Bottom CTA
                    if (_showResults) ...[
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 94,
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.85),
                                  Colors.black,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 20,
                        right: 20,
                        bottom: 14,
                        child: _buildStaggeredReveal(
                          begin: 0.45,
                          end: 0.78,
                          beginOffset: const Offset(0.0, 0.18),
                          child: LiquidGlassPlanButton(
                            label: 'GET STARTED WITH AI PLAN',
                            useZenDots: false,
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => FitnessGoalScreen(
                                    gender: _fetchedGender,
                                    weight: _fetchedWeight!,
                                    height: _fetchedHeight!,
                                    age: _fetchedAge!,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildAnalysisSummaryCard() {
    final bmi = _results['BMI']?.toString() ?? 'N/A';
    final bodyFat = _results['Body Fat Rate (%)']?.toString() ?? 'N/A';
    final muscle = _results['Muscle Mass (kg)']?.toString() ?? 'N/A';
    final bmr = _results['BMR (kcal/day)']?.toString() ?? 'N/A';
    final safeHeight = (_fetchedHeight ?? 172.0).round();
    final safeWeight = _fetchedWeight ?? 68.0;
    final safeAge = (_fetchedAge ?? 25.0).round();

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          key: const ValueKey<String>('body_analysis_summary_card'),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF23150B).withValues(alpha: 0.78),
                const Color(0xFF0E0E13).withValues(alpha: 0.94),
              ],
            ),
            border: Border.all(
              color: Colors.orange.shade400.withValues(alpha: 0.34),
              width: 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.orange.shade900.withValues(alpha: 0.16),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Colors.orange.shade500.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      size: 16,
                      color: Colors.orange.shade300,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Body Analysis Summary',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '$_fetchedGender • Height $safeHeight cm • Age $safeAge',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: Colors.white54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildWeightHighlightTile(safeWeight),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final textScale =
                      MediaQuery.textScalerOf(context).scale(14) / 14.0;
                  final compact =
                      constraints.maxWidth < 300 || textScale >= 1.3;
                  final itemWidth = compact
                      ? constraints.maxWidth
                      : (constraints.maxWidth - 10) / 2;

                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _buildStaggeredReveal(
                        begin: 0.14,
                        end: 0.40,
                        beginOffset: const Offset(-0.14, 0.0),
                        child: _summaryTile(
                          id: 'summary_tile_BMI',
                          label: 'BMI Index',
                          value: bmi,
                          unit: 'kg/m²',
                          subtitle: 'Tap for tier details',
                          targetMetricKey: 'BMI',
                          width: itemWidth,
                        ),
                      ),
                      _buildStaggeredReveal(
                        begin: 0.19,
                        end: 0.45,
                        beginOffset: const Offset(0.14, 0.0),
                        child: _summaryTile(
                          id: 'summary_tile_BodyFat',
                          label: 'Body Fat',
                          value: bodyFat,
                          unit: '%',
                          subtitle: 'Tap for fat profile',
                          targetMetricKey: 'Body Fat Rate (%)',
                          width: itemWidth,
                        ),
                      ),
                      _buildStaggeredReveal(
                        begin: 0.24,
                        end: 0.50,
                        beginOffset: const Offset(-0.14, 0.0),
                        child: _summaryTile(
                          id: 'summary_tile_MuscleMass',
                          label: 'Muscle Mass',
                          value: muscle,
                          unit: 'kg',
                          subtitle: 'Tap for muscle ratio',
                          targetMetricKey: 'Muscle Mass (kg)',
                          width: itemWidth,
                        ),
                      ),
                      _buildStaggeredReveal(
                        begin: 0.29,
                        end: 0.55,
                        beginOffset: const Offset(0.14, 0.0),
                        child: _summaryTile(
                          id: 'summary_tile_BMR',
                          label: 'Basal Burn',
                          value: bmr,
                          unit: 'kcal/d',
                          subtitle: 'Tap for daily energy',
                          targetMetricKey: 'BMR (kcal/day)',
                          width: itemWidth,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeightHighlightTile(double weightKg) {
    return Container(
      key: const ValueKey<String>('summary_weight_card'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.52),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Colors.orange.shade400.withValues(alpha: 0.34),
          width: 1.0,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: Colors.orange.shade500.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: Colors.orange.shade400.withValues(alpha: 0.30),
              ),
            ),
            child: CustomPaint(
              key: const ValueKey<String>('summary_weight_scale_visual'),
              painter: _WeighingScalePainter(
                accentColor: Colors.orange.shade300,
                plateColor: Colors.orange.shade500.withValues(alpha: 0.22),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CURRENT WEIGHT',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.0,
                    color: Colors.white54,
                  ),
                ),
                const SizedBox(height: 1),
                Wrap(
                  spacing: 5,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    Text(
                      weightKg.toStringAsFixed(1),
                      key: const ValueKey<String>('summary_weight_value'),
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.orange.shade300,
                        height: 1.15,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        'kg',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Semantics(
            button: true,
            label: 'Update weight',
            child: Tooltip(
              message: 'Update Weight',
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  key: const ValueKey<String>('edit_weight_button'),
                  borderRadius: BorderRadius.circular(11),
                  splashColor: Colors.orange.withValues(alpha: 0.20),
                  onTap: _openWeightEditor,
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.orange.shade500.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: Colors.orange.shade400.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Icon(
                      Icons.edit_rounded,
                      size: 17,
                      color: Colors.orange.shade300,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryTile({
    required String id,
    required String label,
    required String value,
    required String unit,
    required String subtitle,
    required String targetMetricKey,
    required double width,
  }) {
    final isSelected = _selectedSummaryKey == targetMetricKey;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return SizedBox(
      width: width,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: ValueKey<String>(id),
          borderRadius: BorderRadius.circular(14),
          splashColor: Colors.orange.withValues(alpha: 0.16),
          onTap: () => _navigateToMetric(targetMetricKey),
          child: AnimatedContainer(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? Colors.orange.shade900.withValues(alpha: 0.24)
                  : Colors.black.withValues(alpha: 0.46),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected
                    ? Colors.orange.shade400
                    : Colors.white.withValues(alpha: 0.10),
                width: isSelected ? 1.3 : 1.0,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: Colors.orange.shade600.withValues(alpha: 0.22),
                        blurRadius: 10,
                      ),
                    ]
                  : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.north_east_rounded,
                      size: 13,
                      color: isSelected
                          ? Colors.orange.shade300
                          : Colors.white38,
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Wrap(
                  spacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    Text(
                      value,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.orange.shade300,
                        height: 1.15,
                      ),
                    ),
                    if (unit.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 1),
                        child: Text(
                          unit,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: Colors.white54,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExpandableCategory({
    required String id,
    required int categoryIndex,
    required String title,
    required IconData icon,
    required List<String> metricKeys,
  }) {
    final isExpanded = _expandedCategories[id] ?? true;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final catStart = 0.26 + categoryIndex * 0.11;
    final catEnd = (catStart + 0.24).clamp(0.1, 1.0);
    final expandNonce = _categoryExpandNonce[id] ?? 0;

    return _buildStaggeredReveal(
      begin: catStart,
      end: catEnd,
      beginOffset: const Offset(0.0, 0.05),
      child: AnimatedContainer(
        key: ValueKey<String>('metric_category_$id'),
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 220),
        decoration: BoxDecoration(
          gradient: isExpanded
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF1A1109).withValues(alpha: 0.92),
                    const Color(0xFF0E0E13).withValues(alpha: 0.94),
                  ],
                )
              : null,
          color: isExpanded
              ? null
              : const Color(0xFF0B0B0F).withValues(alpha: 0.86),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isExpanded
                ? Colors.orange.shade400.withValues(alpha: 0.42)
                : Colors.white.withValues(alpha: 0.09),
            width: isExpanded ? 1.15 : 1.0,
          ),
        ),
        child: Column(
          children: [
            InkWell(
              key: ValueKey<String>('category_toggle_$id'),
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                setState(() {
                  final nextExpanded = !isExpanded;
                  _expandedCategories[id] = nextExpanded;
                  if (nextExpanded && _dashboardController.isCompleted) {
                    _categoryExpandNonce[id] =
                        (_categoryExpandNonce[id] ?? 0) + 1;
                  }
                });
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
                child: Row(
                  children: [
                    Container(
                      key: ValueKey<String>('category_icon_$id'),
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: Colors.orange.shade500.withValues(
                          alpha: isExpanded ? 0.22 : 0.11,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.orange.shade400.withValues(
                            alpha: isExpanded ? 0.48 : 0.20,
                          ),
                        ),
                      ),
                      child: Icon(
                        icon,
                        size: 17,
                        color: isExpanded
                            ? Colors.orange.shade300
                            : Colors.orange.shade200.withValues(alpha: 0.72),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isExpanded ? Colors.white : Colors.white70,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade500.withValues(
                          alpha: isExpanded ? 0.18 : 0.08,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${metricKeys.length}',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isExpanded
                              ? Colors.orange.shade200
                              : Colors.white54,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    AnimatedRotation(
                      turns: isExpanded ? 0.5 : 0.0,
                      duration: reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 220),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: isExpanded
                            ? Colors.orange.shade200
                            : Colors.white54,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (isExpanded)
              Container(
                margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                height: 0.8,
                color: Colors.orange.shade400.withValues(alpha: 0.16),
              ),
            AnimatedCrossFade(
              firstChild: const SizedBox(width: double.infinity, height: 0),
              secondChild: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final textScale =
                        MediaQuery.textScalerOf(context).scale(14) / 14.0;
                    final useSingleColumn =
                        constraints.maxWidth < 310 || textScale >= 1.25;
                    final cardWidth = useSingleColumn
                        ? constraints.maxWidth
                        : (constraints.maxWidth - 10) / 2;

                    return Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: List<Widget>.generate(metricKeys.length, (
                        mIdx,
                      ) {
                        final metricKey = metricKeys[mIdx];
                        final meta = _metricMeta(
                          metricKey,
                          _results[metricKey],
                        );
                        final isCardExpanded =
                            _expandedCardByCategory[id] == metricKey;

                        final cardStart =
                            0.30 + categoryIndex * 0.11 + mIdx * 0.045;
                        final cardEnd = (cardStart + 0.26).clamp(0.1, 1.0);
                        final arcStart = (cardStart + 0.07).clamp(0.0, 0.85);
                        final arcEnd = (arcStart + 0.24).clamp(0.1, 1.0);

                        final cardAnimation = _staggerInterval(
                          cardStart,
                          cardEnd,
                        );
                        final arcAnimation = _staggerInterval(arcStart, arcEnd);

                        final card = _ExpandableMetricCard(
                          key: _metricCardKeys[metricKey],
                          cardKey: ValueKey<String>('metric_card_$metricKey'),
                          title: metricKey,
                          valueText: _results[metricKey]?.toString() ?? 'N/A',
                          meta: meta,
                          width: cardWidth,
                          isExpanded: isCardExpanded,
                          isHighlighted: _selectedSummaryKey == metricKey,
                          reduceMotion: reduceMotion,
                          arcAnimation: arcAnimation,
                          expandReplayNonce: expandNonce,
                          onTap: () => _toggleMetricCard(id, metricKey),
                        );

                        if (reduceMotion) return card;

                        final slideOffset = mIdx.isEven
                            ? const Offset(-0.14, 0.0)
                            : const Offset(0.14, 0.0);

                        return FadeTransition(
                          opacity: cardAnimation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: slideOffset,
                              end: Offset.zero,
                            ).animate(cardAnimation),
                            child: card,
                          ),
                        );
                      }),
                    );
                  },
                ),
              ),
              crossFadeState: isExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 240),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpandableMetricCard extends StatelessWidget {
  final Key cardKey;
  final String title;
  final String valueText;
  final _MetricVisualMeta meta;
  final double width;
  final bool isExpanded;
  final bool isHighlighted;
  final bool reduceMotion;
  final Animation<double> arcAnimation;
  final int expandReplayNonce;
  final VoidCallback onTap;

  const _ExpandableMetricCard({
    super.key,
    required this.cardKey,
    required this.title,
    required this.valueText,
    required this.meta,
    required this.width,
    required this.isExpanded,
    required this.isHighlighted,
    required this.reduceMotion,
    required this.arcAnimation,
    required this.expandReplayNonce,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeBorder = isExpanded || isHighlighted;

    Widget buildGauge(double animFactor) {
      final centerOpacity = reduceMotion
          ? 1.0
          : ((animFactor - 0.15) / 0.65).clamp(0.0, 1.0);

      return SizedBox(
        width: 44,
        height: 44,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: const Size(44, 44),
              painter: ElectrifyingGaugePainter(
                progress: meta.progress * animFactor,
                strokeWidth: 4.5,
                glowWidth: 6.0,
              ),
            ),
            Opacity(
              opacity: centerOpacity,
              child: Padding(
                padding: const EdgeInsets.all(7),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    meta.ringText,
                    maxLines: 1,
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final Widget gaugeWidget = reduceMotion
        ? buildGauge(1.0)
        : expandReplayNonce > 0
        ? TweenAnimationBuilder<double>(
            key: ValueKey<String>('replay_${title}_$expandReplayNonce'),
            tween: Tween<double>(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 480),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => buildGauge(value),
          )
        : AnimatedBuilder(
            animation: arcAnimation,
            builder: (context, _) => buildGauge(arcAnimation.value),
          );

    return SizedBox(
      width: width,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: cardKey,
          borderRadius: BorderRadius.circular(14),
          splashColor: Colors.orange.withValues(alpha: 0.14),
          onTap: onTap,
          child: AnimatedContainer(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: activeBorder
                  ? const Color(0xFF1B120B).withValues(alpha: 0.90)
                  : Colors.black.withValues(alpha: 0.48),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: activeBorder
                    ? Colors.orange.shade400.withValues(alpha: 0.85)
                    : Colors.white.withValues(alpha: 0.09),
                width: activeBorder ? 1.25 : 1.0,
              ),
              boxShadow: activeBorder
                  ? [
                      BoxShadow(
                        color: Colors.orange.shade600.withValues(alpha: 0.18),
                        blurRadius: 12,
                      ),
                    ]
                  : null,
            ),
            child: AnimatedSize(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      gaugeWidget,
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                      height: 1.2,
                                    ),
                                  ),
                                ),
                                Icon(
                                  isExpanded
                                      ? Icons.keyboard_arrow_up_rounded
                                      : Icons.keyboard_arrow_down_rounded,
                                  size: 16,
                                  color: activeBorder
                                      ? Colors.orange.shade300
                                      : Colors.white38,
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Wrap(
                              spacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  valueText,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.orange.shade300,
                                  ),
                                ),
                                if (meta.unit.isNotEmpty)
                                  Text(
                                    meta.unit,
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      color: Colors.white54,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Icon(
                                  meta.icon,
                                  size: 11.5,
                                  color: Colors.orange.shade300.withValues(
                                    alpha: 0.85,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    meta.indicator,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.orange.shade200.withValues(
                                        alpha: 0.78,
                                      ),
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
                  if (isExpanded) ...[
                    const SizedBox(height: 10),
                    Container(
                      key: ValueKey<String>('metric_details_$title'),
                      width: double.infinity,
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.42),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.orange.shade400.withValues(alpha: 0.22),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            meta.description,
                            style: GoogleFonts.poppins(
                              fontSize: 10.5,
                              height: 1.35,
                              color: Colors.white70,
                            ),
                          ),
                          if (meta.referenceInfo != null) ...[
                            const SizedBox(height: 5),
                            Text(
                              meta.referenceInfo!,
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                height: 1.3,
                                fontWeight: FontWeight.w500,
                                color: Colors.orange.shade200.withValues(
                                  alpha: 0.85,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricVisualMeta {
  final IconData icon;
  final String unit;
  final String indicator;
  final double progress;
  final String ringText;
  final String description;
  final String? referenceInfo;

  const _MetricVisualMeta({
    required this.icon,
    required this.unit,
    required this.indicator,
    required this.progress,
    required this.ringText,
    required this.description,
    this.referenceInfo,
  });
}

class _WeighingScalePainter extends CustomPainter {
  final Color accentColor;
  final Color plateColor;

  const _WeighingScalePainter({
    required this.accentColor,
    required this.plateColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.08, h * 0.08, w * 0.84, h * 0.84),
      Radius.circular(w * 0.22),
    );
    canvas.drawRRect(bodyRect, Paint()..color = plateColor);
    canvas.drawRRect(
      bodyRect,
      Paint()
        ..color = accentColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Dial arc window near top center
    final dialRect = Rect.fromLTWH(w * 0.26, h * 0.20, w * 0.48, h * 0.26);
    canvas.drawRRect(
      RRect.fromRectAndRadius(dialRect, Radius.circular(w * 0.12)),
      Paint()
        ..color = accentColor.withValues(alpha: 0.25)
        ..style = PaintingStyle.fill,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.42),
        width: w * 0.34,
        height: h * 0.28,
      ),
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = accentColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );

    // Scale dial pointer & foot-pad lines
    canvas.drawLine(
      Offset(w * 0.50, h * 0.40),
      Offset(w * 0.60, h * 0.26),
      Paint()
        ..color = accentColor
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
    for (final x in [w * 0.30, w * 0.70]) {
      canvas.drawLine(
        Offset(x, h * 0.58),
        Offset(x, h * 0.78),
        Paint()
          ..color = accentColor.withValues(alpha: 0.75)
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WeighingScalePainter oldDelegate) =>
      oldDelegate.accentColor != accentColor ||
      oldDelegate.plateColor != plateColor;
}

class _WeightEditSheet extends StatefulWidget {
  final double currentWeight;
  final Future<void> Function(double updatedWeight) onSave;

  const _WeightEditSheet({required this.currentWeight, required this.onSave});

  @override
  State<_WeightEditSheet> createState() => _WeightEditSheetState();
}

class _WeightEditSheetState extends State<_WeightEditSheet> {
  static const double _minWeightKg = 20.0;
  static const double _maxWeightKg = 300.0;

  late final TextEditingController _controller;
  bool _isSaving = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.currentWeight.toStringAsFixed(1),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double? _validateWeight(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      _errorText = 'Please enter your weight in kg.';
      return null;
    }
    final parsed = double.tryParse(trimmed);
    if (parsed == null) {
      _errorText = 'Enter a valid numeric weight.';
      return null;
    }
    if (parsed <= 0) {
      _errorText = 'Weight must be greater than 0 kg.';
      return null;
    }
    if (parsed < _minWeightKg || parsed > _maxWeightKg) {
      _errorText =
          'Enter a realistic weight between ${_minWeightKg.toInt()} and ${_maxWeightKg.toInt()} kg.';
      return null;
    }
    _errorText = null;
    return double.parse(parsed.toStringAsFixed(1));
  }

  Future<void> _submit() async {
    if (_isSaving) return;

    final validated = _validateWeight(_controller.text);
    if (validated == null) {
      setState(() {});
      return;
    }

    setState(() {
      _errorText = null;
      _isSaving = true;
    });

    try {
      await widget.onSave(validated);
      if (mounted) Navigator.of(context).pop(validated);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorText = 'Unable to save weight right now. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, bottomInset + 16),
      child: Material(
        color: Colors.transparent,
        child: Container(
          key: const ValueKey<String>('weight_edit_sheet'),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF120E09),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.orange.shade400.withValues(alpha: 0.45),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.orange.shade900.withValues(alpha: 0.25),
                blurRadius: 28,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade500.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.orange.shade400.withValues(alpha: 0.35),
                      ),
                    ),
                    child: CustomPaint(
                      painter: _WeighingScalePainter(
                        accentColor: Colors.orange.shade300,
                        plateColor: Colors.orange.shade500.withValues(
                          alpha: 0.20,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Update Weight',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Current: ${widget.currentWeight.toStringAsFixed(1)} kg',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.white54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                key: const ValueKey<String>('weight_edit_input'),
                controller: _controller,
                enabled: !_isSaving,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.done,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]')),
                ],
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
                onChanged: (_) {
                  if (_errorText != null) {
                    setState(() => _errorText = null);
                  }
                },
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: 'New Weight',
                  labelStyle: GoogleFonts.poppins(color: Colors.white60),
                  suffixText: 'kg',
                  suffixStyle: GoogleFonts.poppins(
                    color: Colors.orange.shade300,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                  errorText: _errorText,
                  errorMaxLines: 2,
                  filled: true,
                  fillColor: Colors.black.withValues(alpha: 0.48),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: Colors.white.withValues(alpha: 0.16),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: Colors.orange.shade400.withValues(alpha: 0.32),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: Colors.orange.shade400,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey<String>('weight_edit_cancel'),
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white70,
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.18),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      key: const ValueKey<String>('weight_edit_save'),
                      onPressed: _isSaving ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange.shade500,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.black,
                              ),
                            )
                          : Text(
                              'Save',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ElectrifyingGaugePainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final double glowWidth;

  ElectrifyingGaugePainter({
    required this.progress,
    this.strokeWidth = 10,
    this.glowWidth = 12,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final inset = math.max(4.0, strokeWidth * 0.8);
    final radius = size.width / 2 - inset;

    // Background arc
    final bgPaint = Paint()
      ..color = Colors.grey.shade800
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 2,
      false,
      bgPaint,
    );

    // Glow effect
    final glowPaint = Paint()
      ..color = Colors.orange.shade600
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = glowWidth;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      glowPaint,
    );

    // Progress arc
    final progressPaint = Paint()
      ..shader = LinearGradient(
        colors: [Colors.orange.shade400, Colors.orange.shade800],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant ElectrifyingGaugePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.glowWidth != glowWidth;
}

class ZainAppLogo extends StatelessWidget {
  final double size;

  const ZainAppLogo({super.key, this.size = 34});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(
          color: Colors.orange.shade400.withValues(alpha: 0.45),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.shade700.withValues(alpha: 0.28),
            blurRadius: 12,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.26),
        child: Image.asset(
          'assets/icon/app_logo.png',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.orange.shade400, Colors.orange.shade800],
              ),
            ),
            child: Icon(
              Icons.fitness_center_rounded,
              color: Colors.white,
              size: size * 0.56,
            ),
          ),
        ),
      ),
    );
  }
}

class LiquidGlassPlanButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool useZenDots;
  final IconData? icon;
  final double iconSize;
  final String? semanticLabel;

  const LiquidGlassPlanButton({
    super.key,
    required this.onPressed,
    this.label = 'GET STARTED WITH AI PLAN',
    this.useZenDots = true,
    this.icon,
    this.iconSize = 28,
    this.semanticLabel,
  });

  @override
  State<LiquidGlassPlanButton> createState() => _LiquidGlassPlanButtonState();
}

class _LiquidGlassPlanButtonState extends State<LiquidGlassPlanButton> {
  bool _isPressed = false;
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(16);
    final isEnabled = widget.onPressed != null;
    final isActive = isEnabled && (_isPressed || _isHovered);

    Widget buttonBody = AnimatedScale(
      scale: _isPressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutCubic,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          boxShadow: isEnabled
              ? [
                  BoxShadow(
                    color: Colors.orange.shade800.withValues(
                      alpha: isActive ? 0.38 : 0.26,
                    ),
                    blurRadius: isActive ? 24 : 18,
                    spreadRadius: isActive ? 1.5 : 0.5,
                    offset: const Offset(0, 6),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.45),
                    blurRadius: 14,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: borderRadius,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: Stack(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 110),
                  decoration: BoxDecoration(
                    borderRadius: borderRadius,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.0, 0.22, 0.62, 1.0],
                      colors: isEnabled
                          ? [
                              Colors.white.withValues(
                                alpha: isActive ? 0.22 : 0.16,
                              ),
                              const Color(
                                0xFF23160D,
                              ).withValues(alpha: isActive ? 0.50 : 0.42),
                              Colors.black.withValues(
                                alpha: isActive ? 0.54 : 0.46,
                              ),
                              const Color(
                                0xFF2E1404,
                              ).withValues(alpha: isActive ? 0.50 : 0.42),
                            ]
                          : [
                              Colors.white.withValues(alpha: 0.06),
                              const Color(0xFF141418).withValues(alpha: 0.7),
                              Colors.black.withValues(alpha: 0.8),
                              const Color(0xFF141418).withValues(alpha: 0.7),
                            ],
                    ),
                    border: Border.all(
                      color: isEnabled
                          ? Color.lerp(
                              Colors.white,
                              Colors.orange.shade300,
                              0.45,
                            )!.withValues(alpha: isActive ? 0.52 : 0.34)
                          : Colors.white.withValues(alpha: 0.12),
                      width: 1.1,
                    ),
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      borderRadius: borderRadius,
                      splashColor: Colors.orange.withValues(alpha: 0.16),
                      highlightColor: Colors.orange.withValues(alpha: 0.08),
                      onHover: isEnabled
                          ? (hovered) {
                              if (_isHovered != hovered) {
                                setState(() => _isHovered = hovered);
                              }
                            }
                          : null,
                      onHighlightChanged: isEnabled
                          ? (pressed) {
                              if (_isPressed != pressed) {
                                setState(() => _isPressed = pressed);
                              }
                            }
                          : null,
                      onTap: widget.onPressed,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: widget.icon != null ? 14 : 16,
                        ),
                        child: Center(
                          child: widget.icon != null
                              ? AnimatedSlide(
                                  offset: Offset(
                                    _isPressed
                                        ? 0.18
                                        : (_isHovered ? 0.10 : 0.0),
                                    0.0,
                                  ),
                                  duration: const Duration(milliseconds: 140),
                                  curve: Curves.easeOutCubic,
                                  child: Icon(
                                    widget.icon,
                                    size: widget.iconSize,
                                    color: Colors.orange.shade500,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.75,
                                        ),
                                        blurRadius: 8,
                                      ),
                                      Shadow(
                                        color: Colors.orange.shade800
                                            .withValues(alpha: 0.55),
                                        blurRadius: 12,
                                      ),
                                    ],
                                  ),
                                )
                              : FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    widget.label,
                                    textAlign: TextAlign.center,
                                    style:
                                        (widget.useZenDots
                                        ? GoogleFonts.zenDots
                                        : GoogleFonts.poppins)(
                                          fontSize: widget.useZenDots ? 16 : 15,
                                          color: isEnabled
                                              ? Colors.orange.shade500
                                              : Colors.white38,
                                          fontWeight: FontWeight.bold,
                                          shadows: [
                                            Shadow(
                                              color: Colors.black.withValues(
                                                alpha: 0.75,
                                              ),
                                              blurRadius: 8,
                                            ),
                                            Shadow(
                                              color: Colors.orange.shade800
                                                  .withValues(alpha: 0.5),
                                              blurRadius: 12,
                                            ),
                                          ],
                                        ),
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Glossy top-edge specular highlight
                Positioned(
                  top: 0.8,
                  left: 16,
                  right: 16,
                  height: 1.2,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.white.withValues(alpha: 0.42),
                            Colors.orange.shade200.withValues(alpha: 0.35),
                            Colors.white.withValues(alpha: 0.42),
                            Colors.transparent,
                          ],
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
    );

    if (widget.semanticLabel != null) {
      buttonBody = Tooltip(
        message: widget.semanticLabel!,
        child: Semantics(
          button: true,
          label: widget.semanticLabel!,
          child: buttonBody,
        ),
      );
    }

    return buttonBody;
  }
}
