import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/daily_progress_service.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../azkar/presentation/view/azkar_screen.dart';
import '../../../daily_dua/presentation/view/daily_dua_screen.dart';
import '../../../favorites/presentation/view/favorites_screen.dart';
import '../../../quran/presentation/view/quran_surah_screen.dart';
import '../../../reminders/presentation/view/reminders_screen.dart';
import '../../../settings/presentation/view/settings_screen.dart';
import '../../../tasbeeh/presentation/view/tasbeeh_screen.dart';
import '../view_model/home_cubit.dart';

const Color _green = Color(0xFF145B45);
const Color _emerald = Color(0xFF1E8A66);
const Color _deepGreen = Color(0xFF0B382D);
const Color _gold = Color(0xFFC5A15B);
const Color _lightGold = Color(0xFFF1D9A0);
const Color _cream = Color(0xFFF8F6EF);
const Color _muted = Color(0xFF85877E);

const List<_Verse> _verses = [
  _Verse(
    '﴿ فَاذْكُرُونِي أَذْكُرْكُمْ ﴾',
    'سورة البقرة • 152',
    'بالذّكر تطمئن القلوب',
  ),
  _Verse(
    '﴿ أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ ﴾',
    'سورة الرعد • 28',
    'سكينة لا تشبهها سكينة',
  ),
  _Verse(
    '﴿ وَلَذِكْرُ اللَّهِ أَكْبَرُ ﴾',
    'سورة العنكبوت • 45',
    'أعظم ما تملأ به وقتك',
  ),
  _Verse(
    '﴿ إِنَّ مَعَ الْعُسْرِ يُسْرًا ﴾',
    'سورة الشرح • 6',
    'بعد كل ضيق فرج قريب',
  ),
];

class HomeScreen extends StatefulWidget {
  final ThemeController themeController;

  const HomeScreen({super.key, required this.themeController});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  final DailyProgressService _progressService = DailyProgressService();
  final HomeCubit _homeCubit = HomeCubit();

  late final AnimationController _enter;

  static const int _totalAzkar = 77;

  int _completedToday = 0;

  static final List<_CategoryItem> _categories = [
    _CategoryItem(
      title: 'القرآن الكريم',
      subtitle: 'نور قلبك بالقرآن',
      imagePath: 'assets/images/home/quran.jpg',
      icon: Icons.menu_book_rounded,
      builder: (_) => const QuranSurahScreen(),
      fallbackColor: _green,
    ),
    _CategoryItem(
      title: 'أذكار الصباح والمساء',
      subtitle: 'حصّن يومك',
      imagePath: 'assets/images/home/azkar.jpg',
      icon: Icons.wb_twilight_rounded,
      builder: (_) => const AzkarScreen(),
      fallbackColor: _emerald,
    ),
    _CategoryItem(
      title: 'السبحة الإلكترونية',
      subtitle: 'سبّح واذكر الله',
      imagePath: 'assets/images/home/tasbeeh.jpg',
      icon: Icons.radio_button_checked_rounded,
      builder: (_) => const TasbeehScreen(),
      fallbackColor: _deepGreen,
    ),
    _CategoryItem(
      title: 'دعاء اليوم',
      subtitle: 'دعاء يلامس قلبك',
      imagePath: 'assets/images/home/dua.jpg',
      icon: Icons.volunteer_activism_rounded,
      builder: (_) => const DailyDuaScreen(),
      fallbackColor: _gold,
    ),
    _CategoryItem(
      title: 'المفضلة',
      subtitle: 'أذكارك المختارة',
      imagePath: 'assets/images/home/favorites.jpg',
      icon: Icons.favorite_rounded,
      builder: (_) => const FavoritesScreen(),
      fallbackColor: _green,
    ),
    _CategoryItem(
      title: 'التذكيرات',
      subtitle: 'لا تنسَ ذكر الله',
      imagePath: 'assets/images/home/reminders.jpg',
      icon: Icons.notifications_active_rounded,
      builder: (_) => const RemindersScreen(),
      fallbackColor: _emerald,
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();
    _loadDailyProgress();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _enter.dispose();
    _homeCubit.close();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadDailyProgress();
    }
  }

