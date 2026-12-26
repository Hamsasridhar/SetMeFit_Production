import 'package:flutter/material.dart';

/// Reusable onboarding feedback card that wraps existing card content and
/// plays subtle native animations when a valid selection is made or updated:
/// - Illuminates the card border with [accentColor] glow and fades smoothly back
/// - Reveals a single completion checkmark in the top-right corner via [ScaleTransition]
/// - Displays a compact appreciation message via [FadeTransition]
class MicroCelebrationCard extends StatefulWidget {
  final Widget child;
  final Object? selectedValue;
  final bool? isCompleted;
  final String? appreciationMessage;
  final Duration duration;
  final Duration borderGlowDuration;
  final bool animationsEnabled;
  final bool enableBorderGlow;
  final bool showCompletionIndicator;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry padding;
  final Color backgroundColor;
  final Color borderColor;
  final Color accentColor;
  final double borderRadius;
  final List<BoxShadow>? baseShadows;
  final IconData sparkleIcon;
  final EdgeInsetsGeometry appreciationPadding;
  final double appreciationFontSize;
  final int? appreciationMaxLines;
  final double checkmarkSize;
  final double sparkleIconSize;
  final double borderWidth;

  const MicroCelebrationCard({
    super.key,
    required this.child,
    this.selectedValue,
    this.isCompleted,
    this.appreciationMessage,
    this.duration = const Duration(milliseconds: 260),
    this.borderGlowDuration = const Duration(milliseconds: 700),
    this.animationsEnabled = true,
    this.enableBorderGlow = true,
    this.showCompletionIndicator = true,
    this.margin,
    this.padding = const EdgeInsets.all(16),
    this.backgroundColor = const Color(0xA60B111C),
    this.borderColor = const Color(0x3DFFFFFF),
    this.accentColor = Colors.lightBlueAccent,
    this.borderRadius = 22,
    this.baseShadows,
    this.sparkleIcon = Icons.auto_awesome,
    this.appreciationPadding = const EdgeInsets.only(top: 6),
    this.appreciationFontSize = 11.5,
    this.appreciationMaxLines,
    this.checkmarkSize = 20.0,
    this.sparkleIconSize = 13.0,
    this.borderWidth = 1.0,
  });

  static bool _hasValidValue(Object? value) {
    if (value == null) return false;
    if (value is String) return value.trim().isNotEmpty;
    return true;
  }

  @override
  State<MicroCelebrationCard> createState() => _MicroCelebrationCardState();
}

