import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/api/favorites_local_data.dart';
import '../view_model/favorites_cubit.dart';

const Color _green = Color(0xFF145B45);
const Color _emerald = Color(0xFF1E8A66);
const Color _deepGreen = Color(0xFF0B382D);
const Color _gold = Color(0xFFC5A15B);
const Color _lightGold = Color(0xFFF1D9A0);
const Color _cream = Color(0xFFF8F6EF);
const Color _muted = Color(0xFF85877E);

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FavoritesCubit(FavoritesLocalData())..loadFavorites(),
      child: const _FavoritesContent(),
    );
  }
}

class _FavoritesContent extends StatelessWidget {
  const _FavoritesContent();

  Color _background(bool isDark) =>
      isDark ? const Color(0xFF0D1814) : _cream;

  // ───────────────────────── نسخ ومشاركة ─────────────────────────

  void _copyZekr(BuildContext context, dynamic azkar) {
    Clipboard.setData(
      ClipboardData(
        text:
            '${azkar.text}\n\nعدد التكرار: ${azkar.repeat}\n\nالمصدر: ${azkar.reference}',
      ),
    );

    _snack(context, 'تم نسخ الذكر');
  }

  Future<void> _shareZekr(BuildContext context, dynamic azkar) async {
    final text =
        '''
${azkar.text}

عدد التكرار: ${azkar.repeat}

المصدر: ${azkar.reference}

من تطبيق أذكاري
''';

    await SharePlus.instance.share(
      ShareParams(text: text, title: 'ذكر من تطبيق أذكاري'),
    );
  }

  Future<void> _shareZekrAsImage(BuildContext context, dynamic azkar) async {
    final boundaryKey = GlobalKey();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            try {
              await Future.delayed(const Duration(milliseconds: 300));

              final renderObject = boundaryKey.currentContext
                  ?.findRenderObject();

              if (renderObject is! RenderRepaintBoundary) {
                throw Exception('تعذر إنشاء صورة الذكر');
              }

              final ui.Image image = await renderObject.toImage(pixelRatio: 3);

              final byteData = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );

              image.dispose();

              if (byteData == null) {
                throw Exception('تعذر تحويل الصورة');
              }

              final bytes = byteData.buffer.asUint8List();

              if (!dialogContext.mounted) return;

              Navigator.of(dialogContext).pop();

              if (!context.mounted) return;

              await SharePlus.instance.share(
                ShareParams(
                  title: 'ذكر من تطبيق أذكاري',
                  text: 'ذكر من تطبيق أذكاري',
                  files: [
                    XFile.fromData(
                      bytes,
                      mimeType: 'image/png',
                      name: 'athkari.png',
                    ),
                  ],
                ),
              );
            } catch (e) {
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }

