import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QuranImagesScreen extends StatefulWidget {
  const QuranImagesScreen({super.key});

  @override
  State<QuranImagesScreen> createState() => _QuranImagesScreenState();
}

class _QuranImagesScreenState extends State<QuranImagesScreen> {
  static const int totalPages = 604;
  static const String _lastPageKey = 'quran_images_last_page';

  late final PageController _pageController;

  int _currentPage = 1;
  bool _showControls = true;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersiveSticky,
    );

    _loadLastPage();
  }

  Future<void> _loadLastPage() async {
    final prefs = await SharedPreferences.getInstance();

    final savedPage = prefs.getInt(_lastPageKey) ?? 1;

    _currentPage = savedPage.clamp(1, totalPages);

    _pageController = PageController(
      initialPage: _currentPage - 1,
    );

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _savePage(int page) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(_lastPageKey, page);
  }

  void _changePage(int page) {
    if (page < 1 || page > totalPages) return;

    _pageController.animateToPage(
      page - 1,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _showPagePicker() async {
    final controller = TextEditingController(
      text: _currentPage.toString(),
    );

    final page = await showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'الانتقال إلى صفحة',
            textAlign: TextAlign.center,
          ),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            decoration: const InputDecoration(
              hintText: 'رقم الصفحة من 1 إلى 604',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                final value = int.tryParse(controller.text);

                if (value != null &&
                    value >= 1 &&
                    value <= totalPages) {
                  Navigator.pop(context, value);
                }
              },
              child: const Text('انتقال'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (page != null) {
      _changePage(page);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();

    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
    );

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F0DC),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF99733B),
              ),
            )
          : Stack(
              children: [
                Positioned.fill(
                  child: PageView.builder(
                    controller: _pageController,
                    reverse: false,
                    itemCount: totalPages,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index + 1;
                      });

                      _savePage(_currentPage);
                    },
                    itemBuilder: (context, index) {
                      final pageNumber = index + 1;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _showControls = !_showControls;
                          });
                        },
                        child: Container(
                          color: const Color(0xFFF8F0DC),
                          alignment: Alignment.center,
                          child: Image.asset(
                            'assets/data/quran/pages/$pageNumber.png',
                            fit: BoxFit.contain,
                            width: double.infinity,
                            height: double.infinity,
                            errorBuilder: (context, error, stackTrace) {
                              return const Center(
                                child: Text(
                                  'تعذر تحميل صفحة المصحف',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 16,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),

                if (_showControls) ...[
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                      bottom: false,
                      child: Container(
                        margin: const EdgeInsets.all(12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF263C32)
                              .withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(
                                Icons.arrow_back,
                                color: Colors.white,
                              ),
                            ),
                            const Expanded(
                              child: Text(
                                'المصحف الشريف',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: _showPagePicker,
                              icon: const Icon(
                                Icons.menu_book,
                                color: Colors.white,
                              ),
                              tooltip: 'اختيار الصفحة',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  Positioned(
                    bottom: 20,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF263C32)
                              .withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          'صفحة $_currentPage من $totalPages',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