class _MicroCelebrationCardState extends State<MicroCelebrationCard>
    with TickerProviderStateMixin {
  late final AnimationController _glowController;
  late final AnimationController _completionController;
  late final AnimationController _messageController;

  late final Animation<double> _glowIntensity;
  late final Animation<double> _checkmarkScale;
  late final Animation<double> _messageOpacity;

  bool _reduceMotion = false;

  bool get _isCompleted =>
      widget.isCompleted ??
      MicroCelebrationCard._hasValidValue(widget.selectedValue);

  bool get _shouldAnimate => widget.animationsEnabled && !_reduceMotion;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: widget.borderGlowDuration,
    );
    _completionController = AnimationController(
      vsync: this,
      duration: widget.duration,
      value: _isCompleted ? 1.0 : 0.0,
    );
    _messageController = AnimationController(
      vsync: this,
      duration: widget.duration,
      value: _isCompleted ? 1.0 : 0.0,
    );

    _glowIntensity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 28,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 72,
      ),
    ]).animate(_glowController);

    _checkmarkScale = CurvedAnimation(
      parent: _completionController,
      curve: Curves.easeOutBack,
    );

    _messageOpacity = CurvedAnimation(
      parent: _messageController,
      curve: Curves.easeOut,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  @override
  void didUpdateWidget(covariant MicroCelebrationCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.duration != widget.duration) {
      _completionController.duration = widget.duration;
      _messageController.duration = widget.duration;
    }
    if (oldWidget.borderGlowDuration != widget.borderGlowDuration) {
      _glowController.duration = widget.borderGlowDuration;
    }

    final bool wasCompleted = oldWidget.isCompleted ??
        MicroCelebrationCard._hasValidValue(oldWidget.selectedValue);
    final bool nowCompleted = _isCompleted;
    final bool selectionChanged = oldWidget.selectedValue != widget.selectedValue;

    if (!nowCompleted) {
      _glowController.reset();
      _completionController.value = 0.0;
      _messageController.value = 0.0;
      return;
    }

    // Trigger animations only from state updates, never inside build().
    if (!wasCompleted || selectionChanged) {
      _triggerCelebration(wasAlreadyCompleted: wasCompleted);
    }
  }

  void _triggerCelebration({required bool wasAlreadyCompleted}) {
    if (!_shouldAnimate) {
      _glowController.value = 0.0;
      _completionController.value = 1.0;
      _messageController.value = 1.0;
      return;
    }

    if (widget.enableBorderGlow) {
      _glowController.forward(from: 0.0);
    }

    if (!wasAlreadyCompleted) {
      _completionController.forward(from: 0.0);
      _messageController.forward(from: 0.0);
    } else {
      // Replay subtle confirmation without creating duplicate indicators.
      _completionController.forward(from: 0.82);
      _messageController.forward(from: 0.45);
    }
  }

  @override
  void dispose() {
    _glowController.dispose();
    _completionController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool hasMessage =
        widget.appreciationMessage != null &&
        widget.appreciationMessage!.trim().isNotEmpty;
    final List<BoxShadow> restingShadows = widget.baseShadows ??
        const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ];

    return AnimatedBuilder(
      animation: _glowIntensity,
      builder: (context, innerContent) {
        final double glow = widget.enableBorderGlow ? _glowIntensity.value : 0.0;
        final Color currentBorderColor = Color.lerp(
              widget.borderColor,
              widget.accentColor,
              glow,
            ) ??
            widget.borderColor;
        final double currentBorderWidth = widget.borderWidth + (0.6 * glow);

        return Container(
          margin: widget.margin,
          padding: widget.padding,
          decoration: BoxDecoration(
            color: widget.backgroundColor,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: Border.all(
              color: currentBorderColor,
              width: currentBorderWidth,
            ),
            boxShadow: [
              ...restingShadows,
              if (glow > 0.01)
                BoxShadow(
                  color: widget.accentColor.withValues(alpha: 0.42 * glow),
                  blurRadius: 16.0 * glow,
                  spreadRadius: 1.5 * glow,
                ),
            ],
          ),
          child: innerContent,
        );
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              widget.child,
              if (_isCompleted && hasMessage)
                Padding(
                  key: const ValueKey<String>('micro_celebration_message'),
                  padding: widget.appreciationPadding,
                  child: FadeTransition(
                    opacity: _messageOpacity,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          widget.sparkleIcon,
                          size: widget.sparkleIconSize,
                          color: widget.accentColor,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            widget.appreciationMessage!,
                            maxLines: widget.appreciationMaxLines,
                            overflow: widget.appreciationMaxLines != null
                                ? TextOverflow.ellipsis
                                : null,
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: widget.appreciationFontSize,
                              fontWeight: FontWeight.w500,
                              height: 1.22,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          if (_isCompleted && widget.showCompletionIndicator)
            Positioned(
              top: 0,
              right: 0,
              child: ScaleTransition(
                scale: _checkmarkScale,
                child: AnimatedContainer(
                  key: const ValueKey<String>('micro_celebration_checkmark'),
                  duration: _shouldAnimate ? widget.duration : Duration.zero,
                  width: widget.checkmarkSize,
                  height: widget.checkmarkSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.accentColor.withValues(alpha: 0.22),
                    border: Border.all(
                      color: widget.accentColor,
                      width: 1.2,
                    ),
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: widget.checkmarkSize * 0.65,
                    color: widget.accentColor,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Reusable selection chip wrapper that pairs SetMeFit's existing
/// [AnimatedContainer] styling with a subtle [ScaleTransition] pulse when
/// selected, respecting reduced-motion settings.
class MicroCelebrationChip extends StatefulWidget {
  final bool isSelected;
  final VoidCallback onTap;
  final Widget child;
  final BoxDecoration decoration;
  final EdgeInsetsGeometry padding;
  final Duration duration;
  final bool animationsEnabled;

  const MicroCelebrationChip({
    super.key,
    required this.isSelected,
    required this.onTap,
    required this.child,
    required this.decoration,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    this.duration = const Duration(milliseconds: 240),
    this.animationsEnabled = true,
  });

  @override
  State<MicroCelebrationChip> createState() => _MicroCelebrationChipState();
}

class _MicroCelebrationChipState extends State<MicroCelebrationChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scaleController;
  late final Animation<double> _pulseScale;

  bool _reduceMotion = false;

  bool get _shouldAnimate => widget.animationsEnabled && !_reduceMotion;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _pulseScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.07)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.07, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 55,
      ),
    ]).animate(_scaleController);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  @override
  void didUpdateWidget(covariant MicroCelebrationChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _scaleController.duration = widget.duration;
    }

    if (!oldWidget.isSelected && widget.isSelected && _shouldAnimate) {
      _scaleController.forward(from: 0.0);
    } else if (!widget.isSelected) {
      _scaleController.reset();
    }
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: ScaleTransition(
        scale: _pulseScale,
        child: AnimatedContainer(
          duration: _shouldAnimate ? widget.duration : Duration.zero,
          curve: Curves.easeOutCubic,
          padding: widget.padding,
          decoration: widget.decoration,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Reusable pulse wrapper for numeric inputs or stepper controls that plays a
/// brief [ScaleTransition] when [triggerValue] transitions to a new non-null
/// committed value.
class MicroCelebrationPulse extends StatefulWidget {
  final Object? triggerValue;
  final Widget child;
  final Duration duration;
  final bool animationsEnabled;

  const MicroCelebrationPulse({
    super.key,
    required this.triggerValue,
    required this.child,
    this.duration = const Duration(milliseconds: 240),
    this.animationsEnabled = true,
  });

  @override
  State<MicroCelebrationPulse> createState() => _MicroCelebrationPulseState();
}

class _MicroCelebrationPulseState extends State<MicroCelebrationPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseScale;
  bool _reduceMotion = false;

  bool get _shouldAnimate => widget.animationsEnabled && !_reduceMotion;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _pulseScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.05)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.05, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 55,
      ),
    ]).animate(_pulseController);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  @override
  void didUpdateWidget(covariant MicroCelebrationPulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _pulseController.duration = widget.duration;
    }

    if (widget.triggerValue != null &&
        widget.triggerValue != oldWidget.triggerValue &&
        _shouldAnimate) {
      _pulseController.forward(from: 0.0);
    } else if (widget.triggerValue == null) {
      _pulseController.reset();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _pulseScale,
      child: widget.child,
    );
  }
}

/// Reusable text field wrapper that invokes [onCommit] only when editing is
/// committed (via keyboard submission or focus loss), never on each keystroke.
class CommitAwareTextField extends StatefulWidget {
  final Key? fieldKey;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final TextAlign textAlign;
  final InputDecoration decoration;
  final TextStyle? style;
  final ValueChanged<String> onCommit;

  const CommitAwareTextField({
    super.key,
    this.fieldKey,
    required this.controller,
    required this.keyboardType,
    required this.onCommit,
    this.textAlign = TextAlign.center,
    this.decoration = const InputDecoration(border: InputBorder.none),
    this.style,
  });

  @override
  State<CommitAwareTextField> createState() => _CommitAwareTextFieldState();
}

class _CommitAwareTextFieldState extends State<CommitAwareTextField> {
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode()..addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (!_focusNode.hasFocus) {
      widget.onCommit(widget.controller.text);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: widget.fieldKey,
      controller: widget.controller,
      focusNode: _focusNode,
      keyboardType: widget.keyboardType,
      textInputAction: TextInputAction.done,
      textAlign: widget.textAlign,
      decoration: widget.decoration,
      style: widget.style,
      onSubmitted: widget.onCommit,
    );
  }
}