              if (context.mounted) {
                _snack(context, 'حدث خطأ أثناء تجهيز الصورة: $e');
              }
            }
          });

          return Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: RepaintBoundary(
                key: boundaryKey,
                // 🐞 خلفية مصمتة حوالين الكارت، عشان أركان الصورة المشاركة
                // ما تطلعش شفافة (وبتبان سودا في واتساب).
                child: ColoredBox(
                  color: _background(isDark),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: _FavoriteZekrImage(azkar: azkar),
                  ),
                ),
              ),
            ),
          );
        },
      );
    } catch (e) {
      if (context.mounted) {
        _snack(context, 'تعذرت مشاركة الصورة: $e');
      }
    }
  }

  void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  // ───────────────────────── الحذف ─────────────────────────

  // بنستنى النتيجة سواء الدالة بترجع Future أو void.
  Future<void> _await(dynamic result) async {
    if (result is Future) await result;
  }

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    IconData icon = Icons.favorite_border_rounded,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
          icon: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.redAccent.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.redAccent, size: 30),
          ),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          content: Text(message, textAlign: TextAlign.center),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(confirmLabel),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  Future<void> _removeFavorite(BuildContext context, dynamic azkar) async {
    final cubit = context.read<FavoritesCubit>();

    try {
      // dynamic عشان نستنى الحذف يخلص أيًا كان نوع الإرجاع
      await _await((cubit as dynamic).removeFavorite(azkar));

      if (context.mounted) _snack(context, 'تم الحذف من المفضلة');
    } catch (e) {
      debugPrint('Remove favorite error: $e');
      if (context.mounted) _snack(context, 'تعذر الحذف: $e');
    }
  }

  Future<void> _confirmAndRemove(BuildContext context, dynamic azkar) async {
    final ok = await _confirm(
      context,
      title: 'حذف من المفضلة',
      message: 'هل تريد حذف هذا الذكر من قائمة المفضلة؟',
      confirmLabel: 'حذف',
    );

    if (ok && context.mounted) {
      await _removeFavorite(context, azkar);
    }
  }

  Future<void> _confirmAndRemoveAll(BuildContext context) async {
    final cubit = context.read<FavoritesCubit>();
    final items = List.of(cubit.state.favorites);

    if (items.isEmpty) return;

    final ok = await _confirm(
      context,
      title: 'حذف كل المفضلة',
      message: 'سيتم حذف ${items.length} أذكار من المفضلة. هل أنت متأكد؟',
      confirmLabel: 'حذف الكل',
      icon: Icons.delete_sweep_rounded,
    );

    if (!ok) return;

    try {
      for (final item in items) {
        await _await((cubit as dynamic).removeFavorite(item));
      }

      if (context.mounted) _snack(context, 'تم حذف كل الأذكار المفضلة');
    } catch (e) {
      debugPrint('Remove all favorites error: $e');
      if (context.mounted) _snack(context, 'تعذر الحذف: $e');
    }
  }

  // ───────────────────────── الواجهة ─────────────────────────

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
            'الأذكار المفضلة',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 20,
              color: Colors.white,
            ),
          ),
        ),
        centerTitle: true,
        actions: [
          BlocBuilder<FavoritesCubit, FavoritesState>(
            builder: (context, state) {
              if (state.isLoading || state.favorites.isEmpty) {
                return const SizedBox.shrink();
              }

              return IconButton(
                onPressed: () => _confirmAndRemoveAll(context),
                icon: const Icon(Icons.delete_sweep_rounded),
                tooltip: 'حذف الكل',
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<FavoritesCubit, FavoritesState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: _gold),
            );
          }

          if (state.error != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(state.error!, textAlign: TextAlign.center),
              ),
            );
          }

          if (state.favorites.isEmpty) {
            return _buildEmptyState(context);
          }

          return ListView.separated(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
            itemCount: state.favorites.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              if (index == 0) {
                return _buildSummary(context, state.favorites.length);
              }

              final azkar = state.favorites[index - 1];

              return _Entrance(
                index: index - 1,
                child: _buildDismissible(
                  context,
                  azkar: azkar,
                  number: index,
                ),
              );
            },
          );
        },
      ),
    );
  }

  // اسحب الكارت يمين أو شمال لحذفه (مع تأكيد).
  Widget _buildDismissible(
    BuildContext context, {
    required dynamic azkar,
    required int number,
  }) {
    Widget background(Alignment alignment) {
      return Container(
        alignment: alignment,
        padding: const EdgeInsets.symmetric(horizontal: 26),
        decoration: BoxDecoration(
          color: Colors.redAccent.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Icon(
          Icons.delete_rounded,
          color: Colors.white,
          size: 30,
        ),
      );
    }

    return Dismissible(
      key: ValueKey('fav_${azkar.text.hashCode}_${azkar.reference.hashCode}'),
      background: background(Alignment.centerLeft),
      secondaryBackground: background(Alignment.centerRight),
      confirmDismiss: (_) async {
        // نحذف بنفسنا ونرجع false، والكارت بيختفي لما القائمة تتحدث.
        await _confirmAndRemove(context, azkar);
        return false;
      },
      child: _buildFavoriteCard(context, azkar: azkar, number: number),
    );
  }

  Widget _buildSummary(BuildContext context, int count) {
    return Container(
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF176B50), _deepGreen],
        ),
        border: Border.all(color: _gold.withValues(alpha: 0.30)),
        boxShadow: [
          BoxShadow(
            color: _deepGreen.withValues(alpha: 0.28),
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
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: _gold.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(color: _gold.withValues(alpha: 0.45)),
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  color: _lightGold,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'أذكارك المحفوظة',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'لديك $count أذكار محفوظة',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'اسحب أي ذكر لحذفه',
                      style: TextStyle(
                        color: _lightGold.withValues(alpha: 0.75),
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$count',
                style: const TextStyle(
                  color: _lightGold,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 170,
              height: 170,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 170,
                    height: 170,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _gold.withValues(alpha: 0.18),
                        width: 1.2,
                      ),
                    ),
                  ),
                  Container(
                    width: 138,
                    height: 138,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _gold.withValues(alpha: 0.08),
                      border: Border.all(
                        color: _gold.withValues(alpha: 0.28),
                      ),
                    ),
                  ),
                  Container(
                    width: 96,
                    height: 96,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: [_emerald, _deepGreen],
                      ),
                    ),
                    child: const Icon(
                      Icons.favorite_border_rounded,
                      size: 46,
                      color: _lightGold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            Text(
              'لا توجد أذكار مفضلة',
              style: TextStyle(
                color: isDark ? Colors.white : _deepGreen,
                fontSize: 21,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'احتفظ بالأذكار التي تحبها بالضغط على علامة القلب لتجدها هنا بسهولة.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark ? Colors.white60 : _muted,
                fontSize: 13.5,
                height: 1.8,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFavoriteCard(
    BuildContext context, {
    required dynamic azkar,
    required int number,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF172A23) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : const Color(0xFFECE7D9),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: _gold.withValues(alpha: 0.12),
                  blurRadius: 22,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [_emerald, _deepGreen],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$number',
                  style: const TextStyle(
                    color: _lightGold,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : _green.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    _actionButton(
                      context,
                      icon: Icons.copy_rounded,
                      tooltip: 'نسخ الذكر',
                      onPressed: () => _copyZekr(context, azkar),
                    ),
                    _actionButton(
                      context,
                      icon: Icons.share_rounded,
                      tooltip: 'مشاركة الذكر',
                      onPressed: () => _shareZekr(context, azkar),
                    ),
                    _actionButton(
                      context,
                      icon: Icons.image_rounded,
                      tooltip: 'مشاركة الذكر كصورة',
                      onPressed: () => _shareZekrAsImage(context, azkar),
                    ),
                    _actionButton(
                      context,
                      icon: Icons.delete_outline_rounded,
                      tooltip: 'حذف من المفضلة',
                      color: Colors.redAccent,
                      onPressed: () => _confirmAndRemove(context, azkar),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Icon(
            Icons.auto_awesome_rounded,
            color: _gold.withValues(alpha: 0.8),
            size: 16,
          ),
          const SizedBox(height: 8),
          Text(
            azkar.text,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              color: isDark ? Colors.white : _deepGreen,
              fontSize: 19,
              height: 1.95,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _gold.withValues(alpha: isDark ? 0.14 : 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    azkar.reference,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isDark ? _lightGold : const Color(0xFF8A6D2F),
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: _emerald.withValues(alpha: isDark ? 0.2 : 0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.repeat_rounded,
                      size: 14,
                      color: isDark ? Colors.white : _green,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${azkar.repeat}',
                      style: TextStyle(
                        color: isDark ? Colors.white : _deepGreen,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionButton(
    BuildContext context, {
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
    Color? color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return IconButton(
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
      padding: EdgeInsets.zero,
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(
        icon,
        color: color ?? (isDark ? Colors.white70 : _green),
        size: 20,
      ),
    );
  }
}

// Fade + slide entrance for the first few cards.
class _Entrance extends StatelessWidget {
  final int index;
  final Widget child;

  const _Entrance({required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    if (index > 7) return child;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 450 + index * 70),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, value, c) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 24 * (1 - value)),
            child: c,
          ),
        );
      },
    );
  }
}

class _FavoriteZekrImage extends StatelessWidget {
  final dynamic azkar;

  const _FavoriteZekrImage({required this.azkar});

  @override
  Widget build(BuildContext context) {
    final fontSize = azkar.text.length > 250
        ? 17.0
        : azkar.text.length > 150
        ? 19.0
        : 23.0;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        width: 340,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Color(0xFF176B50), _deepGreen, Color(0xFF06241D)],
            stops: [0, 0.6, 1],
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: const Color(0xFFD6B76C), width: 2),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _PatternPainter(_gold.withValues(alpha: 0.08)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.mosque_rounded,
                    color: Color(0xFFD6B76C),
                    size: 38,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'أذكاري',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Container(
                    width: 65,
                    height: 2,
                    color: const Color(0xFFD6B76C),
                  ),
                  const SizedBox(height: 18),
                  const Icon(
                    Icons.auto_awesome_rounded,
                    color: Color(0xFFD6B76C),
                    size: 22,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    azkar.text,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: fontSize,
                      height: 1.7,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFD6B76C).withValues(alpha: 0.6),
                      ),
                    ),
                    child: Text(
                      'عدد التكرار: ${azkar.repeat}',
                      style: const TextStyle(
                        color: Color(0xFFFFE5A3),
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    azkar.reference,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    height: 1,
                    width: double.infinity,
                    color: Colors.white24,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'شارك الأجر ولا تنسَ ذكر الله',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFFFFE5A3),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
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