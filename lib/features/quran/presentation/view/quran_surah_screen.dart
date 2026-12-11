import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/api/quran_local_data.dart';
import '../../data/api/quran_preferences_service.dart';
import '../../data/model/quran_surah_model.dart';
import '../view_model/quran_cubit.dart';
import 'quran_bookmarks_screen.dart';
import 'quran_khatm_dua_screen.dart';
import 'quran_partition_screen.dart';
import 'quran_reading_screen.dart';

class QuranSurahScreen extends StatefulWidget {
  const QuranSurahScreen({super.key});

  @override
  State<QuranSurahScreen> createState() => _QuranSurahScreenState();
}

class _QuranSurahScreenState extends State<QuranSurahScreen> {
  static const Color _gold = Color(0xFFC6A15B);
  static const Color _green = Color(0xFF176B55);
  static const Color _lightGreen = Color(0xFF1E7A62);
  static const Color _deepGreen = Color(0xFF0F3B30);
  static const Color _blue = Color(0xFF5686A0);

  final TextEditingController _searchController = TextEditingController();
  final QuranPreferencesService _preferencesService =
      QuranPreferencesService();

  // الكيوبت بيتعمل مرة واحدة مع الشاشة، مش جوه build
  late final QuranCubit _cubit = QuranCubit(QuranLocalData())..loadSurahs();

  // أسماء السور بعد التوحيد، بتتحسب مرة واحدة بدل كل حرف في البحث
  final Map<int, String> _normalizedNames = {};

