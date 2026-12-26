import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'body_results_screen.dart';

/// Hosts the AI Plan tab lifecycle: plays [ZainWelcomeScreen] automatically for
/// ~7 seconds on tab entry and transitions smoothly into [BodyResultsScreen]
/// without leaving [ZainWelcomeScreen] on the navigator back stack.
class AiPlanTabEntry extends StatefulWidget {
  final Duration welcomeDuration;

  const AiPlanTabEntry({
    super.key,
    this.welcomeDuration = const Duration(seconds: 7),
  });

  @override
  State<AiPlanTabEntry> createState() => _AiPlanTabEntryState();
}

class _AiPlanTabEntryState extends State<AiPlanTabEntry> {
  bool _showDashboard = false;

  void _handleWelcomeCompleted() {
    if (!mounted || _showDashboard) return;
    setState(() => _showDashboard = true);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return AnimatedSwitcher(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 480),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        if (reduceMotion) return child;
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.985, end: 1.0).animate(animation),
            child: child,
          ),
        );
      },
      child: _showDashboard
          ? const BodyResultsScreen(
              key: ValueKey<String>('ai_plan_body_results'),
            )
          : ZainWelcomeScreen(
              key: const ValueKey<String>('ai_plan_zain_welcome'),
              displayDuration: widget.welcomeDuration,
              onCompleted: _handleWelcomeCompleted,
            ),
    );
  }
}

/// Temporary, zero-button animated welcome transition for Zain AI that runs for
/// ~7 seconds before advancing cleanly to [BodyResultsScreen].
class ZainWelcomeScreen extends StatefulWidget {
  final Duration displayDuration;
  final VoidCallback? onCompleted;

  const ZainWelcomeScreen({
    super.key,
    this.displayDuration = const Duration(seconds: 7),
    this.onCompleted,
  });

  @override
  State<ZainWelcomeScreen> createState() => _ZainWelcomeScreenState();
}

