import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/theme_controller.dart';
import '../../../reminders/presentation/view/reminders_screen.dart';
import 'about_screen.dart';

const Color _gold = Color(0xFFD6B76C);
const Color _lightGreen = Color(0xFF247A60);
const Color _brandGreen = Color(0xFF176B55);

class SettingsScreen extends StatelessWidget {
  final ThemeController themeController;

  const SettingsScreen({super.key, required this.themeController});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'الإعدادات',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0,
      ),
      // ListenableBuilder: نفس AnimatedBuilder بس اسمه بيوضح الغرض
      body: ListenableBuilder(
        listenable: themeController,
        builder: (context, _) {
          final theme = Theme.of(context);

          return ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
            children: [
              _sectionTitle(theme, 'المظهر', Icons.palette_outlined),
              const SizedBox(height: 14),
              _buildThemeSelector(theme),
              const SizedBox(height: 30),
              _sectionTitle(theme, 'عام', Icons.tune_rounded),
              const SizedBox(height: 14),
              // العناصر في كارت واحد بفواصل (زي إعدادات iOS/Android)
              _buildGroup(theme, [
                _buildTile(
                  context,
                  icon: Icons.notifications_active_rounded,
                  color: const Color(0xFFC49A45),
                  title: 'تذكيرات الأذكار',
                  subtitle: 'تحديد مواعيد أذكار الصباح والمساء',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RemindersScreen()),
                  ),
                ),
                _buildTile(
                  context,
                  icon: Icons.info_outline_rounded,
                  color: _brandGreen,
                  title: 'حول أذكاري',
                  subtitle: 'معلومات عن التطبيق ومصادر المحتوى',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AboutScreen()),
                  ),
                ),
              ]),
            ],
          );
        },
      ),
    );
  }

  Widget _sectionTitle(ThemeData theme, String title, IconData icon) {
    return Row(
      children: [
        Container(
          width: 5,
          height: 24,
          decoration: BoxDecoration(
            color: _gold,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(width: 10),
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  // اختيار المظهر: 3 كروت معاينة جنب بعض، ولها Semantics
  // عشان قارئ الشاشة يقول "محدد" للاختيار الحالي.
  Widget _buildThemeSelector(ThemeData theme) {
    const options = [
      (
        mode: ThemeMode.system,
        title: 'تلقائي',
        icon: Icons.brightness_auto_rounded,
      ),
      (mode: ThemeMode.light, title: 'فاتح', icon: Icons.light_mode_rounded),
      (mode: ThemeMode.dark, title: 'داكن', icon: Icons.dark_mode_rounded),
    ];

    return Row(
      children: [
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: _ThemeOptionCard(
              title: options[i].title,
              icon: options[i].icon,
              mode: options[i].mode,
              isSelected: themeController.themeMode == options[i].mode,
              onTap: () {
                HapticFeedback.selectionClick();
                themeController.changeTheme(options[i].mode);
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildGroup(ThemeData theme, List<Widget> tiles) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.14),
        ),
      ),
      child: Column(
        children: [
          for (var i = 0; i < tiles.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 72,
                color: theme.colorScheme.outline.withValues(alpha: 0.12),
              ),
            tiles[i],
          ],
        ],
      ),
    );
  }

  Widget _buildTile(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Material(
      color: Colors.transparent,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [color, color.withValues(alpha: 0.75)],
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 23),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(subtitle, style: theme.textTheme.bodySmall),
        ),
        trailing: Icon(
          isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _ThemeOptionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final ThemeMode mode;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeOptionCard({
    required this.title,
    required this.icon,
    required this.mode,
    required this.isSelected,
    required this.onTap,
  });

  /// شاشة مصغرة: شريط علوي أخضر + كارت، بألوان الوضع المطلوب.
  Widget _miniScreen({required Color background, required Color card}) {
    return ColoredBox(
      color: background,
      child: Padding(
        padding: const EdgeInsets.all(7),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 20,
              height: 6,
              decoration: BoxDecoration(
                color: _brandGreen,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: card,
                  borderRadius: BorderRadius.circular(6),
                ),
                alignment: AlignmentDirectional.centerStart,
                padding: const EdgeInsetsDirectional.only(start: 5),
                child: Container(
                  width: 12,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _gold,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _preview() {
    const lightBg = Color(0xFFF5F7F3);
    const lightCard = Colors.white;
    const darkBg = Color(0xFF101A17);
    const darkCard = Color(0xFF1B2923);

    return switch (mode) {
      ThemeMode.light => _miniScreen(background: lightBg, card: lightCard),
      ThemeMode.dark => _miniScreen(background: darkBg, card: darkCard),
      ThemeMode.system => Row(
        children: [
          Expanded(child: _miniScreen(background: lightBg, card: lightCard)),
          Expanded(child: _miniScreen(background: darkBg, card: darkCard)),
        ],
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final radius = BorderRadius.circular(20);

    return Semantics(
      selected: isSelected,
      button: true,
      label: 'الوضع $title',
      child: Material(
        color: theme.cardColor,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: radius,
              color: isSelected ? primary.withValues(alpha: 0.07) : null,
              border: Border.all(
                color: isSelected
                    ? primary
                    : theme.colorScheme.outline.withValues(alpha: 0.16),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Column(
              children: [
                Stack(
                  children: [
                    Container(
                      height: 68,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(
                          color: theme.colorScheme.outline.withValues(
                            alpha: 0.2,
                          ),
                        ),
                      ),
                      child: _preview(),
                    ),
                    if (isSelected)
                      PositionedDirectional(
                        top: 5,
                        end: 5,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            size: 12,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      size: 17,
                      color: isSelected
                          ? primary
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: isSelected
                            ? FontWeight.w800
                            : FontWeight.w500,
                        color: isSelected ? primary : null,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}