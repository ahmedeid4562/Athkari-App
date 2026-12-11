import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/api/quran_partition_local_data.dart';
import '../../data/api/quran_preferences_service.dart';
import '../../data/model/quran_partition_model.dart';
import '../../data/model/quran_surah_model.dart';

class QuranReadingScreen extends StatefulWidget {
  final List<QuranSurahModel> surahs;
  final int initialIndex;
  final int initialAyah;

  const QuranReadingScreen({
    super.key,
    required this.surahs,
    required this.initialIndex,
    required this.initialAyah,
  });

  @override
  State<QuranReadingScreen> createState() => _QuranReadingScreenState();
}

class _QuranReadingScreenState extends State<QuranReadingScreen> {
  static const int _totalPages = 604;
  static const String _lastPageKey = 'quran_images_last_page';

  static const Color _green = Color(0xFF263C32);
  static const Color _gold = Color(0xFFC5A15B);
  static const Color _cream = Color(0xFFF8F0DC);

  static const Duration _controlsDuration = Duration(milliseconds: 220);

  final QuranPartitionLocalData _partitionData = QuranPartitionLocalData();
  final QuranPreferencesService _preferencesService =
      QuranPreferencesService();

  PageController? _pageController;

  // بحث سريع عن السورة بدل اللف على القائمة كل build
  late final Map<int, QuranSurahModel> _surahByNumber = {
    for (final surah in widget.surahs) surah.number: surah,
  };

  Map<int, QuranPartitionModel> _pageMap = {};
  List<QuranPartitionModel> _juzs = [];
  List<QuranPartitionModel> _quarters = [];

  int _currentPage = 1;
  int? _currentJuz;
  int? _currentQuarter;

  // قيمة السلايدر أثناء السحب (قبل الانتقال الفعلي)
  int? _sliderPreview;

  bool _isLoading = true;
  bool _hasError = false;
  bool _showControls = true;
  bool _isBookmarked = false;
  bool _isBookmarkSaving = false;

  Timer? _saveDebounce;
  Future<void> _saveQueue = Future<void>.value();

  QuranPartitionModel? get _currentPageInfo => _pageMap[_currentPage];

  QuranSurahModel? get _currentSurah =>
      _surahByNumber[_currentPageInfo?.surahNumber];

  int? get _currentHizb {
    final q = _currentQuarter;
    return q == null ? null : ((q - 1) ~/ 4) + 1;
  }

  int? get _quarterInHizb {
    final q = _currentQuarter;
    return q == null ? null : ((q - 1) % 4) + 1;
  }

