import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../view_model/tasbeeh_cubit.dart';

const Color _green = Color(0xFF145B45);
const Color _emerald = Color(0xFF1E8A66);
const Color _deepGreen = Color(0xFF0B382D);
const Color _gold = Color(0xFFC5A15B);
const Color _lightGold = Color(0xFFF1D9A0);
const Color _cream = Color(0xFFF8F6EF);
const Color _muted = Color(0xFF85877E);

class TasbeehScreen extends StatelessWidget {
  const TasbeehScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TasbeehCubit(),
      child: const _TasbeehContent(),
    );
  }
}

class _TasbeehContent extends StatelessWidget {
  const _TasbeehContent();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0D1814) : _cream,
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
            'المسبحة الإلكترونية',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 20,
              color: Colors.white,
            ),
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => context.read<TasbeehCubit>().reset(),
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'تصفير العداد',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          child: Column(
            children: [
              _buildBanner(),
              const SizedBox(height: 16),
              const _ZekrSelector(),
              const SizedBox(height: 26),
              const _TasbeehCounter(),
              const SizedBox(height: 26),
              const _TasbeehInfo(),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        context.read<TasbeehCubit>().decrement();
                      },
                      icon: const Icon(Icons.remove_rounded),
                      label: const Text('تراجع'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isDark ? Colors.white : _green,
                        side: BorderSide(
                          color: _gold.withValues(alpha: 0.6),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        context.read<TasbeehCubit>().reset();
                      },
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('تصفير'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _green,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: () {
                  _showTargetDialog(context);
                },
                icon: const Icon(Icons.flag_outlined, size: 19),
                label: const Text('تغيير هدف التسبيح'),
                style: TextButton.styleFrom(foregroundColor: _gold),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBanner() {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF176B50), _deepGreen],
        ),
        border: Border.all(color: _gold.withValues(alpha: 0.30)),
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
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: _gold.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: _gold.withValues(alpha: 0.45)),
                ),
                child: const Icon(
                  Icons.spa_rounded,
                  color: _lightGold,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'اذكر الله واطمئن قلبك',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'اجعل لسانك دائمًا رطبًا بذكر الله',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 11.5,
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

  Future<void> _showTargetDialog(BuildContext context) async {
    final cubit = context.read<TasbeehCubit>();

    // الحوار بيرجّع الرقم الجديد (أو null لو المستخدم لغى)
    final target = await showDialog<int>(
      context: context,
      builder: (_) => _TargetDialog(initialTarget: cubit.state.target),
    );

    if (target == null || !context.mounted) return;

    cubit.changeTarget(target);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('تم تغيير الهدف إلى $target'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }
}

// 🐞 سبب المشكلة القديمة:
// 1) FilteringTextInputFormatter.digitsOnly بيقبل الأرقام الإنجليزي بس،
//    فلو الكيبورد بيكتب أرقام عربي (٣٣ / ٩٩) الحقل بيفضل فاضي،
//    و int.tryParse بترجع null، فزرار "حفظ" مكانش بيعمل أي حاجة ولا بيقول ليه.
// 2) الـ controller كان بيتعمل dispose وقت ما الحوار لسه بيقفل.
// دلوقتي: الحوار widget مستقل بيملك الـ controller ويقفله صح، بيحوّل الأرقام
// العربي لإنجليزي، وبيعرض رسالة خطأ لو الرقم مش صالح.
class _TargetDialog extends StatefulWidget {
  final int initialTarget;

  const _TargetDialog({required this.initialTarget});

  @override
  State<_TargetDialog> createState() => _TargetDialogState();
}

class _TargetDialogState extends State<_TargetDialog> {
  static const int _maxTarget = 1000000;
  static const List<int> _presets = [33, 99, 100, 500, 1000];

  late final TextEditingController _controller = TextEditingController(
    text: '${widget.initialTarget}',
  );

  String? _error;

  @override
  void initState() {
    super.initState();
    // نحدد الرقم كله عشان الكتابة تستبدله على طول
    _controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _controller.text.length,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setPreset(int value) {
    _controller.value = TextEditingValue(
      text: '$value',
      selection: TextSelection.collapsed(offset: '$value'.length),
    );
    setState(() => _error = null);
  }

  void _save() {
    final value = int.tryParse(_controller.text.trim());

    if (value == null || value <= 0) {
      setState(() => _error = 'اكتب رقمًا أكبر من صفر');
      return;
    }

    if (value > _maxTarget) {
      setState(() => _error = 'الحد الأقصى $_maxTarget');
      return;
    }

    Navigator.pop(context, value);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      icon: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: _gold.withValues(alpha: 0.15),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.flag_rounded, color: _gold, size: 28),
      ),
      title: const Text(
        'تغيير هدف التسبيح',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            inputFormatters: [_DigitsOnlyFormatter()],
            textAlign: TextAlign.center,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(
              hintText: 'اكتب العدد المطلوب',
              errorText: _error,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: _gold, width: 1.6),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final preset in _presets)
                GestureDetector(
                  onTap: () => _setPreset(preset),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: _gold.withValues(alpha: isDark ? 0.16 : 0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _gold.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Text(
                      '$preset',
                      style: TextStyle(
                        color: isDark ? _lightGold : const Color(0xFF8A6D2F),
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: _green,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: const Text('حفظ'),
        ),
      ],
    );
  }
}

// بيحوّل الأرقام العربية (٠-٩) والفارسية (۰-۹) لأرقام إنجليزي،
// وبيمسح أي حرف مش رقم.
class _DigitsOnlyFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final source = newValue.text;
    final cursor = newValue.selection.baseOffset;
    final buffer = StringBuffer();
    var newCursor = 0;

    for (var i = 0; i < source.length; i++) {
      final unit = source.codeUnitAt(i);
      int? digit;

      if (unit >= 0x30 && unit <= 0x39) {
        digit = unit - 0x30;
      } else if (unit >= 0x0660 && unit <= 0x0669) {
        digit = unit - 0x0660;
      } else if (unit >= 0x06F0 && unit <= 0x06F9) {
        digit = unit - 0x06F0;
      }

      if (digit == null) continue;

      buffer.write(digit);
      if (i < cursor) newCursor++;
    }

    final text = buffer.toString();

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(
        offset: newCursor > text.length ? text.length : newCursor,
      ),
    );
  }
}

