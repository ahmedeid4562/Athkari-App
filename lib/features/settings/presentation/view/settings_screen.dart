import 'package:flutter/material.dart';

import '../../../../core/theme/theme_controller.dart';
import '../../../reminders/presentation/view/reminders_screen.dart';
import 'about_screen.dart';

class SettingsScreen extends StatelessWidget {
  final ThemeController themeController;

  const SettingsScreen({super.key, required this.themeController});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات'), centerTitle: true),
      // ✅ ListenableBuilder: نفس AnimatedBuilder بس اسمه بيوضح الغرض
      body: ListenableBuilder(
        listenable: themeController,
        builder: (context, _) {
          final theme = Theme.of(context);

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
            children: [
              _sectionTitle(theme, 'المظهر', Icons.palette_outlined),
              const SizedBox(height: 12),
              _buildThemeSelector(theme),
              const SizedBox(height: 28),
              _sectionTitle(theme, 'عام', Icons.tune_rounded),
              const SizedBox(height: 12),
              // 🎨 العناصر في كارت واحد بفواصل (زي إعدادات iOS/Android)
              // بدل كل عنصر في كارت لوحده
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
                  color: theme.colorScheme.primary,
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
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // 🎨 اختيار المظهر بقى 3 كروت معاينة صغيرة جنب بعض بدل 3 صفوف طويلة.
  // ✅ وبقى ليه Semantics عشان قارئ الشاشة يقول "محدد" للاختيار الحالي.
  Widget _buildThemeSelector(ThemeData theme) {
    const options = [
      (mode: ThemeMode.system, title: 'تلقائي', icon: Icons.brightness_auto_rounded),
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
              onTap: () => themeController.changeTheme(options[i].mode),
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
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        children: [
          for (var i = 0; i < tiles.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 70,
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

    return Material(
      color: Colors.transparent,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 23),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: theme.textTheme.bodySmall),
        trailing: Icon(
          Icons.chevron_left_rounded,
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final radius = BorderRadius.circular(18);

    // ألوان المعاينة المصغرة
    final (Color top, Color bottom) = switch (mode) {
      ThemeMode.light => (const Color(0xFFF5F7F3), Colors.white),
      ThemeMode.dark => (const Color(0xFF101A17), const Color(0xFF1B2923)),
      ThemeMode.system => (const Color(0xFFF5F7F3), const Color(0xFF101A17)),
    };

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
              border: Border.all(
                color: isSelected
                    ? primary
                    : theme.colorScheme.outline.withValues(alpha: 0.15),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Column(
              children: [
                // معاينة صغيرة للشكل
                Container(
                  height: 52,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: theme.colorScheme.outline.withValues(alpha: 0.2),
                    ),
                  ),
                  child: mode == ThemeMode.system
                      ? Row(
                          children: [
                            Expanded(child: ColoredBox(color: top)),
                            Expanded(child: ColoredBox(color: bottom)),
                          ],
                        )
                      : Column(
                          children: [
                            Expanded(child: ColoredBox(color: top)),
                            Expanded(
                              child: Container(
                                color: bottom,
                                alignment: Alignment.center,
                                child: Container(
                                  width: 28,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF176B55),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isSelected ? Icons.check_circle_rounded : icon,
                      size: 17,
                      color: isSelected
                          ? primary
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.w500,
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