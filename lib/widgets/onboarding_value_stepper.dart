import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Shared onboarding stepper (`−   <editable value> <unit>   +`) that preserves
/// field-specific bounds, increments, decimals, and keyboard validation across
/// onboarding pages.
class OnboardingValueStepper extends StatefulWidget {
  final double value;
  final double min;
  final double max;
  final double step;
  final String unit;
  final String semanticsPrefix;
  final bool allowDecimals;
  final int decimalPlaces;
  final TextEditingController? controller;
  final Key? inputKey;
  final ValueChanged<double> onChanged;
  final bool compact;

  const OnboardingValueStepper({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.unit,
    required this.semanticsPrefix,
    required this.onChanged,
    this.allowDecimals = false,
    this.decimalPlaces = 1,
    this.controller,
    this.inputKey,
    this.compact = false,
  });

  @override
  State<OnboardingValueStepper> createState() => _OnboardingValueStepperState();
}

class _OnboardingValueStepperState extends State<OnboardingValueStepper> {
  late TextEditingController _controller;
  late bool _ownsController;
  late final FocusNode _focusNode;
  late double _committedValue;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _committedValue = widget.value.clamp(widget.min, widget.max).toDouble();
    _controller =
        widget.controller ??
        TextEditingController(text: _formatValue(_committedValue));
    if (!_ownsController) {
      _controller.text = _formatValue(_committedValue);
    }
    _focusNode = FocusNode()..addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant OnboardingValueStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      if (_ownsController) {
        _controller.dispose();
      }
      _ownsController = widget.controller == null;
      _controller =
          widget.controller ??
          TextEditingController(text: _formatValue(_committedValue));
    }

    final next = widget.value.clamp(widget.min, widget.max).toDouble();
    if (next != _committedValue) {
      _committedValue = next;
      if (!_focusNode.hasFocus) {
        _controller.text = _formatValue(next);
      }
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  String _formatValue(double val) {
    if (!widget.allowDecimals) {
      return val.round().toString();
    }
    if ((val - val.roundToDouble()).abs() < 1e-6) {
      return val.round().toString();
    }
    return val.toStringAsFixed(widget.decimalPlaces);
  }

  double _normalizeValue(double val) {
    final clamped = val.clamp(widget.min, widget.max).toDouble();
    if (!widget.allowDecimals) {
      return clamped.roundToDouble();
    }
    final factor = _pow10(widget.decimalPlaces);
    return (clamped * factor).roundToDouble() / factor;
  }

  double _pow10(int exp) {
    double r = 1;
    for (int i = 0; i < exp; i++) {
      r *= 10;
    }
    return r;
  }

  void _handleFocusChange() {
    if (!_focusNode.hasFocus) {
      _commitInput();
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _stepBy(double delta) {
    if (_focusNode.hasFocus) {
      _commitInput();
      _focusNode.unfocus();
    }
    final next = _normalizeValue(_committedValue + delta);
    _committedValue = next;
    _controller.text = _formatValue(next);
    widget.onChanged(next);
  }

  void _commitInput([String? raw]) {
    final text = (raw ?? _controller.text).trim();
    final parsed = widget.allowDecimals
        ? double.tryParse(text)
        : int.tryParse(text)?.toDouble();

    if (parsed == null || parsed.isNaN || parsed.isInfinite) {
      _controller.text = _formatValue(_committedValue);
      return;
    }

    final safe = _normalizeValue(parsed);
    _committedValue = safe;
    final formatted = _formatValue(safe);
    _controller.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
    if (safe != widget.value) {
      widget.onChanged(safe);
    }
  }

  Widget _buildStepperButton({
    required IconData icon,
    required String semanticsLabel,
    required bool dimmed,
    required double width,
    required double height,
    required double iconSize,
    required VoidCallback onTap,
  }) {
    final radius = height < 36 ? 11.0 : 14.0;
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: Material(
        color: const Color(0x3D000000),
        borderRadius: BorderRadius.circular(radius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          child: Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: Colors.white.withValues(alpha: dimmed ? 0.16 : 0.32),
              ),
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              color: dimmed ? Colors.white38 : Colors.white,
              size: iconSize,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final atMin = _committedValue <= widget.min + 1e-6;
    final atMax = _committedValue >= widget.max - 1e-6;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 280.0;
        final compact = widget.compact || maxWidth < 195;
        final veryCompact = maxWidth < 145;

        final buttonWidth = veryCompact ? 30.0 : (compact ? 35.0 : 42.0);
        final buttonHeight = veryCompact
            ? 32.0
            : (widget.compact ? 34.0 : (compact ? 36.0 : 40.0));
        final iconSize = veryCompact ? 16.0 : (compact ? 18.0 : 20.0);
        final horizontalPadding = veryCompact ? 3.0 : (compact ? 6.0 : 10.0);
        final minFieldWidth = veryCompact ? 18.0 : (compact ? 24.0 : 32.0);
        final maxFieldWidth = veryCompact ? 56.0 : (compact ? 70.0 : 88.0);
        final valueFontSize = veryCompact ? 14.0 : (compact ? 15.0 : 16.0);
        final unitFontSize = veryCompact ? 12.0 : (compact ? 13.5 : 15.0);
        final unitGap = veryCompact ? 2.0 : 4.0;

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildStepperButton(
              icon: Icons.remove,
              semanticsLabel: 'Decrease ${widget.semanticsPrefix}',
              dimmed: atMin,
              width: buttonWidth,
              height: buttonHeight,
              iconSize: iconSize,
              onTap: () => _stepBy(-widget.step),
            ),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _focusNode.requestFocus(),
                child: Center(
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: _focusNode.hasFocus
                              ? Colors.white70
                              : Colors.white54,
                          width: 1.3,
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Flexible(
                          child: IntrinsicWidth(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minWidth: minFieldWidth,
                                maxWidth: maxFieldWidth,
                              ),
                              child: TextField(
                                key: widget.inputKey,
                                controller: _controller,
                                focusNode: _focusNode,
                                keyboardType: widget.allowDecimals
                                    ? const TextInputType.numberWithOptions(
                                        decimal: true,
                                      )
                                    : TextInputType.number,
                                textInputAction: TextInputAction.done,
                                textAlign: TextAlign.center,
                                inputFormatters: [
                                  widget.allowDecimals
                                      ? FilteringTextInputFormatter.allow(
                                          RegExp(r'^\d*\.?\d*'),
                                        )
                                      : FilteringTextInputFormatter.digitsOnly,
                                ],
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: valueFontSize,
                                  fontWeight: FontWeight.w600,
                                ),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(
                                    vertical: 2,
                                  ),
                                ),
                                onSubmitted: (val) {
                                  _commitInput(val);
                                  _focusNode.unfocus();
                                },
                                onEditingComplete: () {
                                  _commitInput();
                                  _focusNode.unfocus();
                                },
                                onTapOutside: (_) {
                                  if (_focusNode.hasFocus) {
                                    _commitInput();
                                    _focusNode.unfocus();
                                  }
                                },
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: unitGap),
                        Flexible(
                          child: Text(
                            widget.unit,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            softWrap: false,
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: unitFontSize,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            _buildStepperButton(
              icon: Icons.add,
              semanticsLabel: 'Increase ${widget.semanticsPrefix}',
              dimmed: atMax,
              width: buttonWidth,
              height: buttonHeight,
              iconSize: iconSize,
              onTap: () => _stepBy(widget.step),
            ),
          ],
        );
      },
    );
  }
}
