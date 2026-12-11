import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

const Color _green = Color(0xFF145B45);
const Color _emerald = Color(0xFF1E8A66);
const Color _deepGreen = Color(0xFF0B382D);
const Color _gold = Color(0xFFC5A15B);
const Color _lightGold = Color(0xFFF1D9A0);
const Color _cream = Color(0xFFF8F6EF);
const Color _muted = Color(0xFF85877E);

const String _closingDua =
    'اللهم اجعل ألسنتنا عامرة بذكرك وقلوبنا مطمئنة بقربك';

class _Dua {
  final String title;
  final String text;
  final String reference;
  final String category;

  const _Dua({
    required this.title,
    required this.text,
    required this.reference,
    required this.category,
  });
}

const List<String> _categories = [
  'جامعة',
  'الكرب والهم',
  'الرزق والعلم',
  'المغفرة',
  'الأهل والوالدان',
  'الثبات والهداية',
  'العافية',
];

const List<_Dua> _duas = [
  _Dua(
    title: 'خير الدنيا والآخرة',
    text: '﴿ رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً '
        'وَقِنَا عَذَابَ النَّارِ ﴾',
    reference: 'سورة البقرة • 201',
    category: 'جامعة',
  ),
  _Dua(
    title: 'شرح الصدر وتيسير الأمر',
    text: '﴿ رَبِّ اشْرَحْ لِي صَدْرِي وَيَسِّرْ لِي أَمْرِي وَاحْلُلْ عُقْدَةً '
        'مِّن لِّسَانِي يَفْقَهُوا قَوْلِي ﴾',
    reference: 'سورة طه • 25 - 28',
    category: 'الكرب والهم',
  ),
  _Dua(
    title: 'دعاء طلب العلم',
    text: '﴿ رَبِّ زِدْنِي عِلْمًا ﴾',
    reference: 'سورة طه • 114',
    category: 'الرزق والعلم',
  ),
  _Dua(
    title: 'دعاء يونس عليه السلام',
    text: '﴿ لَا إِلَٰهَ إِلَّا أَنتَ سُبْحَانَكَ إِنِّي كُنتُ مِنَ الظَّالِمِينَ ﴾',
    reference: 'سورة الأنبياء • 87',
    category: 'الكرب والهم',
  ),
  _Dua(
    title: 'التوكل على الله',
    text: '﴿ حَسْبِيَ اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ ۖ عَلَيْهِ تَوَكَّلْتُ ۖ '
        'وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ ﴾',
    reference: 'سورة التوبة • 129',
    category: 'الكرب والهم',
  ),
  _Dua(
    title: 'دعاء الخطأ والنسيان',
    text: '﴿ رَبَّنَا لَا تُؤَاخِذْنَا إِن نَّسِينَا أَوْ أَخْطَأْنَا ﴾',
    reference: 'سورة البقرة • 286',
    category: 'المغفرة',
  ),
  _Dua(
    title: 'المغفرة للوالدين والمؤمنين',
    text: '﴿ رَّبِّ اغْفِرْ لِي وَلِوَالِدَيَّ وَلِمَن دَخَلَ بَيْتِيَ مُؤْمِنًا '
        'وَلِلْمُؤْمِنِينَ وَالْمُؤْمِنَاتِ ﴾',
    reference: 'سورة نوح • 28',
    category: 'الأهل والوالدان',
  ),
  _Dua(
    title: 'الدعاء للوالدين',
    text: '﴿ رَّبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا ﴾',
    reference: 'سورة الإسراء • 24',
    category: 'الأهل والوالدان',
  ),
  _Dua(
    title: 'صلاح الأهل والذرية',
    text: '﴿ رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ '
        'وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا ﴾',
    reference: 'سورة الفرقان • 74',
    category: 'الأهل والوالدان',
  ),
  _Dua(
    title: 'الثبات على الهداية',
    text: '﴿ رَبَّنَا لَا تُزِغْ قُلُوبَنَا بَعْدَ إِذْ هَدَيْتَنَا وَهَبْ لَنَا '
        'مِن لَّدُنكَ رَحْمَةً ۚ إِنَّكَ أَنتَ الْوَهَّابُ ﴾',
    reference: 'سورة آل عمران • 8',
    category: 'الثبات والهداية',
  ),
  _Dua(
    title: 'دعاء آدم عليه السلام',
    text: '﴿ رَبَّنَا ظَلَمْنَا أَنفُسَنَا وَإِن لَّمْ تَغْفِرْ لَنَا وَتَرْحَمْنَا '
        'لَنَكُونَنَّ مِنَ الْخَاسِرِينَ ﴾',
    reference: 'سورة الأعراف • 23',
    category: 'المغفرة',
  ),
  _Dua(
    title: 'دعاء موسى عليه السلام',
    text: '﴿ رَبِّ إِنِّي لِمَا أَنزَلْتَ إِلَيَّ مِنْ خَيْرٍ فَقِيرٌ ﴾',
    reference: 'سورة القصص • 24',
    category: 'الرزق والعلم',
  ),
  _Dua(
    title: 'دعاء أيوب عليه السلام',
    text: '﴿ أَنِّي مَسَّنِيَ الضُّرُّ وَأَنتَ أَرْحَمُ الرَّاحِمِينَ ﴾',
    reference: 'سورة الأنبياء • 83',
    category: 'العافية',
  ),
  _Dua(
    title: 'شكر النعمة',
    text: '﴿ رَبِّ أَوْزِعْنِي أَنْ أَشْكُرَ نِعْمَتَكَ الَّتِي أَنْعَمْتَ عَلَيَّ '
        'وَعَلَىٰ وَالِدَيَّ وَأَنْ أَعْمَلَ صَالِحًا تَرْضَاهُ ﴾',
    reference: 'سورة النمل • 19',
    category: 'جامعة',
  ),
  _Dua(
    title: 'الاستعاذة من الهم والحزن',
    text: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَالْعَجْزِ '
        'وَالْكَسَلِ، وَالْبُخْلِ وَالْجُبْنِ، وَضَلَعِ الدَّيْنِ وَغَلَبَةِ الرِّجَالِ',
    reference: 'رواه البخاري',
    category: 'الكرب والهم',
  ),
  _Dua(
    title: 'صلاح الدين والدنيا والآخرة',
    text: 'اللَّهُمَّ أَصْلِحْ لِي دِينِي الَّذِي هُوَ عِصْمَةُ أَمْرِي، وَأَصْلِحْ '
        'لِي دُنْيَايَ الَّتِي فِيهَا مَعَاشِي، وَأَصْلِحْ لِي آخِرَتِي الَّتِي فِيهَا '
        'مَعَادِي، وَاجْعَلِ الْحَيَاةَ زِيَادَةً لِي فِي كُلِّ خَيْرٍ، وَاجْعَلِ '
        'الْمَوْتَ رَاحَةً لِي مِنْ كُلِّ شَرٍّ',
    reference: 'رواه مسلم',
    category: 'جامعة',
  ),
  _Dua(
    title: 'الهدى والتقى والعفاف والغنى',
    text: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْهُدَى وَالتُّقَى وَالْعَفَافَ وَالْغِنَى',
    reference: 'رواه مسلم',
    category: 'الثبات والهداية',
  ),
  _Dua(
    title: 'الكفاية بالحلال',
    text: 'اللَّهُمَّ اكْفِنِي بِحَلَالِكَ عَنْ حَرَامِكَ، وَأَغْنِنِي بِفَضْلِكَ '
        'عَمَّنْ سِوَاكَ',
    reference: 'رواه الترمذي',
    category: 'الرزق والعلم',
  ),
  _Dua(
    title: 'تثبيت القلب',
    text: 'يَا مُقَلِّبَ الْقُلُوبِ ثَبِّتْ قَلْبِي عَلَى دِينِكَ',
    reference: 'رواه الترمذي',
    category: 'الثبات والهداية',
  ),
  _Dua(
    title: 'طلب العفو',
    text: 'اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي',
    reference: 'رواه الترمذي',
    category: 'المغفرة',
  ),
  _Dua(
    title: 'العافية في البدن والسمع والبصر',
    text: 'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، '
        'اللَّهُمَّ عَافِنِي فِي بَصَرِي، لَا إِلَٰهَ إِلَّا أَنْتَ',
    reference: 'رواه أبو داود',
    category: 'العافية',
  ),
  _Dua(
    title: 'رجاء الرحمة',
    text: 'اللَّهُمَّ رَحْمَتَكَ أَرْجُو فَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ '
        'عَيْنٍ، وَأَصْلِحْ لِي شَأْنِي كُلَّهُ، لَا إِلَٰهَ إِلَّا أَنْتَ',
    reference: 'رواه أبو داود',
    category: 'جامعة',
  ),
  _Dua(
    title: 'مغفرة الذنوب كلها',
    text: 'اللَّهُمَّ اغْفِرْ لِي ذَنْبِي كُلَّهُ، دِقَّهُ وَجِلَّهُ، وَأَوَّلَهُ '
        'وَآخِرَهُ، وَعَلَانِيَتَهُ وَسِرَّهُ',
    reference: 'رواه مسلم',
    category: 'المغفرة',
  ),
  _Dua(
    title: 'علم نافع ورزق طيب',
    text: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا، وَرِزْقًا طَيِّبًا، '
        'وَعَمَلًا مُتَقَبَّلًا',
    reference: 'رواه ابن ماجه',
    category: 'الرزق والعلم',
  ),
];

