import 'dart:async';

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

  PageController? _pageController;

  final QuranPartitionLocalData _partitionData = QuranPartitionLocalData();

  final QuranPreferencesService _preferencesService =
      QuranPreferencesService();

  Map<int, QuranPartitionModel> _pageMap = {};
  List<QuranPartitionModel> _juzs = [];
  List<QuranPartitionModel> _quarters = [];

  int _currentPage = 1;

  bool _isLoading = true;
  bool _showControls = true;
  bool _isBookmarked = false;
  bool _isBookmarkSaving = false;

  Timer? _saveDebounce;
  Future<void> _saveQueue = Future<void>.value();

  QuranPartitionModel? get _currentPageInfo => _pageMap[_currentPage];

  QuranSurahModel? get _currentSurah {
    final info = _currentPageInfo;
    if (info == null) return null;

    for (final surah in widget.surahs) {
      if (surah.number == info.surahNumber) return surah;
    }

    return null;
  }

  QuranPartitionModel? _findCurrentMarker(
    List<QuranPartitionModel> markers,
  ) {
    final current = _currentPageInfo;
    if (current == null || markers.isEmpty) return null;

    QuranPartitionModel? result;

    for (final marker in markers) {
      final isBeforeOrEqual =
          marker.surahNumber < current.surahNumber ||
              (marker.surahNumber == current.surahNumber &&
                  marker.ayahNumber <= current.ayahNumber);

      if (isBeforeOrEqual) {
        result = marker;
      } else {
        break;
      }
    }

    return result;
  }

  int? get _currentJuz => _findCurrentMarker(_juzs)?.index;

  int? get _currentQuarter => _findCurrentMarker(_quarters)?.index;

  int? get _currentHizb {
    final quarter = _currentQuarter;
    if (quarter == null) return null;

    return ((quarter - 1) ~/ 4) + 1;
  }

  @override
  void initState() {
    super.initState();

    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersiveSticky,
    );

    _loadReader();
  }

  @override
  void dispose() {
    if (_saveDebounce?.isActive ?? false) {
      _saveDebounce!.cancel();
      _saveCurrentPage();
    }

    _pageController?.dispose();

    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
    );

    super.dispose();
  }

  // ===== تحميل المصحف =====

  Future<void> _loadReader() async {
    try {
      final results = await Future.wait<List<QuranPartitionModel>>([
        _partitionData.loadPages(),
        _partitionData.loadJuzs(),
        _partitionData.loadQuarters(),
      ]);

      final pages = results[0]
        ..sort((a, b) => a.index.compareTo(b.index));

      final juzs = results[1]
        ..sort((a, b) => a.index.compareTo(b.index));

      final quarters = results[2]
        ..sort((a, b) => a.index.compareTo(b.index));

      final index = widget.initialIndex;

      final surahNumber =
          (index >= 0 && index < widget.surahs.length)
              ? widget.surahs[index].number
              : 1;

      final initialPage = _findPageForAyah(
        surahNumber,
        widget.initialAyah,
        pages,
      );

      if (!mounted) return;

      setState(() {
        _pageMap = {
          for (final page in pages) page.index: page,
        };

        _juzs = juzs;
        _quarters = quarters;

        _currentPage = initialPage;

        _pageController = PageController(
          initialPage: initialPage - 1,
        );

        _isLoading = false;
      });

      _precacheAround(initialPage);

      await _updateBookmarkStatus();
      await _saveCurrentPage();
    } catch (error) {
      debugPrint('Quran loading error: $error');

      if (!mounted) return;

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('حدث خطأ أثناء تحميل صفحات المصحف'),
        ),
      );
    }
  }

  int _findPageForAyah(
    int surahNumber,
    int ayahNumber,
    List<QuranPartitionModel> pages,
  ) {
    if (pages.isEmpty) return 1;

    int result = 1;

    for (final page in pages) {
      final isBeforeOrEqual =
          page.surahNumber < surahNumber ||
              (page.surahNumber == surahNumber &&
                  page.ayahNumber <= ayahNumber);

      if (isBeforeOrEqual) {
        result = page.index;
      } else {
        break;
      }
    }

    return result.clamp(1, _totalPages).toInt();
  }

  // ===== صور الصفحات =====

  ImageProvider _pageProvider(int page) {
    final mq = MediaQuery.of(context);

    final width =
        (mq.size.shortestSide * mq.devicePixelRatio).round();

    return ResizeImage(
      AssetImage('assets/data/quran/pages/$page.png'),
      width: width,
      policy: ResizeImagePolicy.fit,
    );
  }

  void _precacheAround(int page) {
    for (final p in [page - 1, page + 1]) {
      if (p >= 1 && p <= _totalPages) {
        precacheImage(
          _pageProvider(p),
          context,
          onError: (_, __) {},
        );
      }
    }
  }

  // ===== الحفظ =====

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

    _saveQueue = operation.catchError(
      (Object error, StackTrace _) {
        debugPrint('Save Quran page error: $error');
      },
    );

    return _saveQueue;
  }

  void _scheduleSaveCurrentPage() {
    _saveDebounce?.cancel();

    _saveDebounce = Timer(
      const Duration(milliseconds: 400),
      () {
        if (mounted) _saveCurrentPage();
      },
    );
  }

  // ===== العلامة المرجعية =====

  Future<void> _updateBookmarkStatus() async {
    final info = _currentPageInfo;
    if (info == null) return;

    final saved = await _preferencesService.isBookmarked(
      surahNumber: info.surahNumber,
      ayahNumber: info.ayahNumber,
    );

    if (!mounted) return;

    final current = _currentPageInfo;

    if (current == null ||
        current.surahNumber != info.surahNumber ||
        current.ayahNumber != info.ayahNumber) {
      return;
    }

    setState(() => _isBookmarked = saved);
  }

  Future<void> _toggleBookmark() async {
    if (_isBookmarkSaving || _isLoading) return;

    final info = _currentPageInfo;
    if (info == null) return;

    final previousValue = _isBookmarked;
    final newValue = !previousValue;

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

      final current = _currentPageInfo;

      if (current != null &&
          current.surahNumber == info.surahNumber &&
          current.ayahNumber == info.ayahNumber) {
        setState(() => _isBookmarked = previousValue);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('حدث خطأ أثناء حفظ العلامة'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isBookmarkSaving = false);
      }
    }
  }

  // ===== الانتقال لصفحة =====

  void _goToPage(int page) {
    final controller = _pageController;

    if (page < 1 || page > _totalPages) return;
    if (controller == null || !controller.hasClients) return;

    controller.jumpToPage(page - 1);
  }

  Future<void> _showPagePicker() async {
    final controller = TextEditingController(
      text: _currentPage.toString(),
    );

    String? errorMessage;

    final selectedPage = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            void submit() {
              final page = int.tryParse(controller.text.trim());

              if (page == null ||
                  page < 1 ||
                  page > _totalPages) {
                setDialogState(() {
                  errorMessage = 'أدخل رقم صفحة من 1 إلى 604';
                });

                return;
              }

              Navigator.pop(dialogContext, page);
            }

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'الانتقال إلى صفحة',
                textAlign: TextAlign.center,
              ),
              content: TextField(
                controller: controller,
                autofocus: true,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                textInputAction: TextInputAction.go,
                onSubmitted: (_) => submit(),
                decoration: InputDecoration(
                  hintText: 'رقم الصفحة من 1 إلى 604',
                  errorText: errorMessage,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (_) {
                  if (errorMessage != null) {
                    setDialogState(() {
                      errorMessage = null;
                    });
                  }
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _green,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: submit,
                  child: const Text('انتقال'),
                ),
              ],
            );
          },
        );
      },
    );

    controller.dispose();

    if (selectedPage != null && mounted) {
      _goToPage(selectedPage);
    }
  }

  // ===== الواجهة =====

  Widget _topIcon({
    required IconData icon,
    required VoidCallback onPressed,
    String? tooltip,
    Color color = Colors.white,
  }) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(
        icon,
        color: color,
        size: 23,
      ),
    );
  }

  Widget _buildTopBar() {
    final surah = _currentSurah;

    return SafeArea(
      bottom: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 5,
        ),
        decoration: BoxDecoration(
          color: _green.withValues(alpha: 0.97),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _gold.withValues(alpha: 0.65),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            _topIcon(
              icon: Icons.arrow_back_ios_new,
              tooltip: 'رجوع',
              onPressed: () => Navigator.pop(context),
            ),
            _topIcon(
              icon: Icons.menu_book_outlined,
              tooltip: 'اختيار الصفحة',
              onPressed: _showPagePicker,
            ),
            _topIcon(
              icon: _isBookmarked
                  ? Icons.bookmark
                  : Icons.bookmark_border,
              tooltip: 'العلامة المرجعية',
              color: _isBookmarked ? _gold : Colors.white,
              onPressed: _toggleBookmark,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    surah?.name ?? 'القرآن الكريم',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'الجزء ${_currentJuz ?? '-'}'
                    ' • الحزب ${_currentHizb ?? '-'}'
                    ' • الربع ${_currentQuarter ?? '-'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFE6D5AE),
                      fontSize: 10,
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

  // ===== صورة صفحة المصحف =====

Widget _buildPageImage(int page) {
  return Container(
    color: _cream,
    alignment: Alignment.center,
    child: ClipRect(
      child: Transform.scale(
        scaleX: 1.0,
        scaleY: 1.26,
        child: Image.asset(
          'assets/data/quran/pages/$page.png',
          fit: BoxFit.fitWidth,
          width: double.infinity,
          height: double.infinity,
          filterQuality: FilterQuality.high,
          errorBuilder: (context, error, stackTrace) {
            return const Center(
              child: Text('تعذر تحميل صورة الصفحة'),
            );
          },
        ),
      ),
    ),
  );
}

  Widget _buildBottomBar() {
    return SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: _green.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: _gold.withValues(alpha: 0.7),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Text(
            'صفحة $_currentPage من $_totalPages',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: _cream,
        body: Center(
          child: CircularProgressIndicator(
            color: _green,
          ),
        ),
      );
    }

    final controller = _pageController;

    if (_pageMap.isEmpty || controller == null) {
      return const Scaffold(
        backgroundColor: _cream,
        body: Center(
          child: Text('لم يتم العثور على صفحات المصحف'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: _cream,
      body: Stack(
        children: [
          Positioned.fill(
            child: PageView.builder(
              controller: controller,
              itemCount: _totalPages,
              reverse: Directionality.of(context) ==
                  TextDirection.ltr,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index + 1;
                  _isBookmarked = false;
                });

                _precacheAround(_currentPage);
                _scheduleSaveCurrentPage();
                _updateBookmarkStatus();
              },
              itemBuilder: (context, index) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    setState(() {
                      _showControls = !_showControls;
                    });
                  },
                  child: _buildPageImage(index + 1),
                );
              },
            ),
          ),
          if (_showControls) ...[
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _buildTopBar(),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildBottomBar(),
            ),
          ],
        ],
      ),
    );
  }
}