class _ZekrSelector extends StatelessWidget {
  const _ZekrSelector();

  static const List<String> azkar = [
    'سبحان الله',
    'الحمد لله',
    'الله أكبر',
    'لا إله إلا الله',
    'لا حول ولا قوة إلا بالله',
    'أستغفر الله',
    'أستغفر الله وأتوب إليه',
    'سبحان الله وبحمده',
    'سبحان الله العظيم',
    'سبحان الله وبحمده، سبحان الله العظيم',
    'الحمد لله رب العالمين',
    'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير',
    'سبحان الله، والحمد لله، ولا إله إلا الله، والله أكبر',
    'اللهم صل وسلم على نبينا محمد',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocSelector<TasbeehCubit, TasbeehState, String>(
      selector: (state) => state.selectedZekr,
      builder: (context, selectedZekr) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF172A23) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.06)
                  : const Color(0xFFECE7D9),
            ),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: _gold.withValues(alpha: 0.10),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          child: Column(
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.auto_awesome, color: _gold, size: 13),
                  SizedBox(width: 6),
                  Text(
                    'الذكر الحالي',
                    style: TextStyle(
                      color: _gold,
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedZekr,
                  isExpanded: true,
                  alignment: Alignment.center,
                  borderRadius: BorderRadius.circular(18),
                  dropdownColor:
                      isDark ? const Color(0xFF172A23) : Colors.white,
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: _gold,
                  ),
                  items: azkar.map((zekr) {
                    return DropdownMenuItem<String>(
                      value: zekr,
                      child: Center(
                        child: Text(
                          zekr,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: isDark ? Colors.white : _deepGreen,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      context.read<TasbeehCubit>().selectZekr(value);
                    }
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TasbeehCounter extends StatefulWidget {
  const _TasbeehCounter();

  @override
  State<_TasbeehCounter> createState() => _TasbeehCounterState();
}

class _TasbeehCounterState extends State<_TasbeehCounter> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocSelector<TasbeehCubit, TasbeehState, (int, int)>(
      selector: (state) => (state.count, state.target),
      builder: (context, values) {
        final count = values.$1;
        final target = values.$2;
        final progress =
            target > 0 ? (count / target).clamp(0.0, 1.0) : 0.0;

        return Listener(
          onPointerDown: (_) => _set(true),
          onPointerUp: (_) => _set(false),
          onPointerCancel: (_) => _set(false),
          child: GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              context.read<TasbeehCubit>().increment();
            },
            child: AnimatedScale(
              scale: _down ? 0.95 : 1,
              duration: const Duration(milliseconds: 120),
              curve: Curves.easeOut,
              child: SizedBox(
                width: 262,
                height: 262,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: progress),
                  duration: const Duration(milliseconds: 450),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return CustomPaint(
                      painter: _RingPainter(
                        progress: value,
                        track: isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : const Color(0xFFE8E4D6),
                      ),
                      child: child,
                    );
                  },
                  child: Center(
                    child: Container(
                      width: 214,
                      height: 214,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: [Color(0xFF1B7A5C), _deepGreen],
                        ),
                        border: Border.all(
                          color: _gold.withValues(alpha: 0.7),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _deepGreen.withValues(alpha: 0.35),
                            blurRadius: 26,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _PatternPainter(
                                _gold.withValues(alpha: 0.08),
                              ),
                            ),
                          ),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.fingerprint_rounded,
                                color: _lightGold.withValues(alpha: 0.85),
                                size: 28,
                              ),
                              const SizedBox(height: 4),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 180),
                                transitionBuilder: (child, anim) =>
                                    ScaleTransition(
                                  scale: Tween<double>(begin: 0.85, end: 1)
                                      .animate(anim),
                                  child: FadeTransition(
                                    opacity: anim,
                                    child: child,
                                  ),
                                ),
                                child: Text(
                                  '$count',
                                  key: ValueKey(count),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 58,
                                    fontWeight: FontWeight.w900,
                                    height: 1.1,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'اضغط للتسبيح',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.75),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TasbeehInfo extends StatelessWidget {
  const _TasbeehInfo();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<TasbeehCubit, TasbeehState, (int, int)>(
      selector: (state) => (state.count, state.target),
      builder: (context, values) {
        final count = values.$1;
        final target = values.$2;
        final remaining = (target - count).clamp(0, target);
        final progress =
            target > 0 ? (count / target).clamp(0.0, 1.0) : 0.0;

        return Column(
          children: [
            Row(
              children: [
                _buildInfoCard(
                  context,
                  title: 'الهدف',
                  value: '$target',
                  icon: Icons.flag_rounded,
                ),
                const SizedBox(width: 10),
                _buildInfoCard(
                  context,
                  title: 'المتبقي',
                  value: '$remaining',
                  icon: Icons.hourglass_bottom_rounded,
                ),
                const SizedBox(width: 10),
                _buildInfoCard(
                  context,
                  title: 'الإنجاز',
                  value: '${(progress * 100).toInt()}%',
                  icon: Icons.insights_rounded,
                ),
              ],
            ),
            if (remaining == 0) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _gold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _gold.withValues(alpha: 0.5)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.celebration_rounded, color: _gold, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'ما شاء الله! لقد أتممت هدفك',
                      style: TextStyle(
                        color: _gold,
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildInfoCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF172A23) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.06)
                : const Color(0xFFECE7D9),
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: _gold.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: _gold, size: 18),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                color: isDark ? Colors.white : _deepGreen,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: TextStyle(
                color: isDark ? Colors.white54 : _muted,
                fontSize: 11,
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

class _RingPainter extends CustomPainter {
  final double progress;
  final Color track;

  const _RingPainter({required this.progress, required this.track});

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 9.0;
    final center = size.center(Offset.zero);
    final radius = (size.width - stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );

    if (progress <= 0) return;

    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = const SweepGradient(
        colors: [_gold, _lightGold, _gold],
        transform: GradientRotation(-math.pi / 2),
      ).createShader(rect);

    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress || old.track != track;
}