class DailyDuaScreen extends StatefulWidget {
  const DailyDuaScreen({super.key});

  @override
  State<DailyDuaScreen> createState() => _DailyDuaScreenState();
}

class _DailyDuaScreenState extends State<DailyDuaScreen> {
  late final PageController _controller;
  late final int _todayIndex;

  String? _category; // null = الكل
  int _page = 0;
  bool _isSharingImage = false;

  List<_Dua> get _list => _category == null
      ? _duas
      : _duas.where((d) => d.category == _category).toList();

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year)).inDays;
    _todayIndex = dayOfYear % _duas.length;
    _page = _todayIndex;
    _controller = PageController(
      viewportFraction: 0.92,
      initialPage: _todayIndex,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _background(bool isDark) =>
      isDark ? const Color(0xFF0D1814) : _cream;

  String _buildDuaText(_Dua dua, {bool withAppName = false}) {
    final parts = <String>[
      if (dua.title.trim().isNotEmpty) dua.title,
      dua.text,
      if (dua.reference.trim().isNotEmpty) dua.reference,
      if (withAppName) 'من تطبيق أذكاري',
    ];
    return parts.join('\n\n');
  }

  Rect? _shareOrigin() {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, textAlign: TextAlign.center),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  _Dua get _current {
    final list = _list;
    return list[_page.clamp(0, list.length - 1)];
  }

  Future<void> _copyDua() async {
    await Clipboard.setData(ClipboardData(text: _buildDuaText(_current)));
    if (!mounted) return;
    _showMessage('تم نسخ الدعاء');
  }

  Future<void> _shareDuaText() async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: _buildDuaText(_current, withAppName: true),
          sharePositionOrigin: _shareOrigin(),
        ),
      );
    } catch (e) {
      debugPrint('Share text error: $e');
      if (mounted) _showMessage('تعذرت المشاركة');
    }
  }

  // 🐞 الكود القديم كان بيحط نفس الـ GlobalKey على الكارت القديم والجديد
  // وقت الانتقال بين دعاءين (AnimatedSwitcher) فيطلع Duplicate GlobalKey.
  // دلوقتي الصورة بتتولد من كارت مستقل جوه حوار، فمفيش تعارض.
  Future<void> _shareDuaImage() async {
    if (_isSharingImage) return;
    setState(() => _isSharingImage = true);

    final dua = _current;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final boundaryKey = GlobalKey();
    final pageContext = context;

    try {
      await showDialog<void>(
        context: pageContext,
        barrierDismissible: false,
        barrierColor: Colors.black54,
        builder: (dialogContext) {
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            try {
              await Future.delayed(const Duration(milliseconds: 300));

              final boundary = boundaryKey.currentContext?.findRenderObject();

              if (boundary is! RenderRepaintBoundary) {
                throw Exception('تعذر تجهيز صورة الدعاء');
              }

              final image = await boundary.toImage(pixelRatio: 3);
              final byteData = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              image.dispose();

              if (byteData == null) throw Exception('تعذر إنشاء الصورة');

              if (dialogContext.mounted) Navigator.of(dialogContext).pop();

              if (!mounted) return;

              await SharePlus.instance.share(
                ShareParams(
                  files: [
                    XFile.fromData(
                      byteData.buffer.asUint8List(),
                      mimeType: 'image/png',
                      name: 'daily_dua.png',
                    ),
                  ],
                  fileNameOverrides: ['daily_dua.png'],
                  sharePositionOrigin: _shareOrigin(),
                ),
              );
            } catch (e, s) {
              debugPrint('Share image error: $e\n$s');
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              if (mounted) _showMessage('تعذر مشاركة صورة الدعاء');
            }
          });

          return Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding: const EdgeInsets.all(16),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: SingleChildScrollView(
                child: RepaintBoundary(
                  key: boundaryKey,
                  // خلفية مصمتة عشان أركان الصورة ما تطلعش شفافة
                  child: ColoredBox(
                    color: _background(isDark),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: _DuaCard(dua: dua),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
    } catch (e) {
      debugPrint('Share image dialog error: $e');
      if (mounted) _showMessage('تعذر مشاركة صورة الدعاء');
    } finally {
      if (mounted) setState(() => _isSharingImage = false);
    }
  }

  void _goTo(int page) {
    final last = _list.length - 1;
    if (page < 0 || page > last) return;
    _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  void _randomDua() {
    final list = _list;
    if (list.length < 2) return;
    final rnd = math.Random();
    var next = _page;
    while (next == _page) {
      next = rnd.nextInt(list.length);
    }
    HapticFeedback.selectionClick();
    _controller.animateToPage(
      next,
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeOutCubic,
    );
  }

  void _selectCategory(String? category) {
    if (category == _category) return;
    setState(() {
      _category = category;
      _page = 0;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_controller.hasClients) _controller.jumpToPage(0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final list = _list;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      backgroundColor: _background(isDark),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: isDark ? Colors.white : _deepGreen,
        title: ShaderMask(
          shaderCallback: (rect) => LinearGradient(
            colors: isDark
                ? const [Colors.white, _lightGold]
                : const [_deepGreen, _emerald],
          ).createShader(rect),
          child: const Text(
            'دعاء اليوم',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 20,
              color: Colors.white,
            ),
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildChips(isDark),
            const SizedBox(height: 8),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: list.length,
                physics: const BouncingScrollPhysics(),
                onPageChanged: (i) {
                  HapticFeedback.selectionClick();
                  setState(() => _page = i);
                },
                itemBuilder: (context, i) {
                  final dua = list[i];

                  return Center(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 8,
                      ),
                      child: _DuaCard(
                        dua: dua,
                        isToday: identical(dua, _duas[_todayIndex]),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 6),
            _buildPager(isDark, list.length, rtl),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
              child: Row(
                children: [
                  _actionTile(
                    isDark,
                    icon: Icons.copy_rounded,
                    label: 'نسخ',
                    onTap: _copyDua,
                  ),
                  const SizedBox(width: 8),
                  _actionTile(
                    isDark,
                    icon: Icons.share_rounded,
                    label: 'نص',
                    onTap: _shareDuaText,
                  ),
                  const SizedBox(width: 8),
                  _actionTile(
                    isDark,
                    icon: Icons.image_rounded,
                    label: 'صورة',
                    loading: _isSharingImage,
                    onTap: _isSharingImage ? null : _shareDuaImage,
                  ),
                  const SizedBox(width: 8),
                  _actionTile(
                    isDark,
                    icon: Icons.shuffle_rounded,
                    label: 'عشوائي',
                    highlight: true,
                    onTap: _randomDua,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChips(bool isDark) {
    final items = <String?>[null, ..._categories];

    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final item = items[i];
          final selected = item == _category;

          return GestureDetector(
            onTap: () => _selectCategory(item),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? _gold
                    : (isDark ? const Color(0xFF172A23) : Colors.white),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: selected
                      ? _gold
                      : (isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : const Color(0xFFECE7D9)),
                ),
              ),
              child: Text(
                item ?? 'الكل',
                style: TextStyle(
                  color: selected
                      ? _deepGreen
                      : (isDark ? Colors.white70 : _deepGreen),
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w900 : FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPager(bool isDark, int total, bool rtl) {
    final prevIcon =
        rtl ? Icons.chevron_right_rounded : Icons.chevron_left_rounded;
    final nextIcon =
        rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded;
    final color = isDark ? Colors.white : _deepGreen;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: _page > 0 ? () => _goTo(_page - 1) : null,
          icon: Icon(prevIcon, size: 28),
          color: color,
          disabledColor: color.withValues(alpha: 0.2),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: _gold.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '${_page + 1} / $total',
            style: TextStyle(
              color: isDark ? _lightGold : const Color(0xFF8A6D2F),
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ),
        IconButton(
          onPressed: _page < total - 1 ? () => _goTo(_page + 1) : null,
          icon: Icon(nextIcon, size: 28),
          color: color,
          disabledColor: color.withValues(alpha: 0.2),
        ),
      ],
    );
  }

  Widget _actionTile(
    bool isDark, {
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
    bool highlight = false,
    bool loading = false,
  }) {
    final bg = highlight
        ? _gold
        : (isDark ? const Color(0xFF172A23) : Colors.white);
    final fg = highlight ? _deepGreen : (isDark ? Colors.white : _green);

    return Expanded(
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: highlight
                    ? _gold
                    : (isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : const Color(0xFFECE7D9)),
              ),
            ),
            child: Column(
              children: [
                loading
                    ? SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: fg,
                        ),
                      )
                    : Icon(icon, color: fg, size: 22),
                const SizedBox(height: 5),
                Text(
                  label,
                  style: TextStyle(
                    color: highlight
                        ? _deepGreen
                        : (isDark ? Colors.white70 : _muted),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DuaCard extends StatelessWidget {
  final _Dua dua;
  final bool isToday;

  const _DuaCard({required this.dua, this.isToday = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF176B50), _deepGreen, Color(0xFF06241D)],
          stops: [0, 0.6, 1],
        ),
        border: Border.all(color: const Color(0xFFD6B76C), width: 1.6),
        boxShadow: [
          BoxShadow(
            color: _deepGreen.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _PatternPainter(_gold.withValues(alpha: 0.08)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.mosque_rounded,
                  color: Color(0xFFD6B76C),
                  size: 32,
                ),
                const SizedBox(height: 6),
                const Text(
                  'أذكاري',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 55,
                  height: 2,
                  color: const Color(0xFFD6B76C),
                ),
                if (isToday) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _gold.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _gold.withValues(alpha: 0.6)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star_rounded, color: _lightGold, size: 14),
                        SizedBox(width: 5),
                        Text(
                          'دعاء اليوم',
                          style: TextStyle(
                            color: _lightGold,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (dua.title.trim().isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    dua.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFFFE5A3),
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                const Icon(
                  Icons.auto_awesome_rounded,
                  color: Color(0xFFD6B76C),
                  size: 18,
                ),
                const SizedBox(height: 10),
                Text(
                  dua.text,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    height: 2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (dua.reference.trim().isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Container(
                    height: 1,
                    width: double.infinity,
                    color: Colors.white24,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    dua.reference,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                const Text(
                  _closingDua,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFFFE5A3),
                    fontSize: 12,
                    height: 1.8,
                  ),
                ),
              ],
            ),
          ),
        ],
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