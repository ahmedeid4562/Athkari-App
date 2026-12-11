import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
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

class HomeScreen extends StatefulWidget {
  final ThemeController themeController;

  const HomeScreen({super.key, required this.themeController});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// ✅ WidgetsBindingObserver: عشان نحدّث الإنجاز اليومي لما المستخدم يرجع للتطبيق
// (مثلًا لو التطبيق فضل مفتوح لليوم اللي بعده، العداد يتصفّر صح).
class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final DailyProgressService _progressService = DailyProgressService();

  // TODO: الأفضل الرقم ده ييجي من الداتا نفسها بدل ما يكون ثابت
  static const int _totalAzkar = 77;

  int _completedToday = 0;

  // ✅ القائمة بقت ثابتة (مش بتتبني من جديد مع كل build)،
  // وكل قسم شايل الشاشة بتاعته بدل الـ switch على العنوان.
  static final List<_CategoryItem> _categories = [
    _CategoryItem(
      title: 'القرآن الكريم',
      subtitle: 'اقرأ آيات الله وتدبرها',
      imagePath: 'assets/images/home/quran.jpg',
      color: const Color(0xFF176B55),
      icon: Icons.menu_book_rounded,
      builder: (_) => const QuranSurahScreen(),
    ),
    _CategoryItem(
      title: 'أذكار الصباح والمساء',
      subtitle: 'حصّن يومك بذكر الله',
      imagePath: 'assets/images/home/azkar.jpg',
      color: const Color(0xFF176B55),
      icon: Icons.wb_twilight_rounded,
      builder: (_) => const AzkarScreen(),
    ),
    _CategoryItem(
      title: 'السبحة الإلكترونية',
      subtitle: 'سبّح واستغفر',
      imagePath: 'assets/images/home/tasbeeh.jpg',
      color: const Color(0xFFC49A45),
      icon: Icons.circle_outlined,
      builder: (_) => const TasbeehScreen(),
    ),
    _CategoryItem(
      title: 'دعاء اليوم',
      subtitle: 'دعاء يرافق يومك',
      imagePath: 'assets/images/home/dua.jpg',
      color: const Color(0xFF6486B5),
      icon: Icons.volunteer_activism_rounded,
      builder: (_) => const DailyDuaScreen(),
    ),
    _CategoryItem(
      title: 'الأذكار المفضلة',
      subtitle: 'أذكارك المحفوظة',
      imagePath: 'assets/images/home/favorites.jpg',
      color: const Color(0xFFBB6C78),
      icon: Icons.favorite_rounded,
      builder: (_) => const FavoritesScreen(),
    ),
    _CategoryItem(
      title: 'التذكيرات',
      subtitle: 'نظّم مواعيد أذكارك',
      imagePath: 'assets/images/home/reminders.jpg',
      color: const Color(0xFF176B55),
      icon: Icons.notifications_active_rounded,
      builder: (_) => const RemindersScreen(),
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadDailyProgress();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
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
      // ✅ لو التخزين فشل، الشاشة ما تقعش
      debugPrint('Daily progress error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeCubit(),
      child: Scaffold(
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 20,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildHeader(context),
                    const SizedBox(height: 25),
                    _buildDailyVerse(),
                    const SizedBox(height: 20),
                    _buildProgressCard(context),
                    const SizedBox(height: 28),
                    _buildSectionTitle(
                      context,
                      'أقسام التطبيق',
                      'اختر القسم الذي تريد البدء به',
                    ),
                    const SizedBox(height: 17),
                    _buildCategories(),
                    const SizedBox(height: 25),
                    _buildDailyReminder(context),
                    const SizedBox(height: 22),
                    _buildFooter(context),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BlocBuilder<HomeCubit, String>(
                builder: (context, greeting) {
                  return Text(
                    greeting,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 14,
                      color: theme.colorScheme.primary,
                    ),
                  );
                },
              ),
              const SizedBox(height: 7),
              Text(
                'أهلاً بك في أذكاري',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 23,
                ),
              ),
              const SizedBox(height: 5),
              Text('ابدأ يومك بذكر الله', style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        IconButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    SettingsScreen(themeController: widget.themeController),
              ),
            );
          },
          icon: const Icon(Icons.settings_rounded),
          iconSize: 25,
          tooltip: 'الإعدادات',
        ),
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(17),
          ),
          child: Icon(
            Icons.mosque_rounded,
            color: theme.colorScheme.primary,
            size: 29,
          ),
        ),
      ],
    );
  }

  // 🐞 كانت الدواير الزخرفية بتتقص بخط مستقيم جوه الكارت، لأن الـ Stack
  // كان جوه الـ padding فبيقص على حدوده هو مش حدود الكارت.
  // دلوقتي الكارت نفسه بيقص (clipBehavior) والـ padding جوه الـ Stack.
  Widget _buildDailyVerse() {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF247A60), Color(0xFF176B55), Color(0xFF0D493B)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(top: -25, left: -20, child: _decorationCircle(110)),
          Positioned(bottom: -45, right: -20, child: _decorationCircle(130)),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                const Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.lightGold,
                  size: 29,
                ),
                const SizedBox(height: 16),
                const Text(
                  '﴿ فَاذْكُرُونِي أَذْكُرْكُمْ ﴾',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    height: 1.8,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  'سورة البقرة - الآية 152',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.2),
                ),
                const SizedBox(height: 15),
                const Text(
                  'اجعل لسانك رطبًا بذكر الله',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _decorationCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
          width: 2,
        ),
      ),
    );
  }

  Widget _buildProgressCard(BuildContext context) {
    final theme = Theme.of(context);
    final progress = (_completedToday / _totalAzkar).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: AppColors.lightGold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: AppColors.lightGold,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'إنجازك اليومي',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'واصل ذكرك واجعل يومك عامرًا بالطاعة',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 19),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('الأذكار المكتملة', style: theme.textTheme.bodyMedium),
              Text(
                // ✅ ما يعرضش 80 / 77 لو العدد زاد عن الإجمالي
                '${_completedToday.clamp(0, _totalAzkar)} / $_totalAzkar',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation<Color>(
                theme.colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(height: 9),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Text(
              '${(progress * 100).round()}% من إنجازك اليوم',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(
    BuildContext context,
    String title,
    String subtitle,
  ) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 21,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildCategories() {
    const spacing = 13.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;

        final double cardWidth;
        final double cardHeight;

        // 🐞 floorToDouble: من غيرها أحيانًا كسور الـ double بتخلي
        // مجموع العرض أكبر بشعرة من الشاشة فالـ Wrap ينزل كارت لسطر لوحده.
        if (screenWidth >= 1200) {
          cardWidth = 350;
          cardHeight = 220;
        } else if (screenWidth >= 800) {
          cardWidth = ((screenWidth - spacing * 2) / 3).floorToDouble();
          cardHeight = 205;
        } else {
          cardWidth = ((screenWidth - spacing) / 2).floorToDouble();
          cardHeight = 165;
        }

        final dpr = MediaQuery.devicePixelRatioOf(context);

        return Wrap(
          alignment: WrapAlignment.center,
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final item in _categories)
              SizedBox(
                width: cardWidth,
                height: cardHeight,
                child: _buildCategoryCard(
                  context,
                  item,
                  cacheWidth: (cardWidth * dpr).round(),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildCategoryCard(
    BuildContext context,
    _CategoryItem item, {
    required int cacheWidth,
  }) {
    final theme = Theme.of(context);

    return Material(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openCategory(context, item),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              item.imagePath,
              fit: BoxFit.cover,
              // ✅ يفك الصورة على قد حجم الكارت بس، فيوفر رام كتير
              cacheWidth: cacheWidth,
              errorBuilder: (context, error, stackTrace) {
                return DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [item.color.withValues(alpha: 0.8), item.color],
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      item.icon,
                      color: Colors.white.withValues(alpha: 0.9),
                      size: 55,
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
                    Colors.black.withValues(alpha: 0.25),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.82),
                  ],
                  stops: const [0, 0.35, 1],
                ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                width: 37,
                height: 37,
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.7),
                    width: 1.2,
                  ),
                ),
                child: Icon(item.icon, color: Colors.white, size: 21),
              ),
            ),
            Positioned(
              left: 10,
              right: 10,
              bottom: 11,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 5),
                  Container(
                    width: 27,
                    height: 27,
                    decoration: const BoxDecoration(
                      color: AppColors.lightGold,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.white,
                      size: 16,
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

  Future<void> _openCategory(BuildContext context, _CategoryItem item) async {
    await Navigator.push(context, MaterialPageRoute(builder: item.builder));
    await _loadDailyProgress();
  }

  // 🐞 الـ InkWell كان تحت Container ملوّن، فتأثير الضغط (ripple)
  // كان بيترسم ورا اللون ومش بيبان. دلوقتي Material + Ink.
  Widget _buildDailyReminder(BuildContext context) {
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(22);

    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withValues(alpha: 0.07),
          borderRadius: radius,
          border: Border.all(
            color: theme.colorScheme.primary.withValues(alpha: 0.08),
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RemindersScreen()),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(17),
            child: Row(
              children: [
                Container(
                  width: 49,
                  height: 49,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.notifications_active_rounded,
                    size: 27,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'لا تنسَ ذكر الله',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'اجعل الذكر عادة يومية لا تنقطع.',
                        style:
                            theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_left_rounded,
                  color: theme.colorScheme.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Center(
      child: Text(
        'أذكاري • رفيقك اليومي لذكر الله',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12),
      ),
    );
  }
}

class _CategoryItem {
  final String title;
  final String subtitle;
  final String imagePath;
  final Color color;
  final IconData icon;
  final WidgetBuilder builder;

  const _CategoryItem({
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.color,
    required this.icon,
    required this.builder,
  });
}