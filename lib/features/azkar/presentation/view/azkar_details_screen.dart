import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart'; // بيصدّر XFile و ShareParams

import '../../data/api/azkar_local_data.dart';
import '../../data/model/azkar_category_model.dart';
import '../../data/model/azkar_model.dart';
import '../view_model/azkar_details_cubit.dart';

import '../../../favorites/data/api/favorites_local_data.dart';
import '../../../favorites/presentation/view_model/favorites_cubit.dart';

class AzkarDetailsScreen extends StatelessWidget {
  final AzkarCategoryModel category;

  const AzkarDetailsScreen({
    super.key,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AzkarDetailsCubit(AzkarLocalData())
            ..loadAzkar(category.id),
        ),
        // ملحوظة: الأفضل يتعمل FavoritesCubit مرة واحدة فوق MaterialApp
        // عشان شاشة المفضلة تتحدث تلقائيًا (شوف النصائح).
        BlocProvider(
          create: (_) => FavoritesCubit(FavoritesLocalData())
            ..loadFavorites(),
        ),
      ],
      child: _AzkarDetailsView(category: category),
    );
  }
}

class _AzkarDetailsView extends StatefulWidget {
  final AzkarCategoryModel category;

  const _AzkarDetailsView({required this.category});

  @override
  State<_AzkarDetailsView> createState() => _AzkarDetailsViewState();
}

class _AzkarDetailsViewState extends State<_AzkarDetailsView> {
  static const Color _green = Color(0xFF176B50);
  static const Color _darkGreen = Color(0xFF104B3A);
  static const Color _gold = Color(0xFFD6AD62);

  final GlobalKey _shareKey = GlobalKey();

  bool _isCounting = false;
  bool _isSharingImage = false;

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get _background =>
      _isDark ? const Color(0xFF101A17) : const Color(0xFFF5F7F3);

  Color get _surface => _isDark ? const Color(0xFF1B2923) : Colors.white;

  Color get _textColor =>
      _isDark ? const Color(0xFFF2F4EF) : const Color(0xFF24352D);

