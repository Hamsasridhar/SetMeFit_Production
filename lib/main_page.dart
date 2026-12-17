import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'aiplanpages/body_results_screen.dart';
import 'pages/calculator_ui.dart';
import 'pages/home_page.dart';
import 'pages/user_profile.dart';
import 'providers/home_provider.dart';

// ─── Per-tab accent colours (iOS/macOS palette) ───────────────────────────────
const Color _kBlue   = Color(0xFF168BFF); // Home
const Color _kPurple = Color(0xFFA855F7); // AI Plan
const Color _kGreen  = Color(0xFF22C55E); // Calculator
const Color _kOrange = Color(0xFFF59E0B); // Profile

// ─── Layout constants ─────────────────────────────────────────────────────────
const double _kNavH         = 82.0;
const double _kNavSideGap   = 20.0;
const double _kNavBottomGap = 20.0;
const double _kBarRadius    = 24.0;
const double _kSelRadius    = 16.0;
const double _kPillH        = 58.0;
const double _kIconSize     = 25.0;
const Duration _kPillDur    = Duration(milliseconds: 400);

// ─── Data model ───────────────────────────────────────────────────────────────
class _NavItem {
  final IconData icon;
  final String label;
  final Color color;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.color,
  });
}

class MainPage extends ConsumerStatefulWidget {
  const MainPage({super.key});

  @override
  ConsumerState<MainPage> createState() => _MainPageState();
}

