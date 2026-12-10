import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class InteractiveHeroLogo extends StatefulWidget {
  final String logoPath;
  final bool isDesktop;

  const InteractiveHeroLogo({
    super.key,
    required this.logoPath,
    required this.isDesktop,
  });

  @override
  State<InteractiveHeroLogo> createState() => _InteractiveHeroLogoState();
}

class _InteractiveHeroLogoState extends State<InteractiveHeroLogo>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _floatController;
  late AnimationController _shimmerController;
  late AnimationController _clickController;
  late AnimationController _particlesController;

  double _tiltX = 0.0;
  double _tiltY = 0.0;
  Offset _mousePos = Offset.zero;
  bool _isHovered = false;
  bool _isPressed = false;

  // Particle positions
  late final List<ParticleData> _particles;

  @override
  void initState() {
    super.initState();

    // 1. Organic Breathing Glow
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    // 2. Smooth Floating Levitation
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);

    // 3. Shimmer Sweep on Palm Leaves
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    // 4. Elastic Click / Tap Bounce
    _clickController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    // 5. Ambient Sparkle Particles
    _particlesController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    final rnd = math.Random(42);
    _particles = List.generate(12, (index) {
      final angle = (index / 12) * math.pi * 2 + rnd.nextDouble() * 0.4;
      final distance = 110.0 + rnd.nextDouble() * 120.0;
      final size = 3.0 + rnd.nextDouble() * 4.0;
      final speed = 0.6 + rnd.nextDouble() * 0.8;
      final isGold = index % 3 == 0;
      return ParticleData(
        baseAngle: angle,
        distance: distance,
        size: size,
        speed: speed,
        color: isGold
            ? const Color(0xFFF59E0B) // Golden Amber
            : const Color(0xFF10B981), // Vibrant Emerald
      );
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _floatController.dispose();
    _shimmerController.dispose();
    _clickController.dispose();
    _particlesController.dispose();
    super.dispose();
  }

  void _updateTiltFromPosition(Offset localPosition, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    setState(() {
      _mousePos = localPosition;
      // 3D Perspective Parallax Tilt
      _tiltX = ((localPosition.dy - centerY) / centerY).clamp(-1.0, 1.0) * -0.16;
      _tiltY = ((localPosition.dx - centerX) / centerX).clamp(-1.0, 1.0) * 0.16;
    });
  }

  void _onPointerHover(PointerEvent event, Size size) {
    _updateTiltFromPosition(event.localPosition, size);
  }

  void _onPointerEnter() {
    setState(() => _isHovered = true);
    _shimmerController.forward(from: 0.0);
  }

  void _onPointerExit() {
    setState(() {
      _tiltX = 0.0;
      _tiltY = 0.0;
      _isHovered = false;
      _mousePos = Offset.zero;
    });
  }

  void _onTapDown() {
    setState(() => _isPressed = true);
    _clickController.forward(from: 0.0);
    _shimmerController.forward(from: 0.0);
  }

  void _onTapUp() {
    setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final isShortLandscape =
        screenSize.width > screenSize.height && screenSize.height < 540;
    final double logoHeight = isShortLandscape
        ? (screenSize.height * 0.50).clamp(150.0, 220.0)
        : (widget.isDesktop ? 320.0 : 220.0);
    final double totalHeight = logoHeight + (widget.isDesktop ? 60 : 40);

    return Center(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, totalHeight);

          return MouseRegion(
            cursor: SystemMouseCursors.click,
            onEnter: (_) => _onPointerEnter(),
            onExit: (_) => _onPointerExit(),
            onHover: (e) => _onPointerHover(e, size),
            child: GestureDetector(
              onTapDown: (_) => _onTapDown(),
              onTapUp: (_) => _onTapUp(),
              onTapCancel: () => setState(() => _isPressed = false),
              onPanStart: (_) => _onPointerEnter(),
              onPanUpdate: (details) =>
                  _updateTiltFromPosition(details.localPosition, size),
              onPanEnd: (_) => _onPointerExit(),
              onPanCancel: () => _onPointerExit(),
              child: SizedBox(
                width: constraints.maxWidth,
                height: totalHeight,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    // 1. AURA 1: MULTI-LAYERED ORGANIC BREATHING EMERALD GLOW
                    AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) {
                        final pulse = _pulseController.value;
                        return Container(
                          width: widget.isDesktop ? 580 : 340,
                          height: widget.isDesktop ? 320 : 200,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                AppColors.primaryGreen.withAlpha(
                                    (_isHovered ? 45 : 22) + (pulse * 15).toInt()),
                                const Color(0xFF10B981).withAlpha(
                                    (_isHovered ? 28 : 12) + (pulse * 10).toInt()),
                                const Color(0xFFD97706).withAlpha(
                                    (_isHovered ? 16 : 6) + (pulse * 6).toInt()),
                                Colors.transparent,
                              ],
                              stops: const [0.0, 0.4, 0.7, 1.0],
                            ),
                          ),
                        );
                      },
                    ),

                    // 2. AURA 2: MAGNETIC CURSOR / TOUCH SPOTLIGHT
                    if (_isHovered && _mousePos != Offset.zero)
                      Positioned(
                        left: _mousePos.dx - 140,
                        top: _mousePos.dy - 140,
                        child: IgnorePointer(
                          child: Container(
                            width: 280,
                            height: 280,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  const Color(0xFF34D399).withAlpha(35),
                                  AppColors.primaryGreen.withAlpha(12),
                                  Colors.transparent,
                                ],
                                stops: const [0.0, 0.5, 1.0],
                              ),
                            ),
                          ),
                        ),
                      ),

                    // 3. AMBIENT FLOATING PARTICLES / SPARKLES
                    AnimatedBuilder(
                      animation: _particlesController,
                      builder: (context, child) {
                        final t = _particlesController.value;
                        return Stack(
                          alignment: Alignment.center,
                          children: _particles.map((p) {
                            final currentAngle = p.baseAngle + (t * p.speed * math.pi * 2);
                            final currentDist = p.distance + math.sin(t * math.pi * 4 + p.baseAngle) * 12.0;
                            final px = math.cos(currentAngle) * currentDist;
                            final py = math.sin(currentAngle) * (currentDist * 0.65);
                            final opacity = (0.35 + 0.45 * math.sin(t * math.pi * 2 + p.baseAngle)).clamp(0.0, 1.0);

                            return Transform.translate(
                              offset: Offset(px, py),
                              child: Container(
                                width: p.size,
                                height: p.size,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: p.color.withAlpha((opacity * (_isHovered ? 220 : 130)).toInt()),
                                  boxShadow: [
                                    BoxShadow(
                                      color: p.color.withAlpha(120),
                                      blurRadius: 6,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),

                    // 4. CLICK RIPPLE RING WAVE
                    AnimatedBuilder(
                      animation: _clickController,
                      builder: (context, child) {
                        if (_clickController.value == 0 || _clickController.value == 1.0) {
                          return const SizedBox.shrink();
                        }
                        final waveSize = _clickController.value * (widget.isDesktop ? 450.0 : 280.0);
                        final waveOpacity = (1.0 - _clickController.value).clamp(0.0, 1.0);

                        return Container(
                          width: waveSize,
                          height: waveSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF10B981).withAlpha((waveOpacity * 160).toInt()),
                              width: 2.5 * waveOpacity,
                            ),
                          ),
                        );
                      },
                    ),

                    // 5. THE PURE TRANSPARENT PALM LOGO WITH 3D TILT, LEVITATION, AND SHIMMER
                    AnimatedBuilder(
                      animation: Listenable.merge([_floatController, _clickController]),
                      builder: (context, child) {
                        final floatY = math.sin(_floatController.value * math.pi) * 8.0;

                        // Click spring scale bounce
                        double clickScale = 1.0;
                        if (_clickController.isAnimating) {
                          clickScale = 1.0 + math.sin(_clickController.value * math.pi) * 0.08;
                        } else if (_isPressed) {
                          clickScale = 0.94;
                        }

                        final currentScale = (_isHovered ? 1.07 : 1.0) * clickScale;

                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          curve: Curves.easeOutCubic,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.001) // 3D Perspective Depth
                            ..rotateX(_tiltX)
                            ..rotateY(_tiltY)
                            ..setTranslationRaw(
                              0.0,
                              (_isHovered ? -12.0 : 0.0) - floatY,
                              0.0,
                            ),
                          child: Transform.scale(
                            scale: currentScale,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // The crisp transparent palm logo
                                Image.asset(
                                  widget.logoPath,
                                  height: logoHeight,
                                  fit: BoxFit.contain,
                                  filterQuality: FilterQuality.high,
                                ),

                                // 6. GLINTING LIGHT SHEEN SWEEP ACROSS PALM FRONDS
                                AnimatedBuilder(
                                  animation: _shimmerController,
                                  builder: (context, child) {
                                    if (_shimmerController.value == 0 ||
                                        _shimmerController.value == 1.0) {
                                      return const SizedBox.shrink();
                                    }
                                    final sweepX = (_shimmerController.value * 2.4 - 0.7) * (logoHeight * 1.1);

                                    return IgnorePointer(
                                      child: ClipRect(
                                        child: SizedBox(
                                          width: logoHeight * 1.1,
                                          height: logoHeight,
                                          child: Transform.translate(
                                            offset: Offset(sweepX, 0),
                                            child: Transform.rotate(
                                              angle: 0.45,
                                              child: Container(
                                                width: 45,
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    colors: [
                                                      Colors.white.withAlpha(0),
                                                      Colors.white.withAlpha(110),
                                                      Colors.white.withAlpha(0),
                                                    ],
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
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class ParticleData {
  final double baseAngle;
  final double distance;
  final double size;
  final double speed;
  final Color color;

  ParticleData({
    required this.baseAngle,
    required this.distance,
    required this.size,
    required this.speed,
    required this.color,
  });
}