  Future<void> _loadDailyProgress() async {
    try {
      final count = await _progressService.getCompletedCount();

      if (!mounted) return;

      setState(() => _completedToday = count);
    } catch (e) {
      debugPrint('Daily progress error: $e');
    }
  }

  bool get _isRtl => Directionality.of(context) == TextDirection.rtl;

  // Staggered entrance animation for each section.
  Widget _reveal(int index, Widget child) {
    final start = (index * 0.1).clamp(0.0, 0.6).toDouble();
    final end = (start + 0.4).clamp(0.0, 1.0).toDouble();
    final anim = _enter.drive(
      CurveTween(curve: Interval(start, end, curve: Curves.easeOutCubic)),
    );

    return AnimatedBuilder(
      animation: anim,
      child: child,
      builder: (context, c) {
        return Opacity(
          opacity: anim.value,
          child: Transform.translate(
            offset: Offset(0, 26 * (1 - anim.value)),
            child: c,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocProvider.value(
      value: _homeCubit,
      child: Scaffold(
        backgroundColor: isDark ? const Color(0xFF0D1814) : _cream,
        body: Stack(
          children: [
            // Soft glow behind the header
            Positioned(
              top: -120,
              left: -80,
              right: -80,
              child: IgnorePointer(
                child: Container(
                  height: 360,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        (isDark ? _emerald : _gold).withValues(
                          alpha: isDark ? 0.22 : 0.20,
                        ),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        _reveal(0, _buildTopBar(context)),
                        const SizedBox(height: 28),
                        _reveal(1, _buildGreeting(context)),
                        const SizedBox(height: 22),
                        _reveal(2, const _VerseCard()),
                        const SizedBox(height: 22),
                        _reveal(3, _buildProgressSection(context)),
                        const SizedBox(height: 30),
                        _reveal(4, _buildCategoriesHeader(context)),
                        const SizedBox(height: 16),
                        _reveal(5, _buildCategories(context)),
                        const SizedBox(height: 28),
                        _reveal(6, _buildFooter(context)),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // TOP BAR
  // الشعار في البداية (يمين في العربي) والإعدادات في النهاية.

  Widget _buildTopBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [_emerald, _deepGreen],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _gold.withValues(alpha: 0.4)),
            boxShadow: [
              BoxShadow(
                color: _green.withValues(alpha: 0.35),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(Icons.mosque_rounded, color: _lightGold, size: 26),
        ),
        const SizedBox(width: 11),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShaderMask(
              shaderCallback: (rect) => LinearGradient(
                colors: isDark
                    ? const [Colors.white, _lightGold]
                    : const [_deepGreen, _emerald],
              ).createShader(rect),
              child: const Text(
                'أذكاري',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.3,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'رفيقك إلى الطمأنينة',
              style: TextStyle(
                color: isDark ? Colors.white54 : _muted,
                fontSize: 10,
              ),
            ),
          ],
        ),
        const Spacer(),
        _roundButton(
          icon: Icons.settings_outlined,
          tooltip: 'الإعدادات',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    SettingsScreen(themeController: widget.themeController),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _roundButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return _PressScale(
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: isDark ? const Color(0xFF1C3028) : Colors.white,
          borderRadius: BorderRadius.circular(15),
          elevation: isDark ? 0 : 2,
          shadowColor: Colors.black.withValues(alpha: 0.08),
          child: InkWell(
            borderRadius: BorderRadius.circular(15),
            onTap: onTap,
            child: SizedBox(
              width: 46,
              height: 46,
              child: Icon(
                icon,
                color: isDark ? Colors.white : _deepGreen,
                size: 22,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // GREETING

  Widget _buildGreeting(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // أيقونة الشمس بالنهار والقمر بالليل
    final hour = DateTime.now().hour;
    final isDay = hour >= 5 && hour < 17;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BlocBuilder<HomeCubit, String>(
          builder: (context, greeting) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _gold.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: _gold.withValues(alpha: 0.35)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isDay ? Icons.wb_sunny_rounded : Icons.nightlight_round,
                    color: _gold,
                    size: 14,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    greeting,
                    style: const TextStyle(
                      color: _gold,
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        ShaderMask(
          shaderCallback: (rect) => LinearGradient(
            colors: isDark
                ? const [Colors.white, Color(0xFFE8D6A8)]
                : const [_deepGreen, _green],
          ).createShader(rect),
          child: const Text(
            'أهلاً بك في أذكاري',
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w900,
              height: 1.3,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'ابدأ يومك بذكر الله، واجعل قلبك مطمئنًا.',
          style: TextStyle(
            color: isDark ? Colors.white60 : _muted,
            fontSize: 13.5,
          ),
        ),
      ],
    );
  }

  // DAILY PROGRESS

  Widget _buildProgressSection(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final progress = (_completedToday / _totalAzkar).clamp(0.0, 1.0);
    final completed = _completedToday.clamp(0, _totalAzkar);
    final remaining = _totalAzkar - completed;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF172A23) : Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : const Color(0xFFECE7D9),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: _gold.withValues(alpha: 0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
      ),
      child: Stack(
        children: [
          // نقشة النجمة في الركن، زي باقي الشاشات
          PositionedDirectional(
            end: -14,
            top: -14,
            width: 120,
            height: 120,
            child: CustomPaint(
              painter: _PatternPainter(
                _gold.withValues(alpha: isDark ? 0.10 : 0.16),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                SizedBox(
                  width: 96,
                  height: 96,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: progress),
                    duration: const Duration(milliseconds: 1300),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      return CustomPaint(
                        painter: _RingPainter(
                          progress: value,
                          track: isDark
                              ? Colors.white.withValues(alpha: 0.08)
                              : const Color(0xFFECEDE5),
                        ),
                        child: Center(
                          child: Text(
                            '${(value * 100).round()}%',
                            style: TextStyle(
                              color: isDark ? Colors.white : _deepGreen,
                              fontSize: 21,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'إنجازك اليومي',
                        style: TextStyle(
                          color: isDark ? Colors.white : _deepGreen,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        remaining == 0
                            ? 'أتممت هدفك، أحسنت!'
                            : 'خطوة صغيرة تقرّبك من هدفك',
                        style: TextStyle(
                          color: isDark ? Colors.white54 : _muted,
                          fontSize: 11.5,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _statChip(
                            icon: Icons.check_circle_rounded,
                            label: '$completed / $_totalAzkar',
                            color: _emerald,
                            isDark: isDark,
                          ),
                          const SizedBox(width: 8),
                          if (remaining > 0)
                            _statChip(
                              icon: Icons.hourglass_bottom_rounded,
                              label: '$remaining متبقي',
                              color: _gold,
                              isDark: isDark,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statChip({
    required IconData icon,
    required String label,
    required Color color,
    required bool isDark,
  }) {
    return Flexible(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: isDark ? 0.18 : 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 13),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isDark ? Colors.white : _deepGreen,
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // CATEGORIES

  Widget _buildCategoriesHeader(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Container(
          width: 5,
          height: 36,
          decoration: BoxDecoration(
            color: _gold,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'مساحتك للذكر',
                style: TextStyle(
                  color: isDark ? Colors.white : _deepGreen,
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'اختر ما يطمئن قلبك اليوم',
                style: TextStyle(
                  color: isDark ? Colors.white54 : _muted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _gold.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(Icons.grid_view_rounded, color: _gold, size: 20),
        ),
      ],
    );
  }

  // Bento layout: wide, 2, 2, wide
  Widget _buildCategories(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;
        final full = constraints.maxWidth;
        final halfWidth = (full - spacing) / 2;
        final dpr = MediaQuery.devicePixelRatioOf(context);

        Widget wide(int i, double h) => SizedBox(
          width: full,
          height: h,
          child: _buildCategoryCard(
            context,
            _categories[i],
            wide: true,
            cacheWidth: (full * dpr).round(),
          ),
        );

        Widget half(int i) => SizedBox(
          width: halfWidth,
          height: 178,
          child: _buildCategoryCard(
            context,
            _categories[i],
            wide: false,
            cacheWidth: (halfWidth * dpr).round(),
          ),
        );

        return Column(
          children: [
            wide(0, 200),
            const SizedBox(height: spacing),
            Row(children: [half(1), const SizedBox(width: spacing), half(2)]),
            const SizedBox(height: spacing),
            Row(children: [half(3), const SizedBox(width: spacing), half(4)]),
            const SizedBox(height: spacing),
            wide(5, 128),
          ],
        );
      },
    );
  }

  Widget _buildCategoryCard(
    BuildContext context,
    _CategoryItem item, {
    required bool wide,
    required int cacheWidth,
  }) {
    return _PressScale(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.16),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: item.fallbackColor,
          borderRadius: BorderRadius.circular(24),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: item.builder),
              );
              await _loadDailyProgress();
            },
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  item.imagePath,
                  fit: BoxFit.cover,
                  cacheWidth: cacheWidth,
                  errorBuilder: (_, _, _) {
                    return DecoratedBox(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: [_emerald, _deepGreen],
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          item.icon,
                          size: 42,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    );
                  },
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.04),
                        Colors.black.withValues(alpha: 0.14),
                        Colors.black.withValues(alpha: 0.82),
                      ],
                      stops: const [0, 0.38, 1],
                    ),
                  ),
                ),
                // Thin inner border for a premium feel
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.10),
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: 12,
                  start: 12,
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.93),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(item.icon, color: _green, size: 20),
                  ),
                ),
                if (wide)
                  PositionedDirectional(
                    bottom: 14,
                    end: 14,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: _gold,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _isRtl
                            ? Icons.arrow_back_rounded
                            : Icons.arrow_forward_rounded,
                        color: _deepGreen,
                        size: 19,
                      ),
                    ),
                  ),
                PositionedDirectional(
                  bottom: 14,
                  start: 14,
                  end: wide ? 60 : 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: wide ? 17 : 13.5,
                          fontWeight: FontWeight.w800,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.subtitle,
                        style: TextStyle(
                          color: _lightGold.withValues(alpha: 0.9),
                          fontSize: wide ? 11.5 : 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 36,
                height: 1,
                color: _gold.withValues(alpha: 0.5),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Icon(Icons.spa_outlined, color: _gold, size: 22),
              ),
              Container(
                width: 36,
                height: 1,
                color: _gold.withValues(alpha: 0.5),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'أذكاري • بالذكر تحيا القلوب',
            style: TextStyle(
              color: isDark ? Colors.white38 : _muted,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

// VERSE CARD
// ويدجت مستقلة بتحتفظ بالمؤقت بتاعها: تغيير الآية كل 8 ثواني
// بيعيد بناء الكارت ده بس، مش الشاشة الرئيسية كلها.

class _VerseCard extends StatefulWidget {
  const _VerseCard();

  @override
  State<_VerseCard> createState() => _VerseCardState();
}

class _VerseCardState extends State<_VerseCard> {
  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 8), (_) => _step(1));
  }

  void _step(int delta) {
    if (!mounted) return;
    setState(() => _index = (_index + delta + _verses.length) % _verses.length);
  }

  void _onTap() {
    _step(1);
    _startTimer(); // عشان الآية ما تتغيّر بعد الضغط بثانية
  }

  void _onSwipe(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity.abs() < 200) return;

    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final forward = isRtl ? velocity > 0 : velocity < 0;

    _step(forward ? 1 : -1);
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    final verse = _verses[_index];

    return _PressScale(
      child: GestureDetector(
        onTap: _onTap,
        onHorizontalDragEnd: _onSwipe,
        child: Container(
          height: 255,
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFF176B50), _deepGreen, Color(0xFF06241D)],
              stops: [0, 0.55, 1],
            ),
            border: Border.all(color: _gold.withValues(alpha: 0.30)),
            boxShadow: [
              BoxShadow(
                color: _deepGreen.withValues(alpha: 0.35),
                blurRadius: 28,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Islamic geometric pattern
              Positioned.fill(
                child: CustomPaint(
                  painter: _PatternPainter(_gold.withValues(alpha: 0.09)),
                ),
              ),
              // Fade the pattern toward the center so text stays readable
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      radius: 0.85,
                      colors: [
                        _deepGreen.withValues(alpha: 0.85),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                top: -70,
                end: -55,
                child: _ornamentCircle(210),
              ),
              PositionedDirectional(
                bottom: -110,
                start: -55,
                child: _ornamentCircle(240),
              ),
              PositionedDirectional(
                top: 18,
                start: 20,
                child: Icon(
                  Icons.auto_awesome,
                  color: _lightGold.withValues(alpha: 0.8),
                  size: 19,
                ),
              ),
              PositionedDirectional(
                bottom: 20,
                end: 22,
                child: Icon(
                  Icons.auto_awesome,
                  color: _gold.withValues(alpha: 0.55),
                  size: 14,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 20,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        border: Border.all(color: _gold.withValues(alpha: 0.55)),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Text(
                        'آيَةٌ تُنِيرُ يَوْمَكَ',
                        style: TextStyle(
                          color: _lightGold,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 700),
                        switchInCurve: Curves.easeOutCubic,
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.12),
                              end: Offset.zero,
                            ).animate(anim),
                            child: child,
                          ),
                        ),
                        child: Column(
                          key: ValueKey(_index),
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              verse.text,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFFFFF8E8),
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                height: 1.9,
                                shadows: [
                                  Shadow(
                                    color: Color(0x66000000),
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _goldLine(),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  child: Text(
                                    verse.ref,
                                    style: const TextStyle(
                                      color: Color(0xFFD8C9A6),
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                                _goldLine(),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              verse.tagline,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.65),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < _verses.length; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 350),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: i == _index ? 20 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: i == _index
                                  ? _gold
                                  : Colors.white.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(10),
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
    );
  }

  Widget _ornamentCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: _gold.withValues(alpha: 0.12), width: 1.2),
      ),
    );
  }

  Widget _goldLine() {
    return Container(width: 27, height: 1, color: _gold.withValues(alpha: 0.7));
  }
}

// MODELS

class _Verse {
  final String text;
  final String ref;
  final String tagline;

  const _Verse(this.text, this.ref, this.tagline);
}

class _CategoryItem {
  final String title;
  final String subtitle;
  final String imagePath;
  final IconData icon;
  final WidgetBuilder builder;
  final Color fallbackColor;

  const _CategoryItem({
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.icon,
    required this.builder,
    required this.fallbackColor,
  });
}

// PRESS-SCALE EFFECT (does not steal taps from the child)

class _PressScale extends StatefulWidget {
  final Widget child;

  const _PressScale({required this.child});

  @override
  State<_PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<_PressScale> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down ? 0.965 : 1,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

// PAINTERS

class _PatternPainter extends CustomPainter {
  final Color color;

  const _PatternPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    const step = 40.0;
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

class _RingPainter extends CustomPainter {
  final double progress;
  final Color track;

  const _RingPainter({required this.progress, required this.track});

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 10.0;
    final center = size.center(Offset.zero);
    final radius = (size.width - stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;

    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = const SweepGradient(
        colors: [_gold, _lightGold, _gold],
        transform: GradientRotation(-math.pi / 2),
      ).createShader(rect);

    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * progress, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress || old.track != track;
}