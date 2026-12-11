import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../home/presentation/view/home_screen.dart';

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

  // ✅ كلاس صغير بدل Map<String, String>:
  // مفيش ! في كل حتة، والغلط في اسم مفتاح بيظهر وقت الكتابة مش وقت التشغيل.
  static const List<_OnboardingPage> _pages = [
    _OnboardingPage(
      image: 'assets/images/onboarding/quran.jpg',
      title: 'القرآن الكريم بين يديك',
      description:
          'اقرأ كتاب الله في أي وقت، وتصفّح السور والآيات، واحفظ موضع قراءتك لتكمل من حيث توقفت.',
      label: 'نور قلبك بالقرآن',
    ),
    _OnboardingPage(
      image: 'assets/images/onboarding/tasbeeh.jpg',
      title: 'اجعل لسانك عامرًا بالذكر',
      description:
          'حافظ على أذكار الصباح والمساء وأذكار الصلاة والنوم، واستخدم المسبحة الإلكترونية في تسبيحك.',
      label: 'اذكر الله في كل وقت',
    ),
    _OnboardingPage(
      image: 'assets/images/onboarding/mosque.jpg',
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
    final secondaryText =
        isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;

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
        backgroundColor: theme.scaffoldBackgroundColor,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Column(
              children: [
                SizedBox(
                  height: 45,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    // ✅ "تخطي" ملهاش لازمة في آخر صفحة
                    child: AnimatedOpacity(
                      opacity: _isLastPage ? 0 : 1,
                      duration: const Duration(milliseconds: 200),
                      child: TextButton(
                        onPressed: _isLastPage ? null : _finishOnboarding,
                        child: Text(
                          'تخطي',
                          style: TextStyle(
                            color: secondaryText,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _pages.length,
                    onPageChanged: (index) {
                      setState(() => _currentPage = index);
                    },
                    itemBuilder: (context, index) => _buildPage(
                      theme,
                      _pages[index],
                      isDark: isDark,
                      secondaryText: secondaryText,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _buildDots(),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _nextPage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      _isLastPage ? 'ابدأ رحلتك الآن' : 'التالي',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 🐞 الصورة كان طولها 36% من طول الشاشة كلها + العنوان + الوصف،
  // فعلى الموبايلات الصغيرة أو بالعرض أو لو الخط مكبّر من الإعدادات
  // كان بيطلع الشريط الأصفر "RenderFlex overflowed".
  // دلوقتي الصورة بتاخد نسبة من المساحة المتاحة فعلًا، والمحتوى بيسكرول لو مش كفاية.
  Widget _buildPage(
    ThemeData theme,
    _OnboardingPage page, {
    required bool isDark,
    required Color secondaryText,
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
                const SizedBox(height: 32),
                Text(
                  page.title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkText : AppColors.lightText,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  page.description,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: secondaryText,
                    height: 1.9,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildImage(_OnboardingPage page, double height) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              page.image,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  child: const Icon(
                    Icons.image_not_supported_outlined,
                    size: 65,
                    color: AppColors.primary,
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
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.65),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 22,
              right: 20,
              left: 20,
              child: Text(
                page.label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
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
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 30 : 9,
          height: 9,
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.primary
                : AppColors.primary.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(10),
          ),
        );
      }),
    );
  }
}

class _OnboardingPage {
  final String image;
  final String title;
  final String description;
  final String label;

  const _OnboardingPage({
    required this.image,
    required this.title,
    required this.description,
    required this.label,
  });
}