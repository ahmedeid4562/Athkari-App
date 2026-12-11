import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/theme/theme_controller.dart';
import '../../../home/presentation/view/home_screen.dart';

const Color _green = Color(0xFF145B45);
const Color _emerald = Color(0xFF1E8A66);
const Color _deepGreen = Color(0xFF0B382D);
const Color _gold = Color(0xFFC5A15B);
const Color _lightGold = Color(0xFFF1D9A0);
const Color _cream = Color(0xFFF8F6EF);
const Color _muted = Color(0xFF85877E);

class OnboardingScreen extends StatefulWidget {
  final ThemeController themeController;

  const OnboardingScreen({super.key, required this.themeController});

  // ✅ المفتاح في مكان واحد عشان main.dart يقرا نفس الاسم بالظبط
  static const String completedKey = 'onboarding_completed';

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();

  int _currentPage = 0;
  bool _isFinishing = false;

  static const List<_OnboardingPage> _pages = [
    _OnboardingPage(
      image: 'assets/images/onboarding/quran.jpg',
      icon: Icons.menu_book_rounded,
      title: 'القرآن الكريم بين يديك',
      description:
          'اقرأ كتاب الله في أي وقت، وتصفّح السور والآيات، واحفظ موضع قراءتك لتكمل من حيث توقفت.',
      label: 'نور قلبك بالقرآن',
    ),
    _OnboardingPage(
      image: 'assets/images/onboarding/tasbeeh.jpg',
      icon: Icons.radio_button_checked_rounded,
      title: 'اجعل لسانك عامرًا بالذكر',
      description:
          'حافظ على أذكار الصباح والمساء وأذكار الصلاة والنوم، واستخدم المسبحة الإلكترونية في تسبيحك.',
      label: 'اذكر الله في كل وقت',
    ),
    _OnboardingPage(
      image: 'assets/images/onboarding/mosque.jpg',
      icon: Icons.mosque_rounded,
      title: 'رفيقك في طريق الطاعة',
      description:
          'احفظ أذكارك وأدعيتك المفضلة، واستقبل تذكيرات يومية تساعدك على الاستمرار في ذكر الله.',
      label: 'خطوة أقرب إلى الله',
    ),
  ];

