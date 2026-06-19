import 'package:flutter/material.dart';
import '../theme/weather_theme.dart';
import '../theme/weather_theme_controller.dart';
import '../widgets/settings/settings_list_tile.dart';
import 'about_page.dart';
import 'test_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    final theme = WeatherThemeScope.themeOf(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, top: 8, bottom: 16),
              child: Text(
                '设置',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: theme.textPrimary,
                ),
              ),
            ),

            // ── 桌面组件 ──
            _buildSectionTitle(theme, '桌面组件'),
            const SizedBox(height: 8),
            SettingsListTile(
              icon: Icons.widgets_rounded,
              title: '查看桌面组件',
              subtitle: '不打开 App 也能一眼看到带伞提醒',
              trailing: '',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('请返回桌面查看带伞提醒组件'),
                    duration: const Duration(seconds: 2),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            SettingsListTile(
              icon: Icons.refresh_rounded,
              title: '刷新天气',
              subtitle: '下拉首页或点击此处更新天气数据',
              trailing: '',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('请在首页下拉刷新天气'),
                    duration: const Duration(seconds: 2),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),

            const SizedBox(height: 14),
            SettingsListTile(
              icon: Icons.info_outline_rounded,
              title: '关于',
              subtitle: '版本 1.0.0',
              trailing: '',
              onTap: () {
                final controller = WeatherThemeScope.of(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => WeatherThemeScope(
                      controller: controller,
                      child: const AboutPage(),
                    ),
                  ),
                );
              },
              onLongPress: () {
                final controller = WeatherThemeScope.of(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => WeatherThemeScope(
                      controller: controller,
                      child: const TestPage(),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(WeatherTheme theme, String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: theme.textSecondary,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
