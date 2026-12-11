import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

class QuranKhatmDuaScreen extends StatelessWidget {
  const QuranKhatmDuaScreen({super.key});

  static const Color _green = Color(0xFF176B55);
  static const Color _gold = Color(0xFFC6A15B);

  // ✅ كل فقرة عنصر لوحدها بدل نص واحد طويل.
  // (النص القديم كان بيبدأ وينتهي بسطر فاضي بسبب ''' فكان فيه فراغ زيادة فوق وتحت)
  static const List<String> _paragraphs = [
    'اللهم لك الحمد حتى ترضى، ولك الحمد إذا رضيت، ولك الحمد بعد الرضا.',
    'اللهم لك الحمد أن أنعمت علينا بتلاوة كتابك الكريم، ووفقتنا لختمه، فلك الحمد والشكر على نعمك وآلائك.',
    'اللهم اجعل القرآن العظيم ربيع قلوبنا، ونور صدورنا، وجلاء أحزاننا، وذهاب همومنا وغمومنا.',
    'اللهم ذكّرنا منه ما نُسّينا، وعلّمنا منه ما جهلنا، وارزقنا تلاوته آناء الليل وأطراف النهار على الوجه الذي يرضيك عنا.',
    'اللهم اجعلنا من أهل القرآن الذين هم أهلك وخاصتك، وارزقنا العمل بآياته، والوقوف عند حدوده، والتحلي بأخلاقه.',
    'اللهم اجعل القرآن حجة لنا لا علينا، وشفيعًا لنا يوم القيامة، وارفعنا به في الدنيا والآخرة.',
    'اللهم اغفر لنا ولوالدينا ولأهلينا وللمؤمنين والمؤمنات، الأحياء منهم والأموات.',
    'اللهم أصلح قلوبنا وأعمالنا، واستر عيوبنا، واغفر ذنوبنا، وفرّج همومنا، واقضِ حوائجنا، وارحم ضعفنا.',
    'اللهم ارزقنا حسن الخاتمة، واجعل خير أيامنا يوم نلقاك، واجمعنا بوالدينا وأحبابنا في جنات النعيم.',
    'ربنا تقبل منا إنك أنت السميع العليم، وتب علينا إنك أنت التواب الرحيم.',
    'وصلى الله وسلم على نبينا محمد، وعلى آله وصحبه أجمعين.',
  ];

  static String get _fullText => _paragraphs.join('\n\n');

  // ✅ sharePositionOrigin عشان المشاركة ما توقعش التطبيق على iPad
  Future<void> _shareDua(BuildContext context) async {
    final box = context.findRenderObject() as RenderBox?;
    final origin = (box != null && box.hasSize)
        ? box.localToGlobal(Offset.zero) & box.size
        : null;

    try {
      await SharePlus.instance.share(
        ShareParams(
          text: 'دعاء ختم القرآن الكريم\n\n$_fullText\n\nمن تطبيق أذكاري',
          sharePositionOrigin: origin,
        ),
      );
    } catch (e) {
      debugPrint('Share khatm dua error: $e');
    }
  }

  Future<void> _copyDua(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: _fullText));
    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('تم نسخ الدعاء'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'دعاء ختم القرآن',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          Builder(
            builder: (buttonContext) => IconButton(
              onPressed: () => _shareDua(buttonContext),
              tooltip: 'مشاركة الدعاء',
              icon: const Icon(Icons.share_rounded),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
        children: [
          _buildHeader(isDark),
          const SizedBox(height: 20),
          // 🎨 الدعاء في "صفحة" بإطار دهبي مزدوج وفواصل زخرفية بين الفقرات
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: _gold.withValues(alpha: 0.45)),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _gold.withValues(alpha: 0.2)),
              ),
              child: SelectionArea(
                child: Column(
                  children: [
                    for (var i = 0; i < _paragraphs.length; i++) ...[
                      Text(
                        _paragraphs[i],
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 19,
                          height: 2.0,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (i != _paragraphs.length - 1) const _Ornament(),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _copyDua(context),
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('نسخ'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.colorScheme.primary,
                    minimumSize: const Size(0, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: Builder(
                  builder: (buttonContext) => ElevatedButton.icon(
                    onPressed: () => _shareDua(buttonContext),
                    icon: const Icon(Icons.share_rounded),
                    label: const Text('مشاركة الدعاء'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _green,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          // ✅ الملاحظة دي ممتازة وأمينة، بس كانت بلون secondary
          // اللي ممكن يبقى باهت جدًا. دلوقتي في صندوق واضح.
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _gold.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline_rounded, size: 18, color: _gold),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'هذا دعاء بصياغة عامة، وليس نصًا محددًا ثابتًا عن النبي ﷺ لختم القرآن.',
                    style: theme.textTheme.bodySmall?.copyWith(height: 1.6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: isDark
              ? const [Color(0xFF164D40), Color(0xFF102F29)]
              : const [Color(0xFF21836A), Color(0xFF125442)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Column(
        children: [
          Icon(Icons.menu_book_rounded, color: _gold, size: 43),
          SizedBox(height: 13),
          Text(
            'دعاء ختم القرآن الكريم',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 9),
          Text(
            'اللهم اجعل القرآن ربيع قلوبنا',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
        ],
      ),
    );
  }
}

class _Ornament extends StatelessWidget {
  const _Ornament();

  static const Color _gold = Color(0xFFC6A15B);

  @override
  Widget build(BuildContext context) {
    Widget line() => Container(
          width: 38,
          height: 1,
          color: _gold.withValues(alpha: 0.45),
        );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          line(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Icon(Icons.auto_awesome, size: 13, color: _gold),
          ),
          line(),
        ],
      ),
    );
  }
}