  bool get _isLastPage => _currentPage == _pages.length - 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // ✅ تحميل الصور مسبقًا عشان ما يحصلش "وميض" أبيض وانت بتقلب الصفحات
    for (final page in _pages) {
      precacheImage(AssetImage(page.image), context);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    // 🐞 من غير الحماية دي، ضغطتين بسرعة على "تخطي" أو "ابدأ"
    // كانوا بيعملوا pushReplacement مرتين.
    if (_isFinishing) return;
    _isFinishing = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(OnboardingScreen.completedKey, true);
    } catch (e) {
      // ✅ لو الحفظ فشل، المستخدم يكمل للتطبيق عادي بدل ما يفضل محبوس هنا
      debugPrint('Onboarding save error: $e');
    }

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => HomeScreen(themeController: widget.themeController),
      ),
    );
  }

  void _nextPage() {
    if (_isLastPage) {
      _finishOnboarding();
      return;
    }

    _pageController.nextPage(
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // ✅ زرار الرجوع في أندرويد يرجع صفحة بدل ما يقفل التطبيق
    return PopScope(
      canPop: _currentPage == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _pageController.previousPage(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeInOut,
          );
        }
      },
      child: Scaffold(
        backgroundColor: isDark ? const Color(0xFF0D1814) : _cream,
        body: Stack(
          children: [
            // Soft glow behind the content
            Positioned(
              top: -120,
              left: -80,
              right: -80,
              child: Container(
                height: 360,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      (isDark ? _emerald : _gold)
                          .withValues(alpha: isDark ? 0.22 : 0.20),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Column(
                  children: [
                    _buildTopBar(isDark),
                    Expanded(
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: _pages.length,
                        physics: const BouncingScrollPhysics(),
                        onPageChanged: (index) {
                          setState(() => _currentPage = index);
                        },
                        itemBuilder: (context, index) {
                          final page = _buildPage(
                            theme,
                            _pages[index],
                            isDark: isDark,
                          );

                          // Subtle parallax: neighbours fade and shrink a bit
                          return AnimatedBuilder(
                            animation: _pageController,
                            child: page,
                            builder: (context, child) {
                              var value = _currentPage.toDouble();
                              if (_pageController.hasClients &&
                                  _pageController.position.haveDimensions) {
                                value = _pageController.page ?? value;
                              }
                              final d = (value - index).abs().clamp(0.0, 1.0);

                              return Opacity(
                                opacity: 1 - d * 0.6,
                                child: Transform.scale(
                                  scale: 1 - d * 0.06,
                                  child: child,
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildDots(),
                    const SizedBox(height: 22),
                    _buildButton(),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(bool isDark) {
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [_emerald, _deepGreen],
              ),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.mosque_rounded,
              color: _lightGold,
              size: 21,
            ),
          ),
          const SizedBox(width: 10),
          ShaderMask(
            shaderCallback: (rect) => LinearGradient(
              colors: isDark
                  ? const [Colors.white, _lightGold]
                  : const [_deepGreen, _emerald],
            ).createShader(rect),
            child: const Text(
              'أذكاري',
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const Spacer(),
          // ✅ "تخطي" ملهاش لازمة في آخر صفحة
          AnimatedOpacity(
            opacity: _isLastPage ? 0 : 1,
            duration: const Duration(milliseconds: 200),
            child: TextButton(
              onPressed: _isLastPage ? null : _finishOnboarding,
              style: TextButton.styleFrom(
                backgroundColor: isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: Text(
                'تخطي',
                style: TextStyle(
                  color: isDark ? Colors.white70 : _muted,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🐞 الصورة بتاخد نسبة من المساحة المتاحة فعلًا، والمحتوى بيسكرول
  // لو مش كفاية (موبايلات صغيرة / خط مكبّر) بدل شريط RenderFlex overflowed.
  Widget _buildPage(
    ThemeData theme,
    _OnboardingPage page, {
    required bool isDark,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final imageHeight = (constraints.maxHeight * 0.5).clamp(160.0, 380.0);

        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildImage(page, imageHeight),
                const SizedBox(height: 30),
                ShaderMask(
                  shaderCallback: (rect) => LinearGradient(
                    colors: isDark
                        ? const [Colors.white, Color(0xFFE8D6A8)]
                        : const [_deepGreen, _green],
                  ).createShader(rect),
                  child: Text(
                    page.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _goldLine(),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(Icons.auto_awesome, color: _gold, size: 13),
                    ),
                    _goldLine(),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  page.description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isDark ? Colors.white60 : _muted,
                    height: 1.9,
                    fontSize: 14.5,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _goldLine() {
    return Container(
      width: 28,
      height: 1,
      color: _gold.withValues(alpha: 0.7),
    );
  }

  Widget _buildImage(_OnboardingPage page, double height) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: _gold.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: _deepGreen.withValues(alpha: 0.28),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(29),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              page.image,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [_emerald, _deepGreen],
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      page.icon,
                      size: 70,
                      color: Colors.white.withValues(alpha: 0.8),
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
                    Colors.black.withValues(alpha: 0.03),
                    Colors.black.withValues(alpha: 0.15),
                    Colors.black.withValues(alpha: 0.80),
                  ],
                  stops: const [0, 0.45, 1],
                ),
              ),
            ),
            Positioned(
              top: 14,
              right: 14,
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.93),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(page.icon, color: _green, size: 22),
              ),
            ),
            Positioned(
              bottom: 20,
              right: 20,
              left: 20,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: _gold.withValues(alpha: 0.5)),
                ),
                child: Text(
                  page.label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: _lightGold,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_pages.length, (index) {
        final isActive = index == _currentPage;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 32 : 9,
          height: 9,
          decoration: BoxDecoration(
            gradient: isActive
                ? const LinearGradient(colors: [_gold, _lightGold])
                : null,
            color: isActive ? null : _gold.withValues(alpha: 0.28),
            borderRadius: BorderRadius.circular(10),
          ),
        );
      }),
    );
  }

  Widget _buildButton() {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Color(0xFF1B7A5C), _deepGreen],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _gold.withValues(alpha: 0.45)),
          boxShadow: [
            BoxShadow(
              color: _deepGreen.withValues(alpha: 0.35),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: _nextPage,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Text(
                      _isLastPage ? 'ابدأ رحلتك الآن' : 'التالي',
                      key: ValueKey(_isLastPage),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: _gold,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.arrow_back_rounded,
                      color: _deepGreen,
                      size: 18,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingPage {
  final String image;
  final IconData icon;
  final String title;
  final String description;
  final String label;

  const _OnboardingPage({
    required this.image,
    required this.icon,
    required this.title,
    required this.description,
    required this.label,
  });
}