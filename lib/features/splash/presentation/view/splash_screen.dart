import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../home/presentation/view/home_screen.dart';
import '../../../onboarding/presentation/view/onboarding_screen.dart';

const Color _gold = Color(0xFFC5A15B);
const Color _deepGreen = Color(0xFF0B382D);
const Color _emerald = Color(0xFF1E8A66);

class SplashScreen extends StatefulWidget {
  final ThemeController themeController;

  const SplashScreen({super.key, required this.themeController});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _animationController;
  late final AnimationController _pulse;
  late final AnimationController _spin;
  late final AnimationController _loader;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..forward();

    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);

    _spin = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();

    _loader = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..forward();

    Future.delayed(const Duration(seconds: 3), () async {
      if (!mounted) return;

      final prefs = await SharedPreferences.getInstance();

      final onboardingCompleted =
          prefs.getBool('onboarding_completed') ?? false;

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => onboardingCompleted
              ? HomeScreen(themeController: widget.themeController)
              : OnboardingScreen(themeController: widget.themeController),
        ),
      );
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _pulse.dispose();
    _spin.dispose();
    _loader.dispose();
    super.dispose();
  }

  Animation<double> _interval(double begin, double end) {
    return _animationController.drive(
      CurveTween(curve: Interval(begin, end, curve: Curves.easeOutCubic)),
    );
  }

  Widget _stagger(double begin, double end, Widget child, {double dy = 22}) {
    final anim = _interval(begin, end);

    return AnimatedBuilder(
      animation: anim,
      child: child,
      builder: (context, c) {
        return Opacity(
          opacity: anim.value,
          child: Transform.translate(
            offset: Offset(0, dy * (1 - anim.value)),
            child: c,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Color(0xFF1B7A5C), Color(0xFF0F5240), Color(0xFF06241D)],
            stops: [0, 0.55, 1],
          ),
        ),
        child: Stack(
          children: [
            // Geometric pattern
            Positioned.fill(
              child: CustomPaint(
                painter: _PatternPainter(_gold.withValues(alpha: 0.07)),
              ),
            ),
            // Vignette so the center stays clean
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: 0.8,
                    colors: [
                      _deepGreen.withValues(alpha: 0.9),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(top: -100, right: -80, child: _buildCircle(250)),
            Positioned(bottom: -120, left: -90, child: _buildCircle(280)),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _stagger(0, 0.6, _buildLogo(), dy: 0),
                  const SizedBox(height: 26),
                  _stagger(
                    0.25,
                    0.8,
                    ShaderMask(
                      shaderCallback: (rect) => const LinearGradient(
                        colors: [Colors.white, Color(0xFFF1D9A0)],
                      ).createShader(rect),
                      child: const Text(
                        'أذكاري',
                        style: TextStyle(
                          fontSize: 46,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _stagger(
                    0.4,
                    0.9,
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _goldLine(),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'رفيقك في ذكر الله',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                        _goldLine(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 46),
                  _stagger(0.55, 1, _buildLoader()),
                ],
              ),
            ),
            Positioned(
              bottom: 38,
              left: 0,
              right: 0,
              child: FadeTransition(
                opacity: _interval(0.6, 1),
                child: const Column(
                  children: [
                    Icon(Icons.auto_awesome, color: _gold, size: 16),
                    SizedBox(height: 8),
                    Text(
                      'اللهم اجعل ألسنتنا عامرة بذكرك',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo() {
    final scale = Tween<double>(begin: 0.6, end: 1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0, 0.6, curve: Curves.easeOutBack),
      ),
    );

    return ScaleTransition(
      scale: scale,
      child: SizedBox(
        width: 190,
        height: 190,
        child: AnimatedBuilder(
          animation: Listenable.merge([_pulse, _spin]),
          builder: (context, _) {
            final glow = 0.10 + 0.14 * _pulse.value;

            return Stack(
              alignment: Alignment.center,
              children: [
                // Pulsing glow
                Container(
                  width: 170 + 16 * _pulse.value,
                  height: 170 + 16 * _pulse.value,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        _gold.withValues(alpha: glow * 1.6),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                // Rotating ornament ring
                Transform.rotate(
                  angle: _spin.value * 2 * math.pi,
                  child: CustomPaint(
                    size: const Size(184, 184),
                    painter: _OrnamentRingPainter(
                      _gold.withValues(alpha: 0.75),
                    ),
                  ),
                ),
                // Core
                Container(
                  width: 124,
                  height: 124,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [_emerald, _deepGreen],
                    ),
                    border: Border.all(color: AppColors.lightGold, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.35),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.mosque_rounded,
                    size: 62,
                    color: AppColors.lightGold,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildLoader() {
    return AnimatedBuilder(
      animation: _loader,
      builder: (context, _) {
        final value = Curves.easeInOut.transform(_loader.value);

        return Container(
          width: 120,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: AlignmentDirectional.centerStart,
          child: FractionallySizedBox(
            widthFactor: value.clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_gold, Color(0xFFF1D9A0)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _goldLine() {
    return Container(
      width: 28,
      height: 1,
      color: _gold.withValues(alpha: 0.7),
    );
  }

  Widget _buildCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: _gold.withValues(alpha: 0.12),
          width: 1.5,
        ),
      ),
    );
  }
}

class _PatternPainter extends CustomPainter {
  final Color color;

  const _PatternPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    const step = 44.0;
    const r = step * 0.4;

    for (double y = 0; y < size.height + step; y += step) {
      for (double x = 0; x < size.width + step; x += step) {
        final rect = Rect.fromCenter(
          center: Offset.zero,
          width: r * 2,
          height: r * 2,
        );
        canvas.save();
        canvas.translate(x, y);
        canvas.drawRect(rect, paint);
        canvas.rotate(math.pi / 4);
        canvas.drawRect(rect, paint);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PatternPainter old) => old.color != color;
}

class _OrnamentRingPainter extends CustomPainter {
  final Color color;

  const _OrnamentRingPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 6;

    final ring = Paint()
      ..color = color.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(center, radius, ring);

    final fill = Paint()..color = color;
    const count = 16;

    for (var i = 0; i < count; i++) {
      final angle = 2 * math.pi * i / count;
      final p = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      final s = i.isEven ? 4.0 : 2.4;

      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(angle + math.pi / 4);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: s * 1.6, height: s * 1.6),
        fill,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _OrnamentRingPainter old) => old.color != color;
}