class _ZainWelcomeScreenState extends State<ZainWelcomeScreen>
    with TickerProviderStateMixin {
  static const _goldAccent = Color(0xFFFBBF24);
  static const _warmAmber = Color(0xFFF59E0B);

  late final AnimationController _entranceController;
  late final AnimationController _ambientController;
  Timer? _autoAdvanceTimer;
  bool _hasCompleted = false;
  bool _reduceMotion = false;

  // Phase 1 (0-1s): Screen fade-in + branding + mascot scale/fade entrance
  late final Animation<double> _screenFade;
  late final Animation<double> _brandFade;
  late final Animation<double> _mascotFade;
  late final Animation<double> _mascotScale;

  // Phase 2 (1-3s): Subtle welcome sway + greeting card + greeting text lines
  late final Animation<double> _welcomeSway;
  late final Animation<double> _cardFade;
  late final Animation<Offset> _cardSlide;
  late final Animation<double> _line1Fade;
  late final Animation<Offset> _line1Slide;
  late final Animation<double> _line2Fade;
  late final Animation<Offset> _line2Slide;
  late final Animation<double> _line3Fade;
  late final Animation<Offset> _line3Slide;

  @override
  void initState() {
    super.initState();

    // 3000ms structured entrance covering 0-3 seconds cleanly.
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );

    // Subtle 3-7s idle glow, bottom golden wave drift, and gentle mascot float.
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );

    // 0.0s - 1.0s (intervals inside [0.0, 0.34])
    _screenFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.24, curve: Curves.easeOut),
    );
    _brandFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.05, 0.28, curve: Curves.easeOut),
    );
    _mascotFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.08, 0.34, curve: Curves.easeOut),
    );
    _mascotScale = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.08, 0.36, curve: Curves.easeOutBack),
      ),
    );

    // 1.0s - 3.0s (intervals inside [0.32, 0.96])
    _welcomeSway = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.32, 0.72, curve: Curves.easeInOutSine),
    );

    final cardCurve = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.34, 0.58, curve: Curves.easeOutCubic),
    );
    _cardFade = cardCurve;
    _cardSlide = Tween<Offset>(
      begin: const Offset(0, 0.14),
      end: Offset.zero,
    ).animate(cardCurve);

    final line1Curve = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.44, 0.68, curve: Curves.easeOutCubic),
    );
    _line1Fade = line1Curve;
    _line1Slide = Tween<Offset>(
      begin: const Offset(0, 0.20),
      end: Offset.zero,
    ).animate(line1Curve);

    final line2Curve = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.56, 0.80, curve: Curves.easeOutCubic),
    );
    _line2Fade = line2Curve;
    _line2Slide = Tween<Offset>(
      begin: const Offset(0, 0.18),
      end: Offset.zero,
    ).animate(line2Curve);

    final line3Curve = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.68, 0.94, curve: Curves.easeOutCubic),
    );
    _line3Fade = line3Curve;
    _line3Slide = Tween<Offset>(
      begin: const Offset(0, 0.18),
      end: Offset.zero,
    ).animate(line3Curve);

    _entranceController.addStatusListener((status) {
      if (status == AnimationStatus.completed &&
          !_reduceMotion &&
          mounted &&
          !_hasCompleted) {
        _ambientController.repeat(reverse: true);
      }
    });

    _entranceController.forward(from: 0.0);
    _autoAdvanceTimer = Timer(widget.displayDuration, _completeIntro);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (disableAnimations != _reduceMotion) {
      _reduceMotion = disableAnimations;
      if (_reduceMotion) {
        _ambientController.stop();
        _entranceController.value = 1.0;
      } else if (_entranceController.isCompleted &&
          !_ambientController.isAnimating &&
          !_hasCompleted) {
        _ambientController.repeat(reverse: true);
      }
    }
  }

  void _completeIntro() {
    if (!mounted || _hasCompleted) return;
    _hasCompleted = true;
    _autoAdvanceTimer?.cancel();
    _ambientController.stop();

    if (widget.onCompleted != null) {
      widget.onCompleted!();
    } else {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder<void>(
          transitionDuration: const Duration(milliseconds: 420),
          pageBuilder: (_, _, _) => const BodyResultsScreen(),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );
    }
  }

  @override
  void dispose() {
    _autoAdvanceTimer?.cancel();
    _entranceController.dispose();
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey<String>('zain_welcome_page'),
      backgroundColor: Colors.black,
      body: FadeTransition(
        opacity: _screenFade,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Premium black & warm golden backdrop
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.22),
                  radius: 1.35,
                  colors: [Color(0xFF201204), Color(0xFF0A0602), Colors.black],
                  stops: [0.0, 0.54, 1.0],
                ),
              ),
              child: SizedBox.expand(),
            ),

            // Soft golden ambient radial glow behind the mascot + bottom golden waves
            IgnorePointer(
              child: AnimatedBuilder(
                animation: _ambientController,
                builder: (context, _) {
                  final pulse = _reduceMotion ? 0.5 : _ambientController.value;
                  final glowAlpha = 0.20 + (0.10 * pulse);
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: const Alignment(0, -0.20),
                            radius: 0.78,
                            colors: [
                              _warmAmber.withValues(alpha: glowAlpha),
                              Colors.amber.shade900.withValues(
                                alpha: glowAlpha * 0.28,
                              ),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: CustomPaint(
                          size: const Size(double.infinity, 120),
                          painter: _GoldenBottomWavesPainter(
                            phase: pulse,
                            opacity: 0.55 + (0.25 * pulse),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final w = constraints.maxWidth;
                  final h = constraints.maxHeight;
                  final textScale =
                      (MediaQuery.textScalerOf(context).scale(14) / 14.0).clamp(
                        1.0,
                        1.4,
                      );
                  final isCompact = h < 560 || textScale >= 1.2;
                  final isNarrow = w < 345;

                  final horizontalMargin = isNarrow ? 14.0 : 22.0;
                  final topSpacing = isCompact ? 6.0 : 14.0;
                  final bottomSpacing = isCompact ? 12.0 : 28.0;

                  // Keep SetMeFit header crisp across small and large phones
                  final brandFontSize = (w * (isCompact ? 0.056 : 0.062)).clamp(
                    17.0,
                    24.0,
                  );

                  final headlineSize = (w * (isCompact ? 0.066 : 0.076)).clamp(
                    20.0,
                    30.0,
                  );
                  final bodySize = (w * (isCompact ? 0.041 : 0.047)).clamp(
                    13.0,
                    18.5,
                  );
                  final cardPadH = isNarrow ? 14.0 : 22.0;
                  final cardPadV = isCompact ? 12.0 : 18.0;

                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalMargin),
                    child: Column(
                      children: [
                        SizedBox(height: topSpacing),

                        // SetMeFit Branding Header (matching supplied mockup)
                        FadeTransition(
                          opacity: _brandFade,
                          child: _SetMeFitBrandHeader(
                            fontSize: brandFontSize,
                            goldColor: _goldAccent,
                          ),
                        ),

                        SizedBox(height: isCompact ? 4 : 10),

                        // Upper Zain Mascot Illustration (official tuxedo waving robot)
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, mascotBox) {
                              final availableSide = math.min(
                                mascotBox.maxHeight,
                                mascotBox.maxWidth * 0.94,
                              );
                              final mascotSide = availableSide.clamp(
                                120.0,
                                380.0,
                              );
                              return Center(
                                child: FadeTransition(
                                  opacity: _mascotFade,
                                  child: ScaleTransition(
                                    scale: _mascotScale,
                                    child: AnimatedBuilder(
                                      animation: Listenable.merge([
                                        _welcomeSway,
                                        _ambientController,
                                      ]),
                                      builder: (context, mascotChild) {
                                        if (_reduceMotion) return mascotChild!;
                                        // Gentle welcome sway during 1-3s wave phase
                                        final swayAngle =
                                            math.sin(
                                              _welcomeSway.value * math.pi * 2,
                                            ) *
                                            0.022;
                                        // Subtle low-cost ambient float & breath during 3-7s
                                        final floatY =
                                            -4.0 * _ambientController.value;
                                        final idleScale =
                                            1.0 +
                                            (0.014 * _ambientController.value);
                                        return Transform.translate(
                                          offset: Offset(0, floatY),
                                          child: Transform.rotate(
                                            angle: swayAngle,
                                            child: Transform.scale(
                                              scale: idleScale,
                                              child: mascotChild,
                                            ),
                                          ),
                                        );
                                      },
                                      child: SizedBox(
                                        width: mascotSide,
                                        height: mascotSide,
                                        child: AspectRatio(
                                          aspectRatio: 1.0,
                                          child: Image.asset(
                                            'assets/images/zain_mascot.png',
                                            key: const ValueKey<String>(
                                              'zain_mascot_image',
                                            ),
                                            fit: BoxFit.contain,
                                            errorBuilder: (_, _, _) =>
                                                DecoratedBox(
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: const Color(
                                                      0xFF14110B,
                                                    ),
                                                    border: Border.all(
                                                      color: _goldAccent
                                                          .withValues(
                                                            alpha: 0.4,
                                                          ),
                                                    ),
                                                  ),
                                                  child: const Icon(
                                                    Icons.smart_toy_rounded,
                                                    size: 64,
                                                    color: _goldAccent,
                                                  ),
                                                ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        SizedBox(height: isCompact ? 4 : 8),

                        // Rounded golden-bordered dark greeting card (ZERO buttons)
                        FadeTransition(
                          opacity: _cardFade,
                          child: SlideTransition(
                            position: _cardSlide,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(28),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(
                                  sigmaX: 12,
                                  sigmaY: 12,
                                ),
                                child: AnimatedBuilder(
                                  animation: _ambientController,
                                  builder: (context, cardContent) {
                                    final pulse = _reduceMotion
                                        ? 0.5
                                        : _ambientController.value;
                                    return Container(
                                      width: double.infinity,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: cardPadH,
                                        vertical: cardPadV,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(28),
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            const Color(
                                              0xFF160E04,
                                            ).withValues(alpha: 0.90),
                                            const Color(
                                              0xFF090603,
                                            ).withValues(alpha: 0.94),
                                          ],
                                        ),
                                        border: Border.all(
                                          color: _goldAccent.withValues(
                                            alpha: 0.42 + (0.20 * pulse),
                                          ),
                                          width: 1.25,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: _warmAmber.withValues(
                                              alpha: 0.14 + (0.10 * pulse),
                                            ),
                                            blurRadius: 24,
                                            spreadRadius: 1,
                                          ),
                                        ],
                                      ),
                                      child: cardContent,
                                    );
                                  },
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      FadeTransition(
                                        opacity: _line1Fade,
                                        child: SlideTransition(
                                          position: _line1Slide,
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text.rich(
                                              TextSpan(
                                                style: GoogleFonts.poppins(
                                                  fontSize: headlineSize,
                                                  fontWeight: FontWeight.w800,
                                                  fontStyle: FontStyle.italic,
                                                  color: Colors.white,
                                                  height: 1.15,
                                                ),
                                                children: const [
                                                  TextSpan(text: 'Heyy '),
                                                  TextSpan(
                                                    text: 'Buddy!',
                                                    style: TextStyle(
                                                      color: _goldAccent,
                                                    ),
                                                  ),
                                                  TextSpan(
                                                    text: ' 👋',
                                                    style: TextStyle(
                                                      fontStyle:
                                                          FontStyle.normal,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ),
                                      ),

                                      SizedBox(height: isCompact ? 8 : 12),

                                      // Subtle golden hairline divider matching mockup
                                      Container(
                                        width: math.min(w * 0.56, 220.0),
                                        height: 1.2,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Colors.transparent,
                                              _goldAccent.withValues(
                                                alpha: 0.72,
                                              ),
                                              Colors.transparent,
                                            ],
                                          ),
                                        ),
                                      ),

                                      SizedBox(height: isCompact ? 8 : 12),

                                      FadeTransition(
                                        opacity: _line2Fade,
                                        child: SlideTransition(
                                          position: _line2Slide,
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text.rich(
                                              TextSpan(
                                                style: GoogleFonts.poppins(
                                                  fontSize: bodySize,
                                                  fontWeight: FontWeight.w500,
                                                  color: Colors.white
                                                      .withValues(alpha: 0.94),
                                                  height: 1.35,
                                                ),
                                                children: const [
                                                  TextSpan(
                                                    text:
                                                        "I'm your AI Planner ",
                                                  ),
                                                  TextSpan(
                                                    text: 'Zain',
                                                    style: TextStyle(
                                                      color: _goldAccent,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ),
                                      ),

                                      SizedBox(height: isCompact ? 4 : 6),

                                      FadeTransition(
                                        opacity: _line3Fade,
                                        child: SlideTransition(
                                          position: _line3Slide,
                                          child: Semantics(
                                            label:
                                                "I'll be helping you with Health and Fitness",
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  child: Text(
                                                    "I'll be helping you with",
                                                    textAlign: TextAlign.center,
                                                    style: GoogleFonts.poppins(
                                                      fontSize: bodySize,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: Colors.white
                                                          .withValues(
                                                            alpha: 0.94,
                                                          ),
                                                      height: 1.32,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  child: Text(
                                                    'Health and Fitness 💪',
                                                    textAlign: TextAlign.center,
                                                    style: GoogleFonts.poppins(
                                                      fontSize: bodySize,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: _goldAccent,
                                                      height: 1.32,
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
                                ),
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: bottomSpacing),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetMeFitBrandHeader extends StatelessWidget {
  final double fontSize;
  final Color goldColor;

  const _SetMeFitBrandHeader({required this.fontSize, required this.goldColor});

  @override
  Widget build(BuildContext context) {
    final iconSize = fontSize * 1.15;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: goldColor.withValues(alpha: 0.38),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: CustomPaint(
                size: Size(iconSize * 1.45, iconSize * 0.92),
                painter: _HorizontalDumbbellPainter(color: goldColor),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'SetMeFit',
              style: GoogleFonts.poppins(
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Container(
          width: fontSize * 6.5,
          height: 1.5,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                goldColor.withValues(alpha: 0.85),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HorizontalDumbbellPainter extends CustomPainter {
  final Color color;

  const _HorizontalDumbbellPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final h = size.height;
    final w = size.width;
    final midY = h / 2;

    // Horizontal center bar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w / 2, midY),
          width: w * 0.46,
          height: h * 0.18,
        ),
        Radius.circular(h * 0.09),
      ),
      paint,
    );

    // Outer & inner plates on left and right matching mockup emblem
    for (final sign in [-1.0, 1.0]) {
      final innerX = w / 2 + sign * (w * 0.25);
      final outerX = w / 2 + sign * (w * 0.37);
      final tipX = w / 2 + sign * (w * 0.46);

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(innerX, midY),
            width: w * 0.09,
            height: h * 0.88,
          ),
          Radius.circular(h * 0.12),
        ),
        paint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(outerX, midY),
            width: w * 0.08,
            height: h * 0.64,
          ),
          Radius.circular(h * 0.10),
        ),
        paint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(tipX, midY),
            width: w * 0.055,
            height: h * 0.34,
          ),
          Radius.circular(h * 0.08),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HorizontalDumbbellPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _GoldenBottomWavesPainter extends CustomPainter {
  final double phase;
  final double opacity;

  const _GoldenBottomWavesPainter({required this.phase, required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    final shift = (phase - 0.5) * 14.0;

    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0)
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          const Color(0xFFF59E0B).withValues(alpha: opacity * 0.45),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final primaryPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          const Color(
            0xFFFBBF24,
          ).withValues(alpha: (opacity + 0.18).clamp(0.0, 1.0)),
          const Color(0xFFF59E0B).withValues(alpha: opacity),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final secondaryPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          const Color(
            0xFFFDE68A,
          ).withValues(alpha: (opacity * 0.85).clamp(0.0, 1.0)),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path1 = Path()
      ..moveTo(0, size.height * 0.52)
      ..cubicTo(
        size.width * 0.28,
        size.height * 0.18 + shift,
        size.width * 0.72,
        size.height * 0.82 - shift,
        size.width,
        size.height * 0.36,
      );

    final path2 = Path()
      ..moveTo(0, size.height * 0.70)
      ..cubicTo(
        size.width * 0.32,
        size.height * 0.88 - shift * 0.6,
        size.width * 0.66,
        size.height * 0.24 + shift * 0.6,
        size.width,
        size.height * 0.60,
      );

    canvas.drawPath(path1, glowPaint);
    canvas.drawPath(path1, primaryPaint);
    canvas.drawPath(path2, secondaryPaint);
  }

  @override
  bool shouldRepaint(covariant _GoldenBottomWavesPainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.opacity != opacity;
}
