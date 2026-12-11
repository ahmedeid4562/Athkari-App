import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/app_colors.dart';
import '../../data/api/daily_dua_local_data.dart';
import '../view_model/daily_dua_cubit.dart';

class DailyDuaScreen extends StatelessWidget {
  const DailyDuaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DailyDuaCubit(DailyDuaLocalData())..loadDailyDua(),
      child: const _DailyDuaContent(),
    );
  }
}

class _DailyDuaContent extends StatefulWidget {
  const _DailyDuaContent();

  @override
  State<_DailyDuaContent> createState() => _DailyDuaContentState();
}

class _DailyDuaContentState extends State<_DailyDuaContent> {
  static const String _closingDua =
      'اللهم اجعل ألسنتنا عامرة بذكرك وقلوبنا مطمئنة بقربك';

  final GlobalKey _imageKey = GlobalKey();
  bool _isSharingImage = false;

  // ✅ مكان واحد يبني نص الدعاء (للنسخ والمشاركة)،
  // ومن غير سطور فاضية لو العنوان أو المرجع فاضيين.
  String _buildDuaText(dynamic dua, {bool withAppName = false}) {
    final parts = <String>[
      if ((dua.title as String).trim().isNotEmpty) dua.title,
      dua.text,
      if ((dua.reference as String).trim().isNotEmpty) dua.reference,
      if (withAppName) 'من تطبيق أذكاري',
    ];
    return parts.join('\n\n');
  }

  // مكان ظهور نافذة المشاركة على iPad (من غيره التطبيق بيقع على iPad)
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
        ),
      );
  }

  Future<void> _copyDua(dynamic dua) async {
    await Clipboard.setData(ClipboardData(text: _buildDuaText(dua)));
    if (!mounted) return;
    _showMessage('تم نسخ الدعاء');
  }

  Future<void> _shareDuaText(dynamic dua) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: _buildDuaText(dua, withAppName: true),
          sharePositionOrigin: _shareOrigin(),
        ),
      );
    } catch (e) {
      debugPrint('Share text error: $e');
      if (mounted) _showMessage('تعذرت المشاركة');
    }
  }

  Future<void> _shareDuaImage() async {
    if (_isSharingImage) return; // ✅ منع الضغط المتكرر
    setState(() => _isSharingImage = true);

    try {
      // ✅ نستنى الفريم يخلص رسم عشان toImage ما يعملش assertion
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;

      final boundary =
          _imageKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;

      // 🐞 قبل كده كان بيعمل return وخلاص، فالمستخدم يضغط ومفيش أي حاجة تحصل
      if (boundary == null) {
        _showMessage('تعذر تجهيز صورة الدعاء');
        return;
      }

      final image = await boundary.toImage(pixelRatio: 3);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();

      if (!mounted) return;

      if (byteData == null) {
        _showMessage('تعذر إنشاء الصورة');
        return;
      }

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
      if (mounted) _showMessage('تعذر مشاركة صورة الدعاء');
    } finally {
      if (mounted) setState(() => _isSharingImage = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'دعاء اليوم',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: BlocBuilder<DailyDuaCubit, DailyDuaState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.error != null) {
            // ✅ زرار "حاول مرة أخرى" بدل ما المستخدم يفضل واقف
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 48,
                      color: theme.colorScheme.error,
                    ),
                    const SizedBox(height: 12),
                    Text(state.error!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: () =>
                          context.read<DailyDuaCubit>().loadDailyDua(),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('حاول مرة أخرى'),
                    ),
                  ],
                ),
              ),
            );
          }

          final dua = state.dua;

          if (dua == null) {
            return const Center(child: Text('لا يوجد دعاء متاح'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                _buildIntro(theme),
                const SizedBox(height: 20),
                // ✅ انتقال ناعم لما المستخدم يضغط "دعاء آخر"
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: KeyedSubtree(
                    key: ValueKey(dua.text),
                    child: _buildDuaCard(theme, dua),
                  ),
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      child: _outlinedAction(
                        theme,
                        icon: Icons.copy_rounded,
                        label: 'نسخ',
                        onPressed: () => _copyDua(dua),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _outlinedAction(
                        theme,
                        icon: Icons.share_rounded,
                        label: 'مشاركة نص',
                        onPressed: () => _shareDuaText(dua),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 49,
                  child: ElevatedButton.icon(
                    onPressed: _isSharingImage ? null : _shareDuaImage,
                    icon: _isSharingImage
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.image_rounded),
                    label: const Text('مشاركة كصورة'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // ✅ زرار ثانوي بدل زرارين أساسيين ورا بعض بنفس الشكل
                SizedBox(
                  width: double.infinity,
                  height: 49,
                  child: TextButton.icon(
                    onPressed: () => context.read<DailyDuaCubit>().changeDua(),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('دعاء آخر'),
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.primary,
                      backgroundColor:
                          theme.colorScheme.primary.withValues(alpha: 0.08),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                // 🗑️ شلت الدعاء الختامي اللي كان متكرر تحت،
                // لأنه موجود أصلًا جوه الكارت.
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildIntro(ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 15),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Container(
            width: 65,
            height: 65,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.volunteer_activism_rounded,
              size: 33,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'دعاء يطمئن قلبك',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 5),
          Text('اجعل الدعاء جزءًا من يومك', style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }

  // 🐞 الكارت كان له حواف مدورة جوه الـ RepaintBoundary مباشرة،
  // فأركان الصورة المشاركة كانت بتطلع شفافة (وبتبان سودا في واتساب).
  // دلوقتي الـ RepaintBoundary حوالين خلفية مصمتة فيها هامش صغير.
  Widget _buildDuaCard(ThemeData theme, dynamic dua) {
    return RepaintBoundary(
      key: _imageKey,
      child: ColoredBox(
        color: theme.scaffoldBackgroundColor,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: theme.colorScheme.primary.withValues(alpha: 0.2),
              width: 1.5,
            ),
          ),
          child: Column(
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                color: AppColors.lightGold,
                size: 28,
              ),
              const SizedBox(height: 15),
              Text(
                'أذكاري',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Container(width: 55, height: 2, color: AppColors.lightGold),
              if ((dua.title as String).trim().isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(
                  dua.title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
              const SizedBox(height: 22),
              Text(
                dua.text,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontSize: 21,
                  height: 2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if ((dua.reference as String).trim().isNotEmpty) ...[
                const SizedBox(height: 22),
                Divider(color: theme.dividerColor.withValues(alpha: 0.5)),
                const SizedBox(height: 12),
                Text(
                  dua.reference,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.hintColor,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              const Text(
                _closingDua,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.lightGold,
                  fontSize: 12,
                  height: 1.8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _outlinedAction(
    ThemeData theme, {
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: theme.colorScheme.primary,
        minimumSize: const Size(0, 48),
      ),
    );
  }
}