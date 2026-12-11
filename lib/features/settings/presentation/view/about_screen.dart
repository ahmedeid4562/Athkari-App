import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_colors.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const Color _gold = Color(0xFFD6B76C);
  static const Color _lightGreen = Color(0xFF247A60);
  static const Color _green = Color(0xFF176B55);
  static const Color _deepGreen = Color(0xFF0D493B);

  static const String _tanzilUrl = 'https://tanzil.net';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'حول أذكاري',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0,
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        children: [
          _buildHero(),
          const SizedBox(height: 24),
          _buildSection(
            context,
            title: 'عن أذكاري',
            icon: Icons.info_outline_rounded,
            description:
                'تطبيق أذكاري يساعدك على المحافظة على ذكر الله من خلال الأذكار اليومية، والمسبحة الإلكترونية، والقرآن الكريم، والأدعية والمفضلة والتذكيرات.',
          ),
          const SizedBox(height: 16),
          _buildSection(
            context,
            title: 'مميزات التطبيق',
            icon: Icons.stars_rounded,
            child: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _buildFeature(
                    context,
                    Icons.menu_book_rounded,
                    'القرآن الكريم',
                  ),
                  _buildFeature(
                    context,
                    Icons.auto_awesome_rounded,
                    'أذكار الصباح والمساء',
                  ),
                  _buildFeature(
                    context,
                    Icons.radio_button_checked_rounded,
                    'المسبحة الإلكترونية',
                  ),
                  _buildFeature(
                    context,
                    Icons.favorite_rounded,
                    'الأذكار والأدعية المفضلة',
                  ),
                  _buildFeature(
                    context,
                    Icons.notifications_active_rounded,
                    'تذكيرات الأذكار',
                  ),
                  _buildFeature(
                    context,
                    Icons.dark_mode_rounded,
                    'الوضع الفاتح والداكن',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildSection(
            context,
            title: 'مصدر القرآن الكريم',
            icon: Icons.menu_book_rounded,
            description:
                'تم استخدام نص القرآن الكريم بالرسم العثماني من مشروع Tanzil Project، وفقًا لرخصة Creative Commons Attribution 3.0 (CC BY 3.0).',
            child: _buildSourceBox(context),
          ),
          const SizedBox(height: 16),
          _buildSection(
            context,
            title: 'الإصدار',
            icon: Icons.verified_outlined,
            description: 'الإصدار 1.0.0',
          ),
          const SizedBox(height: 30),
          _buildFooter(theme, isDark),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ───────────────────────── Hero

  Widget _buildHero() {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_lightGreen, _green, _deepGreen],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: _gold.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: _deepGreen.withValues(alpha: 0.35),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _StarPatternPainter(
                color: Colors.white.withValues(alpha: 0.07),
                cell: 38,
              ),
            ),
          ),
          PositionedDirectional(
            end: -40,
            top: -45,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [_gold.withValues(alpha: 0.28), Colors.transparent],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
            child: Center(
              child: Column(
                children: [
                  Container(
                    width: 112,
                    height: 112,
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(
                        color: _gold.withValues(alpha: 0.7),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(26),
                      child: Image.asset(
                        'assets/app_icon/app_icon.png',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const ColoredBox(
                            color: _green,
                            child: Icon(
                              Icons.mosque_rounded,
                              size: 55,
                              color: Colors.white,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'أذكاري',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'رفيقك اليومي لذكر الله',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: _gold.withValues(alpha: 0.55)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.auto_awesome, color: _gold, size: 15),
                        SizedBox(width: 7),
                        Text(
                          'اجعل لسانك عامرًا بذكر الله',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────── Sections

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    String? description,
    Widget? child,
  }) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.14),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  gradient: const LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [_lightGreen, _deepGreen],
                  ),
                ),
                child: Icon(icon, color: _gold, size: 23),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          if (description case final value?) ...[
            const SizedBox(height: 15),
            Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.9),
            ),
          ],
          if (child case final extra?) extra,
        ],
      ),
    );
  }

  Widget _buildFeature(BuildContext context, IconData icon, String title) {
    final primary = Theme.of(context).colorScheme.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: primary.withValues(alpha: 0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: primary),
          const SizedBox(width: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSourceBox(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
      decoration: BoxDecoration(
        color: _gold.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _gold.withValues(alpha: 0.30)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText(
                  'Tanzil Project\n$_tanzilUrl',
                  textDirection: TextDirection.ltr,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    height: 1.8,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Quran Text Copyright (C) 2007-2026 Tanzil Project',
                  textDirection: TextDirection.ltr,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Builder(
            builder: (buttonContext) {
              return IconButton(
                tooltip: 'نسخ الرابط',
                icon: const Icon(Icons.copy_rounded, size: 20),
                color: theme.colorScheme.primary,
                onPressed: () async {
                  await Clipboard.setData(const ClipboardData(text: _tanzilUrl));
                  if (!buttonContext.mounted) return;
                  ScaffoldMessenger.of(buttonContext)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text('تم نسخ الرابط', textAlign: TextAlign.center),
                        behavior: SnackBarBehavior.floating,
                        duration: Duration(seconds: 2),
                      ),
                    );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(ThemeData theme, bool isDark) {
    final accent = isDark ? AppColors.darkGold : AppColors.lightGold;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(width: 36, height: 1, color: accent.withValues(alpha: 0.5)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Icon(Icons.favorite_rounded, color: accent, size: 24),
            ),
            Container(width: 36, height: 1, color: accent.withValues(alpha: 0.5)),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          'صُنع بكل حب لخدمة ذكر الله',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// نقشة نجمة ثمانية (مربعان متداخلان). نفس الرسّامة المستخدمة في باقي الشاشات.
class _StarPatternPainter extends CustomPainter {
  const _StarPatternPainter({required this.color, this.cell = 36});

  final Color color;
  final double cell;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final radius = cell * 0.42;

    for (double y = cell / 2; y < size.height + cell; y += cell) {
      for (double x = cell / 2; x < size.width + cell; x += cell) {
        for (final start in const [0.0, math.pi / 4]) {
          final path = Path();
          for (var i = 0; i < 4; i++) {
            final angle = start + i * math.pi / 2;
            final point = Offset(
              x + radius * math.cos(angle),
              y + radius * math.sin(angle),
            );
            if (i == 0) {
              path.moveTo(point.dx, point.dy);
            } else {
              path.lineTo(point.dx, point.dy);
            }
          }
          path.close();
          canvas.drawPath(path, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StarPatternPainter old) =>
      old.color != color || old.cell != cell;
}