class _MainPageState extends ConsumerState<MainPage>
    with TickerProviderStateMixin {
  int _selectedIndex = 0;

  late final List<AnimationController> _bounceControllers;
  late final List<Animation<double>> _bounceAnimations;
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  static const List<_NavItem> _items = [
    _NavItem(icon: Icons.home_rounded, label: 'Home', color: _kBlue),
    _NavItem(
      icon: Icons.auto_awesome_rounded,
      label: 'AI Plan',
      color: _kPurple,
    ),
    _NavItem(
      icon: Icons.calculate_rounded,
      label: 'Calculator',
      color: _kGreen,
    ),
    _NavItem(icon: Icons.person_rounded, label: 'Profile', color: _kOrange),
  ];

  final List<Widget> _pages = const [
    HomePage(),
    BodyResultsScreen(),
    CalculatorHome(),
    UserProfilePage(),
  ];

  @override
  void initState() {
    super.initState();

    _bounceControllers = List.generate(
      _items.length,
      (_) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 110),
      ),
    );

    _bounceAnimations = _bounceControllers
        .map(
          (controller) => Tween<double>(begin: 1.0, end: 0.86).animate(
            CurvedAnimation(parent: controller, curve: Curves.easeOut),
          ),
        )
        .toList();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      value: 1.0,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.65, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    for (final controller in _bounceControllers) {
      controller.dispose();
    }
    _fadeController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _onTap(int index) async {
    if (index == _selectedIndex) return;

    HapticFeedback.selectionClick();
    _bounceControllers[index]
        .forward()
        .then((_) => _bounceControllers[index].reverse());

    await _fadeController.reverse();
    if (!mounted) return;

    setState(() => _selectedIndex = index);
    _fadeController.forward();

    if (index == 0) {
      ref.read(homeProvider.notifier).loadWater();
    }
  }

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: Stack(
        children: [
          Positioned.fill(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: _pages[_selectedIndex],
            ),
          ),
          Positioned(
            left: _kNavSideGap,
            right: _kNavSideGap,
            bottom: _kNavBottomGap + safeBottom,
            height: _kNavH,
            child: _GlassNavBar(
              items: _items,
              selectedIndex: _selectedIndex,
              bounceAnimations: _bounceAnimations,
              pulseAnimation: _pulseAnimation,
              onTap: _onTap,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Liquid Glass container shell (transparent interior, subtle glass edges) ───
class _LiquidGlassPill extends StatelessWidget {
  final Widget child;

  const _LiquidGlassPill({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.transparent,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_kBarRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 6,
            sigmaY: 6,
            tileMode: TileMode.clamp,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(_kBarRadius),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.22),
                width: 1.0,
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Subtle top glass edge reflection
                Positioned(
                  top: 0,
                  left: 18,
                  right: 18,
                  child: IgnorePointer(
                    child: Container(
                      height: 1.2,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.white.withValues(alpha: 0.45),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // Subtle bottom glass edge reflection
                Positioned(
                  bottom: 0,
                  left: 24,
                  right: 24,
                  child: IgnorePointer(
                    child: Container(
                      height: 1.0,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.white.withValues(alpha: 0.16),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Glass bar + sliding selection pill + tabs ────────────────────────────────
class _GlassNavBar extends StatelessWidget {
  final List<_NavItem> items;
  final int selectedIndex;
  final List<Animation<double>> bounceAnimations;
  final Animation<double> pulseAnimation;
  final ValueChanged<int> onTap;

  const _GlassNavBar({
    required this.items,
    required this.selectedIndex,
    required this.bounceAnimations,
    required this.pulseAnimation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _LiquidGlassPill(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final itemWidth = constraints.maxWidth / items.length;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              _SlidingPill(
                selectedIndex: selectedIndex,
                itemWidth: itemWidth,
                barHeight: _kNavH,
              ),
              Row(
                children: List.generate(
                  items.length,
                  (i) => _NavTab(
                    item: items[i],
                    isActive: i == selectedIndex,
                    width: itemWidth,
                    bounce: bounceAnimations[i],
                    pulse: pulseAnimation,
                    onTap: () => onTap(i),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ─── Single sliding translucent grey selection pill ───────────────────────────
class _SlidingPill extends StatelessWidget {
  final int selectedIndex;
  final double itemWidth;
  final double barHeight;

  const _SlidingPill({
    required this.selectedIndex,
    required this.itemWidth,
    required this.barHeight,
  });

  @override
  Widget build(BuildContext context) {
    final pillW = (itemWidth - 12).clamp(54.0, 74.0);
    final pillLeft = selectedIndex * itemWidth + (itemWidth - pillW) / 2;
    final pillTop = (barHeight - _kPillH) / 2;
    final isHome = selectedIndex == 0;

    return AnimatedPositioned(
      duration: _kPillDur,
      curve: Curves.easeInOutCubic,
      left: pillLeft,
      top: pillTop,
      width: pillW,
      height: _kPillH,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeInOutCubic,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_kSelRadius),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withValues(alpha: isHome ? 0.24 : 0.18),
              Colors.white.withValues(alpha: isHome ? 0.11 : 0.08),
            ],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: isHome ? 0.34 : 0.26),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.white.withValues(alpha: isHome ? 0.16 : 0.09),
              blurRadius: isHome ? 14 : 10,
              blurStyle: BlurStyle.outer,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Individual tab (no per-tab background, no blue hover pop) ───────────────
class _NavTab extends StatelessWidget {
  final _NavItem item;
  final bool isActive;
  final double width;
  final Animation<double> bounce;
  final Animation<double> pulse;
  final VoidCallback onTap;

  const _NavTab({
    required this.item,
    required this.isActive,
    required this.width,
    required this.bounce,
    required this.pulse,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: width,
          height: _kNavH,
          child: ScaleTransition(
            scale: bounce,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                _AnimatedIcon(
                  icon: item.icon,
                  color: item.color,
                  size: _kIconSize,
                  isActive: isActive,
                  pulse: pulse,
                ),
                const SizedBox(height: 5),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeInOutCubic,
                  style: TextStyle(
                    color: isActive
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.85),
                    fontSize: isActive ? 11.5 : 10.5,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                    letterSpacing: isActive ? 0.25 : 0.1,
                    height: 1.0,
                    shadows: [
                      Shadow(
                        color: Colors.black.withValues(alpha: 0.50),
                        blurRadius: 6,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

// ─── Smoothly animated tab icon ───────────────────────────────────────────────
class _AnimatedIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final bool isActive;
  final Animation<double> pulse;

  const _AnimatedIcon({
    required this.icon,
    required this.color,
    required this.size,
    required this.isActive,
    required this.pulse,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: isActive ? 1.15 : 1.0,
      duration: _kPillDur,
      curve: Curves.easeInOutCubic,
      child: AnimatedOpacity(
        opacity: isActive ? 1.0 : 0.80,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeInOutCubic,
        child: AnimatedBuilder(
          animation: pulse,
          builder: (context, child) {
            return Icon(
              icon,
              size: size,
              color: isActive ? color : color.withValues(alpha: 0.82),
              shadows: isActive
                  ? [
                      Shadow(
                        color: color.withValues(alpha: 0.55 * pulse.value),
                        blurRadius: 12,
                      ),
                    ]
                  : [
                      Shadow(
                        color: Colors.black.withValues(alpha: 0.35),
                        blurRadius: 4,
                      ),
                    ],
            );
          },
        ),
      ),
    );
  }
}