  // ───────────────────────── دورة الحياة

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _loadReader();
  }

  @override
  void dispose() {
    if (_saveDebounce?.isActive ?? false) {
      _saveDebounce!.cancel();
      _saveCurrentPage();
    }
    _pageController?.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  // ───────────────────────── تحميل المصحف

  static bool _isAtOrBefore(QuranPartitionModel m, int surah, int ayah) =>
      m.surahNumber < surah || (m.surahNumber == surah && m.ayahNumber <= ayah);

  /// آخر علامة (صفحة/جزء/ربع) تبدأ عند الآية دي أو قبلها.
  /// القائمة لازم تكون مرتبة.
  QuranPartitionModel? _lastMarkerAtOrBefore(
    List<QuranPartitionModel> markers,
    int surah,
    int ayah,
  ) {
    QuranPartitionModel? result;
    for (final marker in markers) {
      if (!_isAtOrBefore(marker, surah, ayah)) break;
      result = marker;
    }
    return result;
  }

  /// بنحسب الجزء والربع مرة واحدة لكل صفحة، مش في كل build.
  void _refreshPageMeta() {
    final info = _currentPageInfo;
    if (info == null) {
      _currentJuz = null;
      _currentQuarter = null;
      return;
    }
    _currentJuz = _lastMarkerAtOrBefore(
      _juzs,
      info.surahNumber,
      info.ayahNumber,
    )?.index;
    _currentQuarter = _lastMarkerAtOrBefore(
      _quarters,
      info.surahNumber,
      info.ayahNumber,
    )?.index;
  }

  Future<void> _loadReader() async {
    try {
      final results = await Future.wait<List<QuranPartitionModel>>([
        _partitionData.loadPages(),
        _partitionData.loadJuzs(),
        _partitionData.loadQuarters(),
      ]);

      int byIndex(QuranPartitionModel a, QuranPartitionModel b) =>
          a.index.compareTo(b.index);

      final pages = results[0]..sort(byIndex);
      final juzs = results[1]..sort(byIndex);
      final quarters = results[2]..sort(byIndex);

      final i = widget.initialIndex;
      final surahNumber = (i >= 0 && i < widget.surahs.length)
          ? widget.surahs[i].number
          : 1;

      final initialPage =
          (_lastMarkerAtOrBefore(
                    pages,
                    surahNumber,
                    widget.initialAyah,
                  )?.index ??
                  1)
              .clamp(1, _totalPages);

      if (!mounted) return;

      _pageController?.dispose();

      setState(() {
        _pageMap = {for (final page in pages) page.index: page};
        _juzs = juzs;
        _quarters = quarters;
        _currentPage = initialPage;
        _pageController = PageController(initialPage: initialPage - 1);
        _refreshPageMeta();
        _isLoading = false;
        _hasError = false;
      });

      _precacheAround(initialPage);
      await _updateBookmarkStatus();
      await _saveCurrentPage();
    } catch (error) {
      debugPrint('Quran loading error: $error');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  void _retry() {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    _loadReader();
  }

  // ───────────────────────── صور الصفحات

  bool get _isLandscape {
    final size = MediaQuery.sizeOf(context);
    return size.width > size.height;
  }

  /// نفس الـ provider بيُستخدم في العرض وفي الـ precache،
  /// عشان الكاش يشتغل فعلاً (لازم المفتاح يكون واحد).
  /// في الطولي: الصورة بتتفك بمقاس الشاشة بالظبط فتملاها من غير فراغ.
  /// في العرضي: بعرض الشاشة وتعمل scroll لتحت.
  ImageProvider _pageProvider(int page) {
    final mq = MediaQuery.of(context);
    final area = mq.padding.deflateSize(mq.size);
    final dpr = mq.devicePixelRatio;
    final asset = AssetImage('assets/data/quran/pages/$page.png');

    if (_isLandscape) {
      return ResizeImage(
        asset,
        width: (area.width * dpr).round(),
        policy: ResizeImagePolicy.fit,
      );
    }

    return ResizeImage(
      asset,
      width: (area.width * dpr).round(),
      height: (area.height * dpr).round(),
      policy: ResizeImagePolicy.exact,
    );
  }

  void _precacheAround(int page) {
    for (final p in [page - 1, page + 1]) {
      if (p >= 1 && p <= _totalPages) {
        precacheImage(_pageProvider(p), context, onError: (_, _) {});
      }
    }
  }

  // ───────────────────────── حفظ الصفحة

  Future<void> _saveCurrentPage() {
    final page = _currentPage;
    final info = _currentPageInfo;

    final operation = _saveQueue.then((_) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_lastPageKey, page);

      if (info != null) {
        await _preferencesService.saveLastPosition(
          surahNumber: info.surahNumber,
          ayahNumber: info.ayahNumber,
        );
      }
    });

    _saveQueue = operation.catchError((Object error, StackTrace _) {
      debugPrint('Save Quran page error: $error');
    });

    return _saveQueue;
  }

  void _scheduleSaveCurrentPage() {
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) _saveCurrentPage();
    });
  }

  // ───────────────────────── العلامة المرجعية

  bool _isStillOn(QuranPartitionModel info) {
    final current = _currentPageInfo;
    return current != null &&
        current.surahNumber == info.surahNumber &&
        current.ayahNumber == info.ayahNumber;
  }

  Future<void> _updateBookmarkStatus() async {
    final info = _currentPageInfo;
    if (info == null) return;

    final saved = await _preferencesService.isBookmarked(
      surahNumber: info.surahNumber,
      ayahNumber: info.ayahNumber,
    );

    if (!mounted || !_isStillOn(info)) return;
    setState(() => _isBookmarked = saved);
  }

  Future<void> _toggleBookmark() async {
    if (_isBookmarkSaving || _isLoading) return;

    final info = _currentPageInfo;
    if (info == null) return;

    final previousValue = _isBookmarked;
    final newValue = !previousValue;

    HapticFeedback.selectionClick();

    setState(() {
      _isBookmarked = newValue;
      _isBookmarkSaving = true;
    });

    try {
      if (newValue) {
        await _preferencesService.addBookmark(
          surahNumber: info.surahNumber,
          ayahNumber: info.ayahNumber,
        );
      } else {
        await _preferencesService.removeBookmark(
          surahNumber: info.surahNumber,
          ayahNumber: info.ayahNumber,
        );
      }
    } catch (error) {
      debugPrint('Bookmark error: $error');
      if (!mounted) return;

      if (_isStillOn(info)) {
        setState(() => _isBookmarked = previousValue);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لم يتم حفظ العلامة، حاول مرة أخرى')),
      );
    } finally {
      if (mounted) setState(() => _isBookmarkSaving = false);
    }
  }

  // ───────────────────────── التنقل

  void _onPageChanged(int index) {
    setState(() {
      _currentPage = index + 1;
      _isBookmarked = false;
      _refreshPageMeta();
    });

    _precacheAround(_currentPage);
    _scheduleSaveCurrentPage();
    _updateBookmarkStatus();
  }

  void _goToPage(int page) {
    final controller = _pageController;
    if (page < 1 || page > _totalPages) return;
    if (controller == null || !controller.hasClients) return;
    controller.jumpToPage(page - 1);
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
  }

  Future<void> _showPagePicker() async {
    final selectedPage = await showDialog<int>(
      context: context,
      builder: (_) =>
          _PagePickerDialog(initialPage: _currentPage, totalPages: _totalPages),
    );

    if (selectedPage != null && mounted) _goToPage(selectedPage);
  }

  // ───────────────────────── الواجهة

  Widget _buildPage(int page) {
    // في المصحف الصفحات الفردية على اليمين، فالكعب على شمالها.
    // وانت بتقلّب، كعب الصفحتين بيتقابلوا فيبان خط أسود بينهم.
    final spineOnLeft = page.isOdd;
    final landscape = _isLandscape;

    final image = Image(
      image: _pageProvider(page),
      fit: landscape ? BoxFit.fitWidth : BoxFit.fill,
      width: double.infinity,
      height: landscape ? null : double.infinity,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      semanticLabel: 'صفحة $page',
      errorBuilder: (context, error, stackTrace) => const Center(
        child: Text('تعذّر عرض هذه الصفحة', style: TextStyle(color: _green)),
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _toggleControls,
      child: ColoredBox(
        color: _cream,
        // SafeArea عشان النوتش ميغطيش أول سطر
        child: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              landscape ? SingleChildScrollView(child: image) : image,
              Positioned(
                top: 0,
                bottom: 0,
                left: spineOnLeft ? 0 : null,
                right: spineOnLeft ? null : 0,
                width: 12,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: spineOnLeft
                            ? Alignment.centerLeft
                            : Alignment.centerRight,
                        end: spineOnLeft
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        colors: [
                          Colors.black,
                          Colors.black.withValues(alpha: 0.35),
                          Colors.black.withValues(alpha: 0.0),
                        ],
                        stops: const [0.0, 0.3, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// يظهر ويختفي بحركة بسيطة، ومايستقبلش لمس وهو مخفي.
  Widget _animatedControls({
    required Widget child,
    required Offset hiddenOffset,
  }) {
    return IgnorePointer(
      ignoring: !_showControls,
      child: AnimatedSlide(
        offset: _showControls ? Offset.zero : hiddenOffset,
        duration: _controlsDuration,
        curve: Curves.easeOutCubic,
        child: AnimatedOpacity(
          opacity: _showControls ? 1 : 0,
          duration: _controlsDuration,
          child: child,
        ),
      ),
    );
  }

  /// شريط عايم بحواف دايرية وحد ذهبي خفيف، بدل التدرّج اللي كان بيغطي الصفحة.
  Widget _floatingBar({required Widget child, required EdgeInsets padding}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      padding: padding,
      decoration: BoxDecoration(
        color: _green.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: _gold.withValues(alpha: 0.4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _circleButton({
    required VoidCallback onPressed,
    required String tooltip,
    required Widget icon,
  }) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: icon,
      style: IconButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha: 0.10),
        fixedSize: const Size(42, 42),
        shape: const CircleBorder(),
      ),
    );
  }

  Widget _buildTopBar() {
    final surah = _currentSurah;
    final juz = _currentJuz;
    final hizb = _currentHizb;
    final quarter = _quarterInHizb;

    final details = [
      if (juz != null) 'الجزء $juz',
      if (hizb != null) 'الحزب $hizb',
      if (quarter != null && quarter > 1) 'الربع $quarter',
    ].join('  ‏|  ');

    return SafeArea(
      bottom: false,
      child: _floatingBar(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          children: [
            _circleButton(
              onPressed: () => Navigator.maybePop(context),
              tooltip: 'رجوع',
              icon: const BackButtonIcon(),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    surah != null ? 'سورة ${surah.name}' : 'القرآن الكريم',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _gold,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (details.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      details,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 6),
            _circleButton(
              onPressed: _toggleBookmark,
              tooltip: _isBookmarked ? 'إزالة العلامة' : 'إضافة علامة',
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                transitionBuilder: (child, anim) =>
                    ScaleTransition(scale: anim, child: child),
                child: Icon(
                  _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  key: ValueKey(_isBookmarked),
                  color: _isBookmarked ? _gold : Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    final shownPage = _sliderPreview ?? _currentPage;

    return SafeArea(
      top: false,
      child: _floatingBar(
        padding: const EdgeInsets.fromLTRB(10, 8, 16, 8),
        child: Row(
          children: [
            // الضغط على الرقم يفتح نافذة الانتقال
            Material(
              color: _gold,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: _showPagePicker,
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$shownPage',
                        style: const TextStyle(
                          color: _green,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          fontFeatures: [ui.FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.unfold_more_rounded,
                        color: _green,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4,
                  activeTrackColor: _gold,
                  inactiveTrackColor: Colors.white24,
                  thumbColor: _gold,
                  overlayColor: _gold.withValues(alpha: 0.2),
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 8,
                  ),
                ),
                // الاتجاه RTL: صفحة 1 على اليمين زي المصحف
                child: Slider(
                  min: 1,
                  max: _totalPages.toDouble(),
                  value: shownPage.toDouble(),
                  onChanged: (v) => setState(() => _sliderPreview = v.round()),
                  onChangeEnd: (v) {
                    setState(() => _sliderPreview = null);
                    _goToPage(v.round());
                  },
                ),
              ),
            ),
            Text(
              '$_totalPages',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return const Scaffold(
      backgroundColor: _cream,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 38,
              height: 38,
              child: CircularProgressIndicator(color: _gold, strokeWidth: 3),
            ),
            SizedBox(height: 16),
            Text(
              'جاري تحميل المصحف',
              style: TextStyle(color: _green, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessage({required String text, VoidCallback? onRetry}) {
    return Scaffold(
      backgroundColor: _cream,
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _gold.withValues(alpha: 0.14),
                    border: Border.all(color: _gold.withValues(alpha: 0.4)),
                  ),
                  child: const Icon(
                    Icons.menu_book_outlined,
                    size: 44,
                    color: _gold,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: _green,
                    fontSize: 16,
                    height: 1.7,
                  ),
                ),
                const SizedBox(height: 20),
                if (onRetry != null)
                  FilledButton(
                    onPressed: onRetry,
                    style: FilledButton.styleFrom(
                      backgroundColor: _green,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text('إعادة المحاولة'),
                  ),
                TextButton(
                  onPressed: () => Navigator.maybePop(context),
                  style: TextButton.styleFrom(foregroundColor: _green),
                  child: const Text('رجوع'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return _buildLoading();

    final controller = _pageController;

    if (_hasError || _pageMap.isEmpty || controller == null) {
      return _buildMessage(
        text:
            'لم يتم تحميل صفحات المصحف.\nتأكد من وجود ملفات البيانات ثم حاول مرة أخرى.',
        onRetry: _retry,
      );
    }

    // المصحف دايمًا من اليمين للشمال، مهما كانت لغة التطبيق.
    // في RTL الـ PageView بيقلب الصفحات صح من غير reverse.
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _cream,
        body: Stack(
          children: [
            Positioned.fill(
              child: PageView.builder(
                controller: controller,
                itemCount: _totalPages,
                onPageChanged: _onPageChanged,
                itemBuilder: (context, index) => _buildPage(index + 1),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _animatedControls(
                hiddenOffset: const Offset(0, -1.2),
                child: _buildTopBar(),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _animatedControls(
                hiddenOffset: const Offset(0, 1.2),
                child: _buildBottomBar(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// بيحوّل الأرقام العربية والفارسية (٠-٩ / ۰-۹) لأرقام إنجليزية،
/// عشان يقدر المستخدم يكتب رقم الصفحة من كيبورد عربي.
/// (digitsOnly لوحده كان بيرفضها.)
class _LatinDigitsFormatter extends TextInputFormatter {
  const _LatinDigitsFormatter();

  static const _arabic = '٠١٢٣٤٥٦٧٨٩';
  static const _persian = '۰۱۲۳۴۵۶۷۸۹';

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.split('').map((c) {
      final a = _arabic.indexOf(c);
      if (a != -1) return '$a';
      final p = _persian.indexOf(c);
      if (p != -1) return '$p';
      return c;
    }).join();

    return newValue.copyWith(text: text);
  }
}

/// نافذة الانتقال لصفحة.
/// الـ controller بيتعمل ويتقفل جوه الـ widget نفسها، فمش هيتستخدم
/// بعد ما يتعمله dispose حتى لو أنيميشن قفل النافذة لسه شغال.
class _PagePickerDialog extends StatefulWidget {
  final int initialPage;
  final int totalPages;

  const _PagePickerDialog({
    required this.initialPage,
    required this.totalPages,
  });

  @override
  State<_PagePickerDialog> createState() => _PagePickerDialogState();
}

class _PagePickerDialogState extends State<_PagePickerDialog> {
  static const Color _green = _QuranReadingScreenState._green;
  static const Color _gold = _QuranReadingScreenState._gold;
  static const Color _cream = _QuranReadingScreenState._cream;

  late final TextEditingController _controller;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final text = '${widget.initialPage}';
    _controller = TextEditingController(text: text)
      ..selection = TextSelection(baseOffset: 0, extentOffset: text.length);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final page = int.tryParse(_controller.text.trim());
    if (page == null || page < 1 || page > widget.totalPages) {
      setState(() {
        _errorMessage = 'اكتب رقمًا من 1 إلى ${widget.totalPages}';
      });
      return;
    }
    Navigator.pop(context, page);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: _cream,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: BorderSide(color: _gold.withValues(alpha: 0.4)),
        ),
        icon: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _gold.withValues(alpha: 0.18),
          ),
          child: const Icon(Icons.auto_stories_rounded, color: _green),
        ),
        title: const Text(
          'الانتقال إلى صفحة',
          textAlign: TextAlign.center,
          style: TextStyle(color: _green, fontWeight: FontWeight.w800),
        ),
        content: TextField(
          controller: _controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          cursorColor: _green,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: _green,
          ),
          inputFormatters: [
            const _LatinDigitsFormatter(),
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(3),
          ],
          textInputAction: TextInputAction.go,
          onSubmitted: (_) => _submit(),
          onChanged: (_) {
            if (_errorMessage != null) setState(() => _errorMessage = null);
          },
          decoration: InputDecoration(
            hintText: 'من 1 إلى ${widget.totalPages}',
            errorText: _errorMessage,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: _gold.withValues(alpha: 0.4)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: _gold.withValues(alpha: 0.4)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: _gold, width: 2),
            ),
          ),
        ),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(foregroundColor: _green),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: _submit,
            style: FilledButton.styleFrom(
              backgroundColor: _green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text('انتقال'),
          ),
        ],
      ),
    );
  }
}