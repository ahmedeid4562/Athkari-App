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
  final TextEditingController _searchController = TextEditingController();
  final QuranPreferencesService _preferencesService =
      QuranPreferencesService();

  // 🐞 كان FutureBuilder وكل ما ترجع من المصحف بيتعمله Future جديد،
  // فالكارت كان بيوري loading لحظة ويقفز. دلوقتي القيمة متخزنة في الـ state
  // والـ loading بيظهر أول مرة بس.
  Map<String, int>? _lastPosition;
  bool _isPositionLoading = true;

  String _searchQuery = '';

  static const Color _gold = Color(0xFFC6A15B);
  static const Color _green = Color(0xFF176B55);

  @override
  void initState() {
    super.initState();
    _refreshLastPosition();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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

  // ✅ مكان واحد بيتحقق من آخر موضع (كان مكتوب مرتين بنفس المنطق)
  ({int surahIndex, int ayah})? _resolvePosition(
    List<QuranSurahModel> surahs,
  ) {
    final position = _lastPosition;
    if (position == null) return null;

    final index = surahs.indexWhere((s) => s.number == position['surah']);
    if (index < 0) return null;

    final ayah = position['ayah'] ?? 1;
    if (ayah < 1 || ayah > surahs[index].ayahCount) return null;

    return (surahIndex: index, ayah: ayah);
  }

  Future<void> _openReading({
    required List<QuranSurahModel> surahs,
    required int surahIndex,
    int ayahNumber = 1,
  }) async {
    FocusScope.of(context).unfocus(); // ✅ يقفل الكيبورد لو البحث مفتوح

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

  Future<void> _openMushaf(List<QuranSurahModel> surahs) async {
    final resolved = _resolvePosition(surahs);

    await _openReading(
      surahs: surahs,
      surahIndex: resolved?.surahIndex ?? 0,
      ayahNumber: resolved?.ayah ?? 1,
    );
  }

  Future<void> _openBookmarks(List<QuranSurahModel> surahs) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => QuranBookmarksScreen(surahs: surahs)),
    );
    await _refreshLastPosition();
  }

  Future<void> _openPartitions(List<QuranSurahModel> surahs) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => QuranPartitionScreen(surahs: surahs)),
    );
    await _refreshLastPosition();
  }

  void _openKhatmDua() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const QuranKhatmDuaScreen()),
    );
  }

  // ===== البحث =====

  String _normalizeNumbers(String value) {
    const arabicNumbers = '٠١٢٣٤٥٦٧٨٩';
    const persianNumbers = '۰۱۲۳۴۵۶۷۸۹';

    return value.split('').map((character) {
      final arabicIndex = arabicNumbers.indexOf(character);
      if (arabicIndex != -1) return arabicIndex.toString();

      final persianIndex = persianNumbers.indexOf(character);
      if (persianIndex != -1) return persianIndex.toString();

      return character;
    }).join();
  }

  // 🐞 البحث كان حرفي: "الاسراء" ما تلاقيش "الإسراء"، و"سورة البقرة"
  // ما تلاقيش حاجة، و"فاطر" مع تشكيل في البيانات ما يطلعش.
  // دلوقتي بنوحّد الهمزات والتاء المربوطة والألف المقصورة ونشيل التشكيل.
  String _normalizeArabic(String value) {
    return _normalizeNumbers(value)
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
        .replaceAll(RegExp('[أإآٱ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceFirst(RegExp(r'^سوره\s*'), '')
        .trim();
  }

  List<QuranSurahModel> _filterSurahs(List<QuranSurahModel> surahs) {
    final query = _normalizeArabic(_searchQuery);
    if (query.isEmpty) return surahs;

    return surahs.where((surah) {
      return _normalizeArabic(surah.name).contains(query) ||
          surah.number.toString() == query;
    }).toList();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _searchQuery = '');
  }

  int _getCompletedAyahs(
    List<QuranSurahModel> surahs,
    int surahNumber,
    int ayahNumber,
  ) {
    int completed = 0;

    for (final surah in surahs) {
      if (surah.number == surahNumber) {
        completed += ayahNumber - 1;
        break;
      }
      completed += surah.ayahCount;
    }

    return completed;
  }

  // ===== الواجهة =====

  Widget _buildHeader(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: isDark
              ? const [Color(0xFF164D40), Color(0xFF102F29)]
              : const [Color(0xFF21836A), Color(0xFF125442)],
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      // ✅ نفس مشكلة كارت الآية في الرئيسية: الـ padding اتنقل جوه الـ Stack
      // عشان أيقونة المسجد تتقص على حافة الكارت مش جوه بـ 22 بكسل
      child: Stack(
        children: [
          Positioned(
            left: -12,
            top: -18,
            child: Icon(
              Icons.mosque_rounded,
              size: 125,
              color: Colors.white.withValues(alpha: 0.07),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.13),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.menu_book_rounded,
                        color: _gold,
                        size: 27,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'القرآن الكريم',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const Text(
                  'وَرَتِّلِ الْقُرْآنَ تَرْتِيلًا',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    height: 1.7,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'رحلة من الطمأنينة تبدأ بآية',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _gold.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: _gold.withValues(alpha: 0.5)),
                  ),
                  child: const Text(
                    '١١٤ سورة  •  ٣٠ جزءًا',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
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

  Widget _buildContinueReading(
    BuildContext context,
    List<QuranSurahModel> surahs,
  ) {
    final theme = Theme.of(context);
    final resolved = _resolvePosition(surahs);
    final surah = resolved == null ? null : surahs[resolved.surahIndex];
    final ayahNumber = resolved?.ayah ?? 1;
    final hasPosition = surah != null;

    final totalAyahs = surahs.fold<int>(0, (t, s) => t + s.ayahCount);
    final completedAyahs = hasPosition
        ? _getCompletedAyahs(surahs, surah.number, ayahNumber)
        : 0;
    final progress = totalAyahs == 0 ? 0.0 : completedAyahs / totalAyahs;
    final percentage = (progress * 100).round();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: _green.withValues(alpha: 0.16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: _green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.bookmark_added_rounded,
                  color: _green,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'متابعة القراءة',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      hasPosition
                          ? 'أكمل من حيث وصلت'
                          : 'ابدأ رحلتك مع القرآن الكريم',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.auto_stories_rounded, color: _gold, size: 28),
            ],
          ),
          const SizedBox(height: 18),
          if (_isPositionLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(8),
                child: CircularProgressIndicator(),
              ),
            )
          else ...[
            if (hasPosition) ...[
              Text(
                'سورة ${surah.name}',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 5),
              Text('الآية $ayahNumber', style: theme.textTheme.bodyMedium),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('تقدم القراءة', style: theme.textTheme.bodySmall),
                  Text(
                    '$percentage%',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  minHeight: 8,
                  backgroundColor:
                      theme.colorScheme.primary.withValues(alpha: 0.12),
                ),
              ),
            ] else
              Text(
                'ابدأ القراءة الآن، وسيتم حفظ آخر موضع وصلت إليه تلقائيًا.',
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.7),
              ),
            const SizedBox(height: 17),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _openMushaf(surahs),
                icon: const Icon(Icons.menu_book_rounded),
                label: Text(hasPosition ? 'استكمال القراءة' : 'ابدأ القراءة'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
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
    final radius = BorderRadius.circular(19);

    // ✅ Ink بدل Container عشان تأثير الضغط يبان فوق الإطار
    return Material(
      color: theme.cardColor,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 17),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: color.withValues(alpha: 0.17)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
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
          width: 4,
          height: 27,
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
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 3),
                Text(subtitle, style: theme.textTheme.bodySmall),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSurahTile(
    BuildContext context,
    QuranSurahModel surah,
    VoidCallback onTap,
  ) {
    final theme = Theme.of(context);

    return Material(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: _green.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Center(
                  child: Text(
                    '${surah.number}',
                    style: const TextStyle(
                      color: _green,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      surah.name,
                      textDirection: TextDirection.rtl,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${surah.ayahCount} آية',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 17,
                color: _gold,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField(ThemeData theme) {
    return TextField(
      controller: _searchController,
      onChanged: (value) => setState(() => _searchQuery = value),
      textInputAction: TextInputAction.search,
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
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: theme.dividerColor.withValues(alpha: 0.3),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _green, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildNoResults(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 35),
      child: Column(
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 55,
            color: theme.colorScheme.secondary,
          ),
          const SizedBox(height: 12),
          const Text(
            'لم يتم العثور على سورة',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
          const SizedBox(height: 7),
          const Text(
            'تأكد من كتابة اسم السورة أو رقمها',
            textAlign: TextAlign.center,
          ),
          TextButton(
            onPressed: _clearSearch,
            child: const Text('عرض جميع السور'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocProvider(
      create: (_) => QuranCubit(QuranLocalData())..loadSurahs(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'القرآن الكريم',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: BlocBuilder<QuranCubit, QuranState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.error != null) {
              return Center(
                child: Padding(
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
                        'حدث خطأ أثناء تحميل القرآن الكريم',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(state.error!, textAlign: TextAlign.center),
                      const SizedBox(height: 15),
                      ElevatedButton(
                        onPressed: () =>
                            context.read<QuranCubit>().loadSurahs(),
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (state.surahs.isEmpty) {
              return const Center(child: Text('لا توجد سور لعرضها'));
            }

            final surahs = state.surahs;
            final filteredSurahs = _filterSurahs(surahs);

            // ✅ رقم كل سورة في القائمة الأصلية مرة واحدة
            // بدل indexOf جوه اللوب لكل سورة
            final indexByNumber = {
              for (var i = 0; i < surahs.length; i++) surahs[i].number: i,
            };

            // ✅ CustomScrollView: السور بتتبني وقت ما تظهر بس (lazy)
            // بدل ما الـ 114 كارت يتبنوا مع كل حرف بتكتبه في البحث
            return CustomScrollView(
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  sliver: SliverList.list(
                    children: [
                      _buildHeader(context),
                      const SizedBox(height: 18),
                      _buildContinueReading(context, surahs),
                      const SizedBox(height: 25),
                      _buildSectionTitle(
                        context,
                        'مكتبة القرآن الكريم',
                        subtitle: 'اختر ما تريد الوصول إليه',
                      ),
                      const SizedBox(height: 13),
                      Row(
                        children: [
                          Expanded(
                            child: _buildShortcut(
                              context: context,
                              icon: Icons.auto_stories_rounded,
                              title: 'المصحف',
                              color: _green,
                              onTap: () => _openMushaf(surahs),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildShortcut(
                              context: context,
                              icon: Icons.bookmarks_rounded,
                              title: 'المحفوظات',
                              color: _gold,
                              onTap: () => _openBookmarks(surahs),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildShortcut(
                              context: context,
                              icon: Icons.grid_view_rounded,
                              title: 'الأجزاء',
                              color: const Color(0xFF5686A0),
                              onTap: () => _openPartitions(surahs),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildShortcut(
                        context: context,
                        icon: Icons.volunteer_activism_rounded,
                        title: 'دعاء ختم القرآن الكريم',
                        color: _gold,
                        onTap: _openKhatmDua,
                      ),
                      const SizedBox(height: 27),
                      _buildSectionTitle(
                        context,
                        'فهرس السور',
                        subtitle: '١١٤ سورة من القرآن الكريم',
                      ),
                      const SizedBox(height: 13),
                      _buildSearchField(theme),
                      const SizedBox(height: 15),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _searchQuery.isEmpty ? 'جميع السور' : 'نتائج البحث',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${filteredSurahs.length} سورة',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (filteredSurahs.isEmpty) _buildNoResults(theme),
                    ],
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                  sliver: SliverList.builder(
                    itemCount: filteredSurahs.length,
                    itemBuilder: (context, i) {
                      final surah = filteredSurahs[i];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: _buildSurahTile(
                          context,
                          surah,
                          () => _openReading(
                            surahs: surahs,
                            surahIndex: indexByNumber[surah.number] ?? 0,
                          ),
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