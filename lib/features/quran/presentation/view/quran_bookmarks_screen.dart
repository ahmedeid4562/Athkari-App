import 'package:flutter/material.dart';

import '../../data/api/quran_preferences_service.dart';
import '../../data/model/quran_surah_model.dart';
import 'quran_reading_screen.dart';

class QuranBookmarksScreen extends StatefulWidget {
  final List<QuranSurahModel> surahs;

  const QuranBookmarksScreen({super.key, required this.surahs});

  @override
  State<QuranBookmarksScreen> createState() => _QuranBookmarksScreenState();
}

class _QuranBookmarksScreenState extends State<QuranBookmarksScreen> {
  final QuranPreferencesService _preferencesService =
      QuranPreferencesService();

  static const Color _green = Color(0xFF176B55);
  static const Color _gold = Color(0xFFC6A15B);

  // 🐞 كان FutureBuilder وبعد كل حذف أو رجوع من المصحف بيعمل Future جديد،
  // فالشاشة كلها كانت بتتحول لـ loading وترجع. دلوقتي القائمة في الـ state.
  List<Map<String, int>> _bookmarks = [];
  bool _isLoading = true;
  bool _hasError = false;

  late final Map<int, int> _surahIndexByNumber = {
    for (var i = 0; i < widget.surahs.length; i++) widget.surahs[i].number: i,
  };

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  Future<void> _loadBookmarks({bool showLoading = false}) async {
    if (showLoading) {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });
    }

    try {
      final data = await _preferencesService.getBookmarks();

      // ✅ ترتيب المصحف (سورة ثم آية) بدل ترتيب الحفظ العشوائي
      final valid = data.where(_isValidBookmark).toList()
        ..sort((a, b) {
          final bySurah = a['surah']!.compareTo(b['surah']!);
          return bySurah != 0 ? bySurah : a['ayah']!.compareTo(b['ayah']!);
        });

      if (!mounted) return;
      setState(() {
        _bookmarks = valid;
        _isLoading = false;
        _hasError = false;
      });
    } catch (e) {
      debugPrint('Load bookmarks error: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  String _toArabicNumbers(int number) {
    const digits = '٠١٢٣٤٥٦٧٨٩';
    return number
        .toString()
        .split('')
        .map((d) => digits[int.parse(d)])
        .join();
  }

  bool _isValidBookmark(Map<String, int> bookmark) {
    final surahNumber = bookmark['surah'];
    final ayahNumber = bookmark['ayah'];
    if (surahNumber == null || ayahNumber == null) return false;

    final index = _surahIndexByNumber[surahNumber];
    if (index == null) return false;

    return ayahNumber >= 1 && ayahNumber <= widget.surahs[index].ayahCount;
  }

  // ✅ حذف فوري من القائمة + زرار "تراجع" بدل ما الحذف يكون نهائي بضغطة غلط
  Future<void> _removeBookmark(Map<String, int> bookmark) async {
    final surahNumber = bookmark['surah']!;
    final ayahNumber = bookmark['ayah']!;
    final position = _bookmarks.indexOf(bookmark);

    setState(() => _bookmarks.remove(bookmark));

    try {
      await _preferencesService.removeBookmark(
        surahNumber: surahNumber,
        ayahNumber: ayahNumber,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text('تم حذف الآية من المحفوظات'),
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: 'تراجع',
              onPressed: () => _undoRemove(bookmark, position),
            ),
          ),
        );
    } catch (error) {
      debugPrint('Remove bookmark error: $error');
      if (!mounted) return;

      // رجّعها مكانها لو الحذف فشل
      setState(() {
        _bookmarks.insert(position.clamp(0, _bookmarks.length), bookmark);
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('حدث خطأ أثناء حذف الآية'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  Future<void> _undoRemove(Map<String, int> bookmark, int position) async {
    try {
      await _preferencesService.addBookmark(
        surahNumber: bookmark['surah']!,
        ayahNumber: bookmark['ayah']!,
      );
      if (!mounted) return;
      setState(() {
        _bookmarks.insert(position.clamp(0, _bookmarks.length), bookmark);
      });
    } catch (e) {
      debugPrint('Undo bookmark error: $e');
    }
  }

  Future<void> _openAyah(int surahIndex, int ayahNumber) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuranReadingScreen(
          surahs: widget.surahs,
          initialIndex: surahIndex,
          initialAyah: ayahNumber,
        ),
      ),
    );

    // من غير loading: القائمة بتتحدث بهدوء لو المستخدم شال علامة من جوه المصحف
    if (mounted) _loadBookmarks();
  }

  // ===== الواجهة =====

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: _green.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.bookmark_border_rounded,
                size: 60,
                color: _green,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'لا توجد آيات محفوظة',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    'أثناء القراءة اضغط على',
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.7),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(Icons.bookmark_border, size: 20, color: _gold),
                ),
                Flexible(
                  child: Text(
                    'لتجدها هنا',
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.7),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Colors.redAccent,
            size: 45,
          ),
          const SizedBox(height: 12),
          const Text('حدث خطأ أثناء تحميل الآيات المحفوظة'),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => _loadBookmarks(showLoading: true),
            child: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF21836A), Color(0xFF125442)],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          const Icon(Icons.bookmarks_rounded, size: 30, color: _gold),
          const SizedBox(width: 14),
          const Expanded(
            child: Text(
              'الآيات التي حفظتها',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _toArabicNumbers(_bookmarks.length),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🎨 الكارت نفسه بقى قابل للضغط بدل زرار كبير جوه كل كارت،
  // والحذف أيقونة صغيرة أو سحب الكارت للجنب.
  Widget _buildBookmarkCard(ThemeData theme, Map<String, int> bookmark) {
    final surahNumber = bookmark['surah']!;
    final ayahNumber = bookmark['ayah']!;
    final surahIndex = _surahIndexByNumber[surahNumber]!;
    final surah = widget.surahs[surahIndex];
    final radius = BorderRadius.circular(18);

    return Dismissible(
      key: ValueKey('$surahNumber:$ayahNumber'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _removeBookmark(bookmark),
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: theme.colorScheme.error.withValues(alpha: 0.12),
          borderRadius: radius,
        ),
        child: Icon(
          Icons.delete_outline_rounded,
          color: theme.colorScheme.error,
        ),
      ),
      child: Material(
        color: theme.cardColor,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: () => _openAyah(surahIndex, ayahNumber),
          child: Ink(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 6, 12),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: _green.withValues(alpha: 0.12)),
            ),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: _gold.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.bookmark_rounded, color: _gold),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'سورة ${surah.name}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'الآية ${_toArabicNumbers(ayahNumber)}'
                        '  •  سورة رقم ${_toArabicNumbers(surahNumber)}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'حذف من المحفوظات',
                  onPressed: () => _removeBookmark(bookmark),
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: theme.colorScheme.error.withValues(alpha: 0.8),
                  ),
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
    final theme = Theme.of(context);

    Widget body;
    if (_isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (_hasError) {
      body = _buildError();
    } else if (_bookmarks.isEmpty) {
      body = _buildEmptyState(theme);
    } else {
      body = ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        itemCount: _bookmarks.length + 1,
        separatorBuilder: (_, i) => SizedBox(height: i == 0 ? 18 : 10),
        itemBuilder: (context, i) {
          if (i == 0) return _buildHeader(theme);
          return _buildBookmarkCard(theme, _bookmarks[i - 1]);
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'الآيات المحفوظة',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: body,
    );
  }
}