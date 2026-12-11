import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

class QuranKhatmDuaScreen extends StatelessWidget {
  const QuranKhatmDuaScreen({super.key});

  static const Color _green = Color(0xFF176B55);
  static const Color _darkGreen = Color(0xFF103F34);
  static const Color _gold = Color(0xFFC6A15B);
  static const Color _cream = Color(0xFFFAF7EF);

  static const List<String> _paragraphs = [
    'اللهم لك الحمد حمدًا كثيرًا طيبًا مباركًا فيه، ولك الحمد حتى ترضى، ولك الحمد إذا رضيت، ولك الحمد بعد الرضا، ولك الحمد على نعمة القرآن الكريم، الذي أنزلته هدايةً ونورًا ورحمةً للعالمين.',

    'اللهم لك الحمد أن يسّرت لنا تلاوة كتابك، ووفّقتنا لختمه، وبلغتنا تمامه بفضلك وكرمك، فلك الحمد والشكر على نعمائك التي لا تُحصى، وآلائك التي لا تُستقصى.',

    'اللهم اجعل القرآن العظيم ربيع قلوبنا، ونور صدورنا، وجلاء أحزاننا، وذهاب همومنا وغمومنا، واجعله أنيسنا في وحدتنا، ونورًا لنا في قبورنا، وشفيعًا لنا يوم نلقاك.',

    'اللهم اجعلنا من أهل القرآن الذين هم أهلك وخاصتك، وارزقنا تلاوته آناء الليل وأطراف النهار على الوجه الذي يرضيك عنا، واجعلنا ممن يتدبرون آياته، ويعملون بأحكامه، ويتخلقون بأخلاقه.',

    'اللهم ذكّرنا منه ما نُسّينا، وعلّمنا منه ما جهلنا، وارزقنا فهم آياته، وتدبر معانيه، والعمل بما فيه، واجعله حجةً لنا لا علينا يا أرحم الراحمين.',

    'اللهم افتح لنا بالقرآن أبواب رحمتك، وأنزل علينا من بركاته، وارزقنا به طمأنينة القلب، وسكينة النفس، وصلاح الحال، ونقاء السريرة، وحسن التوكل عليك.',

    'اللهم زيّن ألسنتنا بتلاوته، وقلوبنا بحفظه، وأعمالنا بتطبيقه، وأخلاقنا بنوره، وارزقنا الإخلاص في القول والعمل، واجعل سرائرنا خيرًا من علانيتنا.',

    'اللهم اجعلنا ممن يقيمون حروفه وحدوده، ولا تجعلنا ممن يقيمون حروفه ويضيّعون حدوده، وارزقنا حسن التلاوة، وصدق التدبر، وكمال الانتفاع بآياته.',

    'اللهم اغفر لنا ذنوبنا، واستر عيوبنا، وطهّر قلوبنا، وأصلح أعمالنا، وفرّج همومنا، ونفّس كروبنا، واقضِ حوائجنا، واشفِ مرضانا، وارحم موتانا، واهدِ ضالّنا.',

    'اللهم اغفر لوالدينا وارحمهما كما ربيانا صغارًا، واجزهما عنا خير الجزاء، وبارك في أعمار أحيائنا، وارحم من سبقونا إليك، واجمعنا بهم في جنات النعيم.',

    'اللهم أصلح أبناءنا وبناتنا، واهدِ قلوبهم، واحفظهم من كل سوء، واجعلهم من الصالحين المصلحين، وبارك في أهلينا وأحبابنا، واجعل بيوتنا عامرةً بذكرك وطاعتك.',

    'اللهم انصر المستضعفين من المسلمين في كل مكان، وفرّج كرب المكروبين، ونفّس هم المهمومين، وأطعم الجائعين، واكسُ العارين، وارحم ضعف الضعفاء يا رب العالمين.',

    'اللهم ارزقنا قلوبًا خاشعة، وألسنةً ذاكرة، ونفوسًا مطمئنة، وأعمالًا صالحة متقبلة، وأرزاقًا حلالًا طيبة، وعمرًا عامرًا بطاعتك ورضاك.',

    'اللهم لا تجعل الدنيا أكبر همنا، ولا مبلغ علمنا، ولا إلى النار مصيرنا، واجعل الجنة هي دارنا وقرارنا، وارزقنا لذة النظر إلى وجهك الكريم والشوق إلى لقائك من غير ضراء مضرة ولا فتنة مضلة.',

    'اللهم ارزقنا حسن الخاتمة، وثبّتنا عند السؤال، وآمنّا يوم الفزع الأكبر، ويسّر حسابنا، وثقّل موازيننا، واجعلنا ممن يدخلون الجنة بغير حساب ولا سابقة عذاب.',

    'اللهم اجعل آخر كلامنا من الدنيا شهادة أن لا إله إلا الله وأن محمدًا رسول الله، واجعل خير أعمالنا خواتيمها، وخير أيامنا يوم نلقاك، واجمعنا بوالدينا وأحبابنا في الفردوس الأعلى.',

    'ربنا تقبل منا إنك أنت السميع العليم، وتب علينا إنك أنت التواب الرحيم، واغفر لنا ولوالدينا وللمؤمنين والمؤمنات، الأحياء منهم والأموات، برحمتك يا أرحم الراحمين.',

    'وصلى الله وسلم وبارك على نبينا محمد، وعلى آله وصحبه أجمعين.',
  ];

