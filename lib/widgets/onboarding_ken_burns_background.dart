import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Mandatory 1-to-1 ordered background image mapping for the 9 SetMeFit
/// onboarding questionnaire pages (`step 1` through `step 9`).
const List<String> onboardingBackgrounds = [
  'assets/images/onboarding/running_fitness.webp',
  'assets/images/onboarding/yoga_wellness.webp',
  'assets/images/onboarding/sports_activity.webp',
  'assets/images/onboarding/blood_circulation.webp',
  'assets/images/onboarding/medical_vitals.webp',
  'assets/images/onboarding/heart_health.webp',
  'assets/images/onboarding/nutrition.webp',
  'assets/images/onboarding/sleep_wellness.webp',
  'assets/images/onboarding/tongue_health.webp',
];

const List<Alignment> _subjectAlignments = [
  Alignment(0.0, 0.02), // Page 1: running_fitness
  Alignment(0.0, 0.0), // Page 2: yoga_wellness
  Alignment(0.0, -0.15), // Page 3: sports_activity
  Alignment.center, // Page 4: blood_circulation
  Alignment(0.0, -0.1), // Page 5: medical_vitals
  Alignment(0.0, -0.05), // Page 6: heart_health
  Alignment(0.0, 0.1), // Page 7: nutrition
  Alignment(0.0, 0.0), // Page 8: sleep_wellness
  Alignment.center, // Page 9: tongue_health
];

/// Image-specific adaptive dark gradient overlay tuning so headings,
/// descriptions, and controls remain legible without over-darkening darker
/// artwork or washing out over bright focal spots.
class OnboardingGradientSpec {
  final AlignmentGeometry begin;
  final AlignmentGeometry end;
  final List<double> stops;
  final List<int> alphas;

  const OnboardingGradientSpec({
    this.begin = Alignment.topCenter,
    this.end = Alignment.bottomCenter,
    required this.stops,
    required this.alphas,
  });

  LinearGradient toLinearGradient() {
    return LinearGradient(
      begin: begin,
      end: end,
      stops: stops,
      colors: alphas.map((a) => Color.fromARGB(a, 6, 10, 18)).toList(),
    );
  }
}

/// Ordered 1-to-1 with [onboardingBackgrounds], all using a uniform 4-stop
/// structure (`top -> upper-mid -> lower-mid -> bottom`) for smooth `lerp` crossfades.
const List<OnboardingGradientSpec> onboardingGradientSpecs = [
  // 1. running_fitness.webp: lighter mid-band scrim so sunset clouds, palm trees & runner shine through frosted cards.
  OnboardingGradientSpec(
    stops: [0.0, 0.36, 0.68, 1.0],
    alphas: [0x8F, 0x26, 0x24, 0x82],
  ),
  // 2. yoga_wellness.webp: lighter mid-band scrim so misty mountains & silhouette remain crisp behind frosted glass.
  OnboardingGradientSpec(
    stops: [0.0, 0.36, 0.68, 1.0],
    alphas: [0x8C, 0x24, 0x20, 0x7A],
  ),
  // 3. sports_activity.webp: balances bright amber dusk sky and stadium lights.
  OnboardingGradientSpec(
    stops: [0.0, 0.36, 0.68, 1.0],
    alphas: [0xA8, 0x7A, 0x7D, 0xBD],
  ),
  // 4. blood_circulation.webp: deeper scrim to ensure contrast over bright pink/peach highlights.
  OnboardingGradientSpec(
    stops: [0.0, 0.36, 0.68, 1.0],
    alphas: [0xC2, 0x8F, 0x94, 0xC7],
  ),
  // 5. medical_vitals.webp: lighter center scrim so the glowing green ECG trace stays crisp.
  OnboardingGradientSpec(
    stops: [0.0, 0.36, 0.68, 1.0],
    alphas: [0x94, 0x4A, 0x52, 0xB3],
  ),
  // 6. heart_health.webp: balances the intense white smartphone spotlight cone across mid/lower frame.
  OnboardingGradientSpec(
    stops: [0.0, 0.36, 0.68, 1.0],
    alphas: [0x9E, 0x7D, 0x8A, 0xC2],
  ),
  // 7. nutrition.webp: strong scrim over bright ceramic bowl, legumes, and bright metal highlights.
  OnboardingGradientSpec(
    stops: [0.0, 0.36, 0.68, 1.0],
    alphas: [0xC7, 0x99, 0x9E, 0xCC],
  ),
  // 8. sleep_wellness.webp: tames glowing sun & circadian highlights near heading and upper cards.
  OnboardingGradientSpec(
    stops: [0.0, 0.36, 0.68, 1.0],
    alphas: [0xBD, 0x82, 0x6B, 0xB5],
  ),
  // 9. tongue_health.webp: stronger overall contrast over bright skin and pink tongue tones.
  OnboardingGradientSpec(
    stops: [0.0, 0.36, 0.68, 1.0],
    alphas: [0xC7, 0x9E, 0xA3, 0xCC],
  ),
];

