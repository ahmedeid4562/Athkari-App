import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/api/quran_partition_local_data.dart';
import '../../data/model/quran_partition_model.dart';
import '../../data/model/quran_surah_model.dart';
import '../view_model/quran_partition_cubit.dart';
import 'quran_reading_screen.dart';

class QuranPartitionScreen extends StatelessWidget {
  final List<QuranSurahModel> surahs;

  const QuranPartitionScreen({super.key, required this.surahs});

  static const Color _green = Color(0xFF176B55);
  static const Color _gold = Color(0xFFC6A15B);

  // ===== أدوات =====

  // ✅ بدل indexWhere على الـ 114 سورة لكل عنصر في كل build
  Map<int, int> get _surahIndexByNumber => {
        for (var i = 0; i < surahs.length; i++) surahs[i].number: i,
      };

  static String _toArabicNumbers(int number) {
    const digits = '٠١٢٣٤٥٦٧٨٩';
    return number
        .toString()
        .split('')
        .map((d) => digits[int.parse(d)])
        .join();
  }

  bool _isValid(QuranPartitionModel p, Map<int, int> indexByNumber) {
    final i = indexByNumber[p.surahNumber];
    if (i == null) return false;
    return p.ayahNumber >= 1 && p.ayahNumber <= surahs[i].ayahCount;
  }