  Color get _secondaryText =>
      _isDark ? Colors.white60 : const Color(0xFF829087);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: BlocBuilder<AzkarDetailsCubit, AzkarDetailsState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(
                child: CircularProgressIndicator(color: _green),
              );
            }

            if (state.error != null) {
              return _buildError(state.error!);
            }

            if (state.azkar.isEmpty) {
              return _buildEmpty();
            }

            if (state.isCompleted) {
              return _buildCompleted(state);
            }

            final zekr = state.currentAzkar;

            if (zekr == null) {
              return _buildEmpty();
            }

            return Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    child: Column(
                      children: [
                        _buildProgress(state),
                        const SizedBox(height: 20),
                        _buildChooseButton(state),
                        const SizedBox(height: 22),
                        _buildZekrCard(state, zekr),
                        const SizedBox(height: 25),
                        _buildCounter(state),
                        const SizedBox(height: 16),
                        Text(
                          'اضغط على الدائرة للتسبيح',
                          style: TextStyle(
                            color: _secondaryText,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // Header

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_darkGreen, _green],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(28),
        ),
      ),
      child: Row(
        children: [
          _headerButton(
            icon: Icons.arrow_forward_rounded,
            onTap: () => Navigator.pop(context),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.category.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'اجعل لسانك رطبًا بذكر الله',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.auto_awesome,
              color: _gold,
              size: 23,
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white.withValues(alpha: 0.13),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          width: 43,
          height: 43,
          child: Icon(icon, color: Colors.white),
        ),
      ),
    );
  }

  // Progress

  Widget _buildProgress(AzkarDetailsState state) {
    final total = state.azkar.length;
    final completed = state.completedCount;
    final progress = total == 0 ? 0.0 : completed / total;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.flag_rounded, color: _green, size: 19),
                  const SizedBox(width: 8),
                  Text(
                    'إنجازك في هذا القسم',
                    style: TextStyle(
                      color: _textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              Text(
                '$completed من $total',
                style: const TextStyle(
                  color: _green,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: _green.withValues(alpha: 0.10),
              valueColor: const AlwaysStoppedAnimation(_green),
            ),
          ),
        ],
      ),
    );
  }

  // Choose zekr

  Widget _buildChooseButton(AzkarDetailsState state) {
    return Material(
      color: _green.withValues(alpha: _isDark ? 0.16 : 0.07),
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: () => _showAzkarList(state),
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: _green.withValues(alpha: 0.17)),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: _green,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  color: Colors.white,
                  size: 21,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'قائمة الأذكار',
                      style: TextStyle(
                        color: _textColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'اختر الذكر الذي تريد قراءته',
                      style: TextStyle(color: _secondaryText, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Text(
                '${state.azkar.length} ذكر',
                style: const TextStyle(
                  color: _green,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 14,
                color: _green,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Main zekr card
  // ✅ الـ RepaintBoundary بقى حوالين المحتوى بس (من غير أزرار النسخ والمشاركة)
  // وله خلفية صريحة، عشان الصورة المشاركة تطلع نضيفة ومش شفافة.

  Widget _buildZekrCard(AzkarDetailsState state, AzkarModel zekr) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: _gold.withValues(alpha: 0.38), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: _green.withValues(alpha: 0.055),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          RepaintBoundary(
            key: _shareKey,
            child: Container(
              width: double.infinity,
              color: _surface,
              padding: const EdgeInsets.fromLTRB(21, 22, 21, 20),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.auto_awesome, color: _gold, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'الذكر الحالي',
                        style: TextStyle(
                          color: _secondaryText,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _green.withValues(alpha: 0.09),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${state.currentIndex + 1} / ${state.azkar.length}',
                          style: const TextStyle(
                            color: _green,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 27),
                  const Icon(
                    Icons.format_quote_rounded,
                    color: _gold,
                    size: 35,
                  ),
                  const SizedBox(height: 12),
                  SelectableText(
                    zekr.text,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      color: _textColor,
                      fontSize: 25,
                      height: 2.0,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    width: 55,
                    height: 2,
                    decoration: BoxDecoration(
                      color: _gold,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 17),
                  if (zekr.reference.isNotEmpty) ...[
                    Text(
                      zekr.reference,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _secondaryText,
                        fontSize: 12,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: _gold.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.repeat_rounded,
                          color: _gold,
                          size: 17,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          'عدد التكرار: ${zekr.repeat}',
                          style: TextStyle(
                            color: _textColor,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Divider(
            color: _secondaryText.withValues(alpha: 0.15),
            height: 1,
            indent: 21,
            endIndent: 21,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
            child: _buildActions(zekr),
          ),
        ],
      ),
    );
  }

  // Actions

  Widget _buildActions(AzkarModel zekr) {
    return BlocBuilder<FavoritesCubit, FavoritesState>(
      builder: (context, _) {
        final isFavorite = context.read<FavoritesCubit>().isFavorite(zekr);

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _actionButton(
              icon: Icons.copy_rounded,
              label: 'نسخ',
              onTap: () => _copyZekr(zekr),
            ),
            _actionButton(
              icon: Icons.share_rounded,
              label: 'مشاركة',
              onTap: () => _shareZekr(zekr),
            ),
            _actionButton(
              icon: Icons.image_outlined,
              label: 'صورة',
              onTap: _shareZekrAsImage,
            ),
            _actionButton(
              icon: isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              label: 'المفضلة',
              iconColor: isFavorite ? Colors.redAccent : _green,
              onTap: () => _toggleFavorite(zekr),
            ),
          ],
        );
      },
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
        child: Column(
          children: [
            Icon(icon, color: iconColor ?? _green, size: 21),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: _secondaryText,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Counter

  Widget _buildCounter(AzkarDetailsState state) {
    final remaining = state.remaining;

    return Column(
      children: [
        Text(
          'المتبقي من التكرار',
          style: TextStyle(
            color: _secondaryText,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 14),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: remaining > 0 ? _decrement : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 145,
            height: 145,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: remaining > 0
                    ? const [_green, _darkGreen]
                    : const [_gold, Color(0xFFB98C43)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: _green.withValues(alpha: 0.22),
                  blurRadius: 24,
                  offset: const Offset(0, 9),
                ),
              ],
              border: Border.all(
                color: _gold.withValues(alpha: 0.8),
                width: 4,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$remaining',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 43,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  remaining == 0 ? 'اكتمل' : 'اضغط هنا',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 13),
        TextButton.icon(
          onPressed: () => context.read<AzkarDetailsCubit>().resetCounter(),
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: const Text('إعادة العداد'),
          style: TextButton.styleFrom(foregroundColor: _green),
        ),
      ],
    );
  }

  // Counter action

  void _decrement() {
    if (_isCounting) return;
    _isCounting = true;

    HapticFeedback.lightImpact(); // ✅ إحساس بالضغطة زي السبحة
    context.read<AzkarDetailsCubit>().decrement();

    Future.delayed(const Duration(milliseconds: 120), () {
      if (mounted) _isCounting = false;
    });
  }

  // Choose zekr sheet

  void _showAzkarList(AzkarDetailsState state) {
    // 🐞 الإصلاح الأساسي: الـ BottomSheet بيتفتح في Route جديد فوق الشاشة،
    // فالـ context اللي جوه الـ builder مش شايف الـ BlocProvider.
    // عشان كده بناخد الـ cubit من هنا قبل ما نفتح الشيت.
    final cubit = context.read<AzkarDetailsCubit>();
    final sheetHeight = MediaQuery.of(context).size.height * 0.78;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          height: sheetHeight,
          decoration: BoxDecoration(
            color: _background,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: _secondaryText.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
                child: Row(
                  children: [
                    Container(
                      width: 45,
                      height: 45,
                      decoration: BoxDecoration(
                        color: _green.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.menu_book_rounded,
                        color: _green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'اختر الذكر',
                            style: TextStyle(
                              color: _textColor,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'يمكنك الانتقال لأي ذكر في القائمة',
                            style: TextStyle(
                              color: _secondaryText,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Divider(
                color: _secondaryText.withValues(alpha: 0.15),
                height: 1,
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.azkar.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 9),
                  itemBuilder: (_, index) {
                    final zekr = state.azkar[index];
                    final isSelected = index == state.currentIndex;

                    return Material(
                      color: isSelected
                          ? _green.withValues(alpha: 0.10)
                          : _surface,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          cubit.selectAzkar(index); // ✅ بدل context.read
                          Navigator.pop(sheetContext);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? _green.withValues(alpha: 0.45)
                                  : _secondaryText.withValues(alpha: 0.12),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 37,
                                height: 37,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? _green
                                      : _green.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: Text(
                                  '${index + 1}',
                                  style: TextStyle(
                                    color: isSelected ? Colors.white : _green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  zekr.text,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textDirection: TextDirection.rtl,
                                  style: TextStyle(
                                    color: _textColor,
                                    fontSize: 13,
                                    height: 1.7,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                              if (isSelected)
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: _green,
                                  size: 21,
                                )
                              else
                                Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  color: _secondaryText,
                                  size: 13,
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // مكان ظهور نافذة المشاركة على iPad (من غيره التطبيق بيقع على iPad)
  Rect? _shareOrigin() {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  // Copy

  Future<void> _copyZekr(AzkarModel zekr) async {
    await Clipboard.setData(ClipboardData(text: zekr.text));
    if (!mounted) return;
    _showMessage('تم نسخ الذكر');
  }

  // Share text

  Future<void> _shareZekr(AzkarModel zekr) async {
    final reference =
        zekr.reference.isNotEmpty ? '\n\n${zekr.reference}' : '';

    try {
      await SharePlus.instance.share(
        ShareParams(
          text: '${zekr.text}$reference\n\nمن تطبيق أذكاري',
          sharePositionOrigin: _shareOrigin(),
        ),
      );
    } catch (_) {
      if (mounted) _showMessage('تعذرت المشاركة');
    }
  }

  // Share as image

  Future<void> _shareZekrAsImage() async {
    if (_isSharingImage) return; // منع الضغط المتكرر
    _isSharingImage = true;

    try {
      // نستنى الفريم الحالي يخلص رسم عشان toImage ما يعملش assertion
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;

      final boundary = _shareKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;

      if (boundary == null) {
        _showMessage('تعذر تجهيز صورة الذكر');
        return;
      }

      final ui.Image image = await boundary.toImage(pixelRatio: 3);
      final byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      image.dispose();

      if (!mounted) return;

      if (byteData == null) {
        _showMessage('تعذر إنشاء الصورة');
        return;
      }

      final bytes = byteData.buffer.asUint8List();

      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              bytes,
              mimeType: 'image/png',
              name: 'athkari.png',
            ),
          ],
          fileNameOverrides: ['athkari.png'],
          sharePositionOrigin: _shareOrigin(),
        ),
      );
    } catch (e, s) {
      debugPrint('Share image error: $e\n$s'); // عشان تشوف السبب الحقيقي
      if (mounted) _showMessage('حدث خطأ أثناء إنشاء الصورة');
    } finally {
      _isSharingImage = false;
    }
  }

  // Favorite

  Future<void> _toggleFavorite(AzkarModel zekr) async {
    final favoritesCubit = context.read<FavoritesCubit>();
    await favoritesCubit.toggleFavorite(zekr);

    if (!mounted) return;

    _showMessage(
      favoritesCubit.isFavorite(zekr)
          ? 'تمت الإضافة إلى المفضلة'
          : 'تمت الإزالة من المفضلة',
    );
  }

  // Completed

  Widget _buildCompleted(AzkarDetailsState state) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 125,
              height: 125,
              decoration: BoxDecoration(
                color: _gold.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: _gold,
                size: 78,
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'أحسنت!',
              style: TextStyle(
                color: _textColor,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'لقد أتممت أذكار هذا القسم\nتقبل الله منك وجعلها في ميزان حسناتك',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _secondaryText,
                fontSize: 15,
                height: 1.9,
              ),
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.verified_rounded, color: _green, size: 23),
                  const SizedBox(width: 10),
                  Text(
                    'أتممت ${state.azkar.length} ذكر',
                    style: TextStyle(
                      color: _textColor,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: () =>
                    context.read<AzkarDetailsCubit>().restartAzkar(),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('ابدأ الأذكار من جديد'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _green,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'العودة إلى الأقسام',
                style: TextStyle(color: _green),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Empty and error

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.menu_book_rounded, color: _secondaryText, size: 55),
          const SizedBox(height: 15),
          Text(
            'لا توجد أذكار في هذا القسم',
            style: TextStyle(color: _textColor),
          ),
          const SizedBox(height: 15),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('رجوع'),
          ),
        ],
      ),
    );
  }

  Widget _buildError(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Colors.redAccent,
              size: 50,
            ),
            const SizedBox(height: 15),
            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(color: _textColor),
            ),
            const SizedBox(height: 15),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('رجوع'),
            ),
          ],
        ),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, textAlign: TextAlign.center),
          behavior: SnackBarBehavior.floating,
          backgroundColor: _darkGreen,
          duration: const Duration(seconds: 2),
        ),
      );
  }
}