/// Full-screen crossfading background image layer with a subtle cinematic
/// Ken Burns slow zoom (1.0x -> 1.08x over 7s, easing in/out forward & reverse).
///
/// Only the currently active slide advances its [AnimationController];
/// inactive slides pause cleanly without snapping back during crossfades, and
/// adjacent slide images (`index - 1`, `index`, `index + 1`) are precached
/// with display-density-aware decode sizing.
class OnboardingKenBurnsBackground extends StatefulWidget {
  final int currentPageIndex;
  final List<String> backgrounds;
  final Duration crossfadeDuration;
  final Duration zoomDuration;

  const OnboardingKenBurnsBackground({
    super.key,
    required this.currentPageIndex,
    this.backgrounds = onboardingBackgrounds,
    this.crossfadeDuration = const Duration(milliseconds: 400),
    this.zoomDuration = const Duration(seconds: 7),
  });

  @override
  State<OnboardingKenBurnsBackground> createState() =>
      _OnboardingKenBurnsBackgroundState();
}

class _OnboardingKenBurnsBackgroundState
    extends State<OnboardingKenBurnsBackground> {
  late final ValueNotifier<int> _activeIndexNotifier;
  final Set<String> _precachedKeys = <String>{};

  int get _safeIndex {
    if (widget.backgrounds.isEmpty) return 0;
    return widget.currentPageIndex.clamp(0, widget.backgrounds.length - 1);
  }

  @override
  void initState() {
    super.initState();
    _activeIndexNotifier = ValueNotifier<int>(_safeIndex);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _precacheAdjacent(_safeIndex);
  }

  @override
  void didUpdateWidget(covariant OnboardingKenBurnsBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextIndex = _safeIndex;
    if (_activeIndexNotifier.value != nextIndex) {
      _activeIndexNotifier.value = nextIndex;
      _precacheAdjacent(nextIndex);
    }
  }

  int? _decodeWidthFor(BuildContext context, int index) {
    // tongue_health.webp is 200x292 natively; avoid upscaling it in decode RAM.
    if (index == 8) return null;
    final mq = MediaQuery.maybeOf(context);
    if (mq == null || mq.size.width <= 0) return 900;
    final scaled = (mq.size.width * mq.devicePixelRatio * 1.08).round();
    return scaled.clamp(400, 1125);
  }

  ImageProvider _imageProviderFor(String assetPath, int? cacheWidth) {
    return ResizeImage.resizeIfNeeded(cacheWidth, null, AssetImage(assetPath));
  }

  void _precacheAdjacent(int index) {
    if (widget.backgrounds.isEmpty) return;
    final candidates = <int>{
      if (index - 1 >= 0) index - 1,
      index,
      if (index + 1 < widget.backgrounds.length) index + 1,
    };

    for (final idx in candidates) {
      final path = widget.backgrounds[idx];
      final decodeWidth = _decodeWidthFor(context, idx);
      final cacheKey = '$path@$decodeWidth';
      if (_precachedKeys.contains(cacheKey)) continue;
      _precachedKeys.add(cacheKey);

      precacheImage(_imageProviderFor(path, decodeWidth), context).catchError((
        _,
      ) {
        _precachedKeys.remove(cacheKey);
      });
    }
  }

  @override
  void dispose() {
    _activeIndexNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.backgrounds.isEmpty) {
      return const ColoredBox(color: Colors.black);
    }

    final safeIndex = _safeIndex;
    final assetPath = widget.backgrounds[safeIndex];
    final alignment = safeIndex < _subjectAlignments.length
        ? _subjectAlignments[safeIndex]
        : Alignment.center;
    final gradientSpec = safeIndex < onboardingGradientSpecs.length
        ? onboardingGradientSpecs[safeIndex]
        : onboardingGradientSpecs.first;
    final decodeWidth = _decodeWidthFor(context, safeIndex);

    return ColoredBox(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedSwitcher(
            duration: widget.crossfadeDuration,
            switchInCurve: Curves.easeInOut,
            switchOutCurve: Curves.easeInOut,
            layoutBuilder: (currentChild, previousChildren) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  ...previousChildren,
                  if (currentChild != null) currentChild,
                ],
              );
            },
            transitionBuilder: (child, animation) {
              return FadeTransition(opacity: animation, child: child);
            },
            child: _KenBurnsSlide(
              key: ValueKey<String>(assetPath),
              pageIndex: safeIndex,
              activeIndexListenable: _activeIndexNotifier,
              imageProvider: _imageProviderFor(assetPath, decodeWidth),
              alignment: alignment,
              zoomDuration: widget.zoomDuration,
            ),
          ),
          IgnorePointer(
            child: AnimatedContainer(
              duration: widget.crossfadeDuration,
              curve: Curves.easeInOut,
              decoration: BoxDecoration(
                gradient: gradientSpec.toLinearGradient(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KenBurnsSlide extends StatefulWidget {
  final int pageIndex;
  final ValueListenable<int> activeIndexListenable;
  final ImageProvider imageProvider;
  final Alignment alignment;
  final Duration zoomDuration;

  const _KenBurnsSlide({
    super.key,
    required this.pageIndex,
    required this.activeIndexListenable,
    required this.imageProvider,
    required this.alignment,
    required this.zoomDuration,
  });

  @override
  State<_KenBurnsSlide> createState() => _KenBurnsSlideState();
}

class _KenBurnsSlideState extends State<_KenBurnsSlide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.zoomDuration,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.08,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    widget.activeIndexListenable.addListener(_syncPlayback);
    _syncPlayback();
  }

  void _syncPlayback() {
    final isActive = widget.activeIndexListenable.value == widget.pageIndex;
    if (isActive) {
      if (!_controller.isAnimating) {
        _controller.repeat(reverse: true);
      }
    } else if (_controller.isAnimating) {
      // Pause at current scale during fade-out instead of jumping back to 1.0x.
      _controller.stop();
    }
  }

  @override
  void dispose() {
    widget.activeIndexListenable.removeListener(_syncPlayback);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              alignment: widget.alignment,
              child: child,
            );
          },
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWideViewport =
                  constraints.maxWidth > constraints.maxHeight * 0.78;
              final imageWidget = Image(
                image: widget.imageProvider,
                fit: isWideViewport ? BoxFit.contain : BoxFit.cover,
                alignment: widget.alignment,
                width: double.infinity,
                height: double.infinity,
                gaplessPlayback: true,
                filterQuality: FilterQuality.medium,
                errorBuilder: (_, __, ___) =>
                    const ColoredBox(color: Color(0xFF0A0E17)),
              );

              if (!isWideViewport) return imageWidget;

              // On wide web/desktop windows, softly blur the ambient backdrop
              // so it extends the warm sunset glow cleanly without a duplicate
              // sharp silhouette behind the centered portrait frame.
              return Stack(
                fit: StackFit.expand,
                children: [
                  ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                    child: Opacity(
                      opacity: 0.45,
                      child: Image(
                        image: widget.imageProvider,
                        fit: BoxFit.cover,
                        alignment: widget.alignment,
                        width: double.infinity,
                        height: double.infinity,
                        gaplessPlayback: true,
                        filterQuality: FilterQuality.low,
                        errorBuilder: (_, __, ___) =>
                            const ColoredBox(color: Color(0xFF0A0E17)),
                      ),
                    ),
                  ),
                  imageWidget,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