  void _openReading(
    BuildContext context,
    QuranPartitionModel partition,
    Map<int, int> indexByNumber,
  ) {
    final surahIndex = indexByNumber[partition.surahNumber];

    if (surahIndex == null || !_isValid(partition, indexByNumber)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('بيانات موضع القراءة غير صحيحة')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuranReadingScreen(
          surahs: surahs,
          initialIndex: surahIndex,
          initialAyah: partition.ayahNumber,
        ),
      ),
    );
  }

  // 🐞 رقم الحزب كان بيتحسب دايمًا (index - 1) ~/ 4 + 1:
  // - لو state.hizbs فيها أرباع (240 عنصر) ⇐ كل حزب كان بيظهر 4 مرات ورا بعض.
  // - لو فيها أحزاب (60 عنصر) ⇐ الأحزاب 1 و2 و3 و4 كلهم بيظهروا "الحزب ١".
  // دلوقتي بنعرف نوع البيانات ونعرض كل حزب مرة واحدة برقمه الصح.
  List<({int number, QuranPartitionModel start})> _hizbEntries(
    List<QuranPartitionModel> data,
  ) {
    final isQuarters = data.length > 60;

    return [
      for (final item in data)
        if (!isQuarters || (item.index - 1) % 4 == 0)
          (
            number: isQuarters ? ((item.index - 1) ~/ 4) + 1 : item.index,
            start: item,
          ),
    ];
  }

  // ===== القوائم =====

  Widget _buildPartitionList({
    required BuildContext context,
    required List<({int number, QuranPartitionModel start})> entries,
    required String title,
    required IconData icon,
    required Map<int, int> indexByNumber,
  }) {
    final theme = Theme.of(context);
    final valid =
        entries.where((e) => _isValid(e.start, indexByNumber)).toList();

    if (valid.isEmpty) {
      return const Center(child: Text('لا توجد بيانات لعرضها'));
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      itemCount: valid.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final entry = valid[index];
        final partition = entry.start;
        final surah = surahs[indexByNumber[partition.surahNumber]!];
        final radius = BorderRadius.circular(17);

        return Material(
          color: theme.cardColor,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: () => _openReading(context, partition, indexByNumber),
            child: Ink(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: _green.withValues(alpha: 0.12)),
              ),
              child: Row(
                children: [
                  // 🎨 الرقم جوه شكل مثمّن بسيط بدل المربع العادي
                  _NumberBadge(text: _toArabicNumbers(entry.number)),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$title ${_toArabicNumbers(entry.number)}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            Icon(icon, size: 14, color: _gold),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                'يبدأ من ${surah.name} • '
                                'آية ${_toArabicNumbers(partition.ayahNumber)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 16,
                    color: _gold,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // 🎨 الصفحات (604) بقت شبكة أرقام بدل قائمة طويلة جدًا بنفس شكل الأجزاء:
  // أسهل في الوصول لصفحة معينة وبتاخد مساحة أقل بكتير.
  Widget _buildPagesGrid({
    required BuildContext context,
    required List<QuranPartitionModel> pages,
    required Map<int, int> indexByNumber,
  }) {
    final theme = Theme.of(context);
    final valid = pages.where((p) => _isValid(p, indexByNumber)).toList();

    if (valid.isEmpty) {
      return const Center(child: Text('لا توجد بيانات للصفحات'));
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 95,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.95,
      ),
      itemCount: valid.length,
      itemBuilder: (context, index) {
        final page = valid[index];
        final surah = surahs[indexByNumber[page.surahNumber]!];
        // صفحة بتبدأ بأول آية في سورة = بداية سورة جديدة، نميزها بالدهبي
        final isSurahStart = page.ayahNumber == 1;
        final radius = BorderRadius.circular(15);

        return Material(
          color: isSurahStart
              ? _gold.withValues(alpha: 0.12)
              : theme.cardColor,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: () => _openReading(context, page, indexByNumber),
            child: Ink(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(
                  color: isSurahStart
                      ? _gold.withValues(alpha: 0.5)
                      : _green.withValues(alpha: 0.12),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _toArabicNumbers(page.index),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isSurahStart ? _gold : theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    surah.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 10),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildError(BuildContext context, String error) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Colors.redAccent,
              size: 48,
            ),
            const SizedBox(height: 14),
            Text(
              'حدث خطأ أثناء تحميل فهرس المصحف',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(error,
                textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: () =>
                  context.read<QuranPartitionCubit>().loadPartitions(),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('إعادة المحاولة'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _green,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final indexByNumber = _surahIndexByNumber;

    return DefaultTabController(
      length: 3,
      child: BlocProvider(
        create: (_) =>
            QuranPartitionCubit(QuranPartitionLocalData())..loadPartitions(),
        child: Scaffold(
          appBar: AppBar(
            title: const Text(
              'فهرس المصحف',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
            bottom: TabBar(
              indicatorColor: _gold,
              indicatorWeight: 3,
              // ✅ ألوان من الثيم بدل أخضر ثابت كان باهت جدًا في الوضع الليلي
              labelColor: theme.colorScheme.primary,
              unselectedLabelColor:
                  theme.colorScheme.onSurface.withValues(alpha: 0.55),
              labelStyle: const TextStyle(fontWeight: FontWeight.bold),
              tabs: const [
                Tab(icon: Icon(Icons.menu_book_rounded), text: 'الأجزاء'),
                Tab(icon: Icon(Icons.bookmarks_outlined), text: 'الأحزاب'),
                Tab(icon: Icon(Icons.grid_view_rounded), text: 'الصفحات'),
              ],
            ),
          ),
          body: BlocBuilder<QuranPartitionCubit, QuranPartitionState>(
            builder: (context, state) {
              if (state.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state.error != null) {
                return _buildError(context, state.error!);
              }

              return TabBarView(
                children: [
                  _buildPartitionList(
                    context: context,
                    entries: [
                      for (final j in state.juzs) (number: j.index, start: j),
                    ],
                    title: 'الجزء',
                    icon: Icons.menu_book_rounded,
                    indexByNumber: indexByNumber,
                  ),
                  _buildPartitionList(
                    context: context,
                    entries: _hizbEntries(state.hizbs),
                    title: 'الحزب',
                    icon: Icons.bookmarks_outlined,
                    indexByNumber: indexByNumber,
                  ),
                  _buildPagesGrid(
                    context: context,
                    pages: state.pages,
                    indexByNumber: indexByNumber,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// 🎨 رقم داخل نجمة ثمانية خفيفة (شكل مستوحى من الزخارف الإسلامية)
class _NumberBadge extends StatelessWidget {
  final String text;

  const _NumberBadge({required this.text});

  static const Color _green = Color(0xFF176B55);
  static const Color _gold = Color(0xFFC6A15B);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _square(0),
          _square(0.785398), // 45 درجة
          Text(
            text,
            style: const TextStyle(
              color: _green,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _square(double angle) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: _green.withValues(alpha: 0.07),
          border: Border.all(color: _gold.withValues(alpha: 0.55)),
          borderRadius: BorderRadius.circular(5),
        ),
      ),
    );
  }
}