  static String get _fullText => _paragraphs.join('\n\n');

  Future<void> _shareDua(BuildContext context) async {
    final box = context.findRenderObject() as RenderBox?;

    final origin = box != null && box.hasSize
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
        SnackBar(
          content: const Row(
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: Colors.white,
              ),
              SizedBox(width: 10),
              Text('تم نسخ الدعاء بنجاح'),
            ],
          ),
          backgroundColor: _green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final backgroundColor = isDark
        ? const Color(0xFF101D19)
        : _cream;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'دعاء ختم القرآن',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : _darkGreen,
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: isDark ? Colors.white : _darkGreen,
            size: 20,
          ),
        ),
        actions: [
          Builder(
            builder: (buttonContext) => IconButton(
              onPressed: () => _shareDua(buttonContext),
              tooltip: 'مشاركة الدعاء',
              icon: Icon(
                Icons.share_rounded,
                color: isDark ? _gold : _green,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
          children: [
            _buildHero(isDark),
            const SizedBox(height: 22),
            _buildIntro(isDark),
            const SizedBox(height: 16),
            _buildDuaCard(theme, isDark),
            const SizedBox(height: 22),
            _buildActions(context, isDark),
            const SizedBox(height: 18),
            const SizedBox(height: 22),
            _buildFooter(isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildHero(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 30, 22, 28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: isDark
              ? const [
                  Color(0xFF1B5A48),
                  Color(0xFF10382F),
                  Color(0xFF0C2923),
                ]
              : const [
                  Color(0xFF25866B),
                  Color(0xFF176B55),
                  Color(0xFF104838),
                ],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: _green.withValues(alpha: 0.20),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: _gold.withValues(alpha: 0.7),
                width: 1.5,
              ),
              color: Colors.white.withValues(alpha: 0.07),
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              size: 43,
              color: _gold,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'ختم القرآن الكريم',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: 55,
            height: 2,
            decoration: BoxDecoration(
              color: _gold,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 13),
          const Text(
            'اللهم اجعل القرآن ربيع قلوبنا ونور صدورنا',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 15,
              height: 1.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntro(bool isDark) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 35,
          decoration: BoxDecoration(
            color: _gold,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'دعاء بعد الختم',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : _darkGreen,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'نسأل الله القبول والإخلاص',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.white60 : Colors.black54,
                ),
              ),
            ],
          ),
        ),
        Icon(
          Icons.auto_awesome_rounded,
          color: _gold.withValues(alpha: 0.9),
          size: 25,
        ),
      ],
    );
  }

  Widget _buildDuaCard(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1A2B25)
            : Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: _gold.withValues(alpha: 0.55),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: isDark ? 0.12 : 0.045,
            ),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(17, 22, 17, 24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _gold.withValues(alpha: 0.18),
          ),
        ),
        child: SelectionArea(
          child: Column(
            children: [
              const _DuaDecoration(),
              const SizedBox(height: 20),
              for (var i = 0; i < _paragraphs.length; i++) ...[
                Text(
                  _paragraphs[i],
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontSize: 18,
                    height: 2.05,
                    fontWeight: FontWeight.w500,
                    color: isDark
                        ? const Color(0xFFECE7D9)
                        : const Color(0xFF303B35),
                  ),
                ),
                if (i != _paragraphs.length - 1)
                  const _Ornament(),
              ],
              const SizedBox(height: 12),
              const _DuaDecoration(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActions(BuildContext context, bool isDark) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _copyDua(context),
            icon: const Icon(Icons.copy_rounded, size: 19),
            label: const Text(
              'نسخ الدعاء',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: isDark ? _gold : _green,
              side: BorderSide(
                color: _gold.withValues(alpha: 0.8),
              ),
              minimumSize: const Size(0, 55),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: Builder(
            builder: (buttonContext) => ElevatedButton.icon(
              onPressed: () => _shareDua(buttonContext),
              icon: const Icon(Icons.share_rounded, size: 19),
              label: const Text(
                'مشاركة الدعاء',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _green,
                foregroundColor: Colors.white,
                elevation: 0,
                minimumSize: const Size(0, 55),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(bool isDark) {
    return Column(
      children: [
        const Icon(
          Icons.favorite_rounded,
          color: _gold,
          size: 22,
        ),
        const SizedBox(height: 9),
        Text(
          'تقبّل الله منا ومنكم صالح الأعمال',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white70 : _darkGreen,
          ),
        ),
      ],
    );
  }
}

class _DuaDecoration extends StatelessWidget {
  const _DuaDecoration();

  static const Color _gold = Color(0xFFC6A15B);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _line(),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Icon(
            Icons.spa_rounded,
            color: _gold,
            size: 25,
          ),
        ),
        _line(),
      ],
    );
  }

  Widget _line() {
    return Container(
      width: 48,
      height: 1,
      color: _gold.withValues(alpha: 0.55),
    );
  }
}

class _Ornament extends StatelessWidget {
  const _Ornament();

  static const Color _gold = Color(0xFFC6A15B);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 17),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _line(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 13,
              color: _gold,
            ),
          ),
          _line(),
        ],
      ),
    );
  }

  Widget _line() {
    return Container(
      width: 35,
      height: 1,
      color: _gold.withValues(alpha: 0.4),
    );
  }
}