  Map<String, int>? _lastPosition;
  bool _isPositionLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _refreshLastPosition();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _cubit.close();
    super.dispose();
  }

  bool get _isRtl => Directionality.of(context) == TextDirection.rtl;

  IconData get _chevron => _isRtl
      ? Icons.arrow_back_ios_new_rounded
      : Icons.arrow_forward_ios_rounded;

  /// الذهبي الفاتح مقروء على الدارك بس، فنغمّقه شوية في الوضع الفاتح.
  Color _goldText(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? _gold
      : const Color(0xFF8F6F25);

  // ───────────────────────── البيانات

  Future<void> _refreshLastPosition() async {
    try {
      final position = await _preferencesService.getLastPosition();
      if (!mounted) return;
      setState(() {
        _lastPosition = position;
        _isPositionLoading = false;
      });
    } catch (e) {
      debugPrint('Last position error: $e');
      if (mounted) setState(() => _isPositionLoading = false);
    }
  }

  ({int surahIndex, int ayah})? _resolvePosition(List<QuranSurahModel> surahs) {
    final position = _lastPosition;
    if (position == null) return null;

    final index = surahs.indexWhere((s) => s.number == position['surah']);
    if (index < 0) return null;

    final ayah = position['ayah'] ?? 1;
    if (ayah < 1 || ayah > surahs[index].ayahCount) return null;

    return (surahIndex: index, ayah: ayah);
  }

  int _getCompletedAyahs(
    List<QuranSurahModel> surahs,
    int surahNumber,
    int ayahNumber,
  ) {
    var completed = 0;
    for (final surah in surahs) {
      if (surah.number == surahNumber) return completed + ayahNumber - 1;
      completed += surah.ayahCount;
    }
    return completed;
  }

  // ───────────────────────── التنقل

  Future<void> _openReading({
    required List<QuranSurahModel> surahs,
    required int surahIndex,
    int ayahNumber = 1,
  }) async {
    FocusScope.of(context).unfocus();

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuranReadingScreen(
          surahs: surahs,
          initialIndex: surahIndex,
          initialAyah: ayahNumber,
        ),
      ),
    );

    await _refreshLastPosition();
  }

  Future<void> _openMushaf(List<QuranSurahModel> surahs) {
    final resolved = _resolvePosition(surahs);
    return _openReading(
      surahs: surahs,
      surahIndex: resolved?.surahIndex ?? 0,
      ayahNumber: resolved?.ayah ?? 1,
    );
  }

  Future<void> _pushAndRefresh(Widget screen) async {
    FocusScope.of(context).unfocus();
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    await _refreshLastPosition();
  }

  // ───────────────────────── البحث

  String _normalizeNumbers(String value) {
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    const persian = '۰۱۲۳۴۵۶۷۸۹';

    return value.split('').map((c) {
      final a = arabic.indexOf(c);
      if (a != -1) return '$a';
      final p = persian.indexOf(c);
      if (p != -1) return '$p';
      return c;
    }).join();
  }

  String _normalizeArabic(String value) {
    return _normalizeNumbers(value)
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
        .replaceAll(RegExp('[أإآٱ]'), 'ا')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceFirst(RegExp(r'^سوره\s*'), '')
        .trim();
  }

  List<QuranSurahModel> _filterSurahs(List<QuranSurahModel> surahs) {
    final query = _normalizeArabic(_searchQuery);
    if (query.isEmpty) return surahs;

    return surahs.where((surah) {
      final name = _normalizedNames.putIfAbsent(
        surah.number,
        () => _normalizeArabic(surah.name),
      );
      return name.contains(query) || '${surah.number}' == query;
    }).toList();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _searchQuery = '');
  }

  // ───────────────────────── الواجهة

  SliverAppBar _buildAppBar(ThemeData theme) {
    return SliverAppBar(
      pinned: true,
      centerTitle: true,
      backgroundColor: theme.scaffoldBackgroundColor,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      title: const Text(
        'القرآن الكريم',
        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
      ),
    );
  }

  /// الكارت الأخضر: الآية + متابعة القراءة في مكان واحد
  Widget _buildHero(BuildContext context, List<QuranSurahModel> surahs) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final resolved = _resolvePosition(surahs);
    final surah = resolved == null ? null : surahs[resolved.surahIndex];
    final ayah = resolved?.ayah ?? 1;

    var progress = 0.0;
    if (surah != null) {
      final total = surahs.fold<int>(0, (t, s) => t + s.ayahCount);
      final done = _getCompletedAyahs(surahs, surah.number, ayah);
      progress = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);
    }
    final percentage = (progress * 100).round();

    final muted = Colors.white.withValues(alpha: 0.72);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: isDark
              ? const [Color(0xFF164D40), Color(0xFF0C2620)]
              : const [_lightGreen, _green, _deepGreen],
        ),
        border: Border.all(color: _gold.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: _deepGreen.withValues(alpha: isDark ? 0.5 : 0.32),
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
                color: Colors.white.withValues(alpha: 0.06),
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
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'وَرَتِّلِ الْقُرْآنَ تَرْتِيلًا',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 3,
                      decoration: BoxDecoration(
                        color: _gold,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        height: 1,
                        color: _gold.withValues(alpha: 0.3),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (_isPositionLoading)
                  const SizedBox(
                    height: 64,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: _gold,
                        strokeWidth: 2.5,
                      ),
                    ),
                  )
                else if (surah != null) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'آخر ما قرأت',
                              style: TextStyle(color: muted, fontSize: 12),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'سورة ${surah.name}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'الآية $ayah',
                              style: TextStyle(color: muted, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '$percentage%',
                        style: const TextStyle(
                          color: _gold,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: progress),
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) => LinearProgressIndicator(
                        value: value,
                        minHeight: 7,
                        color: _gold,
                        backgroundColor: Colors.white.withValues(alpha: 0.15),
                      ),
                    ),
                  ),
                ] else
                  Text(
                    'ابدأ القراءة الآن، وسيُحفظ آخر موضع تصل إليه تلقائيًا.',
                    style: TextStyle(color: muted, fontSize: 14, height: 1.7),
                  ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _isPositionLoading
                        ? null
                        : () => _openMushaf(surahs),
                    icon: const Icon(Icons.menu_book_rounded),
                    label: Text(
                      surah != null ? 'استكمال القراءة' : 'ابدأ القراءة',
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: _gold,
                      foregroundColor: _deepGreen,
                      disabledBackgroundColor: _gold.withValues(alpha: 0.4),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      textStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShortcut({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(22),
      side: BorderSide(color: color.withValues(alpha: 0.24)),
    );

    return Material(
      color: theme.cardColor,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              color.withValues(alpha: 0.16),
              color.withValues(alpha: 0.02),
            ],
          ),
        ),
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 15),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [color, color.withValues(alpha: 0.75)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.32),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 24),
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShortcuts(BuildContext context, List<QuranSurahModel> surahs) {
    return Row(
      children: [
        Expanded(
          child: _buildShortcut(
            context: context,
            icon: Icons.bookmarks_rounded,
            title: 'المحفوظات',
            color: _gold,
            onTap: () => _pushAndRefresh(QuranBookmarksScreen(surahs: surahs)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildShortcut(
            context: context,
            icon: Icons.grid_view_rounded,
            title: 'الأجزاء',
            color: _blue,
            onTap: () => _pushAndRefresh(QuranPartitionScreen(surahs: surahs)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildShortcut(
            context: context,
            icon: Icons.volunteer_activism_rounded,
            title: 'دعاء الختم',
            color: _green,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const QuranKhatmDuaScreen()),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(
    BuildContext context,
    String title, {
    String? subtitle,
  }) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          width: 5,
          height: 26,
          decoration: BoxDecoration(
            color: _gold,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
        ),
        if (subtitle != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }

  /// رقم السورة جوه نجمة ثمانية ذهبية، زي علامات الفواصل في المصحف
  Widget _buildNumberBadge(BuildContext context, int number) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? _gold : _green;

    return SizedBox(
      width: 48,
      height: 48,
      child: CustomPaint(
        painter: _StarBadgePainter(
          fill: _gold.withValues(alpha: isDark ? 0.14 : 0.16),
          stroke: _gold.withValues(alpha: 0.85),
        ),
        child: Center(
          child: Text(
            '$number',
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w800,
              fontSize: number > 99 ? 12 : 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSurahTile(
    BuildContext context,
    QuranSurahModel surah, {
    required bool isLastRead,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final goldText = _goldText(context);

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: BorderSide(
        color: isLastRead
            ? _gold.withValues(alpha: 0.8)
            : theme.dividerColor.withValues(alpha: 0.18),
        width: isLastRead ? 1.4 : 1,
      ),
    );

    return Material(
      color: theme.cardColor,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: isLastRead
            ? BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [
                    _gold.withValues(alpha: 0.16),
                    _gold.withValues(alpha: 0.02),
                  ],
                ),
              )
            : null,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                _buildNumberBadge(context, surah.number),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        surah.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${surah.ayahCount} آية',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (isLastRead) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _gold.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'وصلت هنا',
                      style: TextStyle(
                        color: goldText,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Icon(_chevron, size: 15, color: goldText),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField(ThemeData theme) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: theme.dividerColor.withValues(alpha: 0.3)),
    );

    return SizedBox(
      height: 52,
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _searchQuery = value),
        textInputAction: TextInputAction.search,
        textAlignVertical: TextAlignVertical.center,
        decoration: InputDecoration(
          hintText: 'ابحث باسم السورة أو رقمها',
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  onPressed: _clearSearch,
                  icon: const Icon(Icons.close_rounded),
                  tooltip: 'مسح البحث',
                )
              : null,
          filled: true,
          fillColor: theme.cardColor,
          contentPadding: EdgeInsets.zero,
          border: border,
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: const BorderSide(color: _green, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _buildNoResults(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
      child: Column(
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _gold.withValues(alpha: 0.12),
            ),
            child: const Icon(Icons.search_off_rounded, size: 44, color: _gold),
          ),
          const SizedBox(height: 14),
          Text(
            'لا توجد سورة بهذا الاسم أو الرقم',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: _clearSearch,
            style: TextButton.styleFrom(foregroundColor: _green),
            child: const Text('عرض جميع السور'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatus(ThemeData theme, Widget child) {
    return CustomScrollView(
      slivers: [
        _buildAppBar(theme),
        SliverFillRemaining(hasScrollBody: false, child: Center(child: child)),
      ],
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 48,
            color: Colors.redAccent,
          ),
          const SizedBox(height: 12),
          const Text(
            'لم يتم تحميل سور القرآن الكريم',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => _cubit.loadSurahs(),
            style: FilledButton.styleFrom(backgroundColor: _green),
            child: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        body: BlocBuilder<QuranCubit, QuranState>(
          builder: (context, state) {
            if (state.isLoading) {
              return _buildStatus(
                theme,
                const CircularProgressIndicator(color: _green),
              );
            }

            if (state.error != null) {
              return _buildStatus(theme, _buildError(context, state.error!));
            }

            if (state.surahs.isEmpty) {
              return _buildStatus(theme, const Text('لا توجد سور لعرضها'));
            }

            final surahs = state.surahs;
            final filtered = _filterSurahs(surahs);

            final resolved = _resolvePosition(surahs);
            final lastReadNumber = resolved == null
                ? null
                : surahs[resolved.surahIndex].number;

            final indexByNumber = {
              for (var i = 0; i < surahs.length; i++) surahs[i].number: i,
            };

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                _buildAppBar(theme),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  sliver: SliverList.list(
                    children: [
                      _buildHero(context, surahs),
                      const SizedBox(height: 14),
                      _buildShortcuts(context, surahs),
                      const SizedBox(height: 26),
                      _buildSectionTitle(
                        context,
                        'فهرس السور',
                        subtitle: _searchQuery.isEmpty
                            ? '${surahs.length} سورة'
                            : '${filtered.length} نتيجة',
                      ),
                      const SizedBox(height: 4),
                    ],
                  ),
                ),
                // البحث بيفضل ثابت فوق وانت بتنزل في الفهرس
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _PinnedHeaderDelegate(
                    height: 68,
                    background: theme.scaffoldBackgroundColor,
                    borderColor: theme.dividerColor.withValues(alpha: 0.25),
                    child: _buildSearchField(theme),
                  ),
                ),
                if (filtered.isEmpty)
                  SliverToBoxAdapter(child: _buildNoResults(theme))
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                    sliver: SliverList.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 9),
                      itemBuilder: (context, i) {
                        final surah = filtered[i];
                        return _buildSurahTile(
                          context,
                          surah,
                          isLastRead: surah.number == lastReadNumber,
                          onTap: () => _openReading(
                            surahs: surahs,
                            surahIndex: indexByNumber[surah.number] ?? 0,
                          ),
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PinnedHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double height;
  final Color background;
  final Color borderColor;
  final Widget child;

  const _PinnedHeaderDelegate({
    required this.height,
    required this.background,
    required this.borderColor,
    required this.child,
  });

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    // خط خفيف تحت البحث لما القائمة تعدّي تحته
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        border: overlapsContent
            ? Border(bottom: BorderSide(color: borderColor))
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: child,
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _PinnedHeaderDelegate oldDelegate) => true;
}

/// نقشة نجمة ثمانية (مربعان متداخلان) تتكرر على المساحة.
/// نفس الرسّامة المستخدمة في شاشات الأذكار. الأفضل تتنقل لملف مشترك.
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
          canvas.drawPath(_square(Offset(x, y), radius, start), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StarPatternPainter old) =>
      old.color != color || old.cell != cell;
}

/// نجمة ثمانية واحدة مملوءة بحد، تُستخدم كخلفية لرقم السورة.
class _StarBadgePainter extends CustomPainter {
  const _StarBadgePainter({required this.fill, required this.stroke});

  final Color fill;
  final Color stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 2;

    final star = Path.combine(
      PathOperation.union,
      _square(center, radius, 0),
      _square(center, radius, math.pi / 4),
    );

    canvas.drawPath(
      star,
      Paint()
        ..color = fill
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      star,
      Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _StarBadgePainter old) =>
      old.fill != fill || old.stroke != stroke;
}

Path _square(Offset center, double radius, double startAngle) {
  final path = Path();
  for (var i = 0; i < 4; i++) {
    final angle = startAngle + i * math.pi / 2;
    final point = Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );
    if (i == 0) {
      path.moveTo(point.dx, point.dy);
    } else {
      path.lineTo(point.dx, point.dy);
    }
  }
  return path..close();
}