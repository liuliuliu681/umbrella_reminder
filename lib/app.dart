import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'mock/mock_data.dart';
import 'theme/app_theme.dart';
import 'theme/weather_theme.dart';
import 'theme/weather_theme_controller.dart';
import 'pages/home_page.dart';
import 'pages/settings_page.dart';
import 'pages/permission_page.dart';
import 'pages/test_page.dart';

class UmbrellaApp extends StatelessWidget {
  const UmbrellaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '记得带伞',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: (defaultTargetPlatform == TargetPlatform.windows)
          ? const _TestRoot()
          : const _AppRoot(),
    );
  }
}

/// Windows 桌面测试入口 — 独立 controller
class _TestRoot extends StatefulWidget {
  const _TestRoot();

  @override
  State<_TestRoot> createState() => _TestRootState();
}

class _TestRootState extends State<_TestRoot> {
  final WeatherThemeController _controller = WeatherThemeController();

  @override
  void initState() {
    super.initState();
    _controller.loadFromCache(WeatherData.sunny);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WeatherThemeScope(
      controller: _controller,
      child: const TestPage(),
    );
  }
}

class _AppRoot extends StatefulWidget {
  const _AppRoot();

  @override
  State<_AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<_AppRoot> {
  final WeatherThemeController _controller = WeatherThemeController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WeatherThemeScope(
      controller: _controller,
      child: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = WeatherThemeScope.themeOf(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBg,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        decoration: theme.bgDecoration,
        child: IndexedStack(
          index: _currentIndex,
          children: const [
            HomePage(),
            SettingsPage(),
            PermissionPage(),
          ],
        ),
      ),
      bottomNavigationBar: _buildNavBar(theme),
    );
  }

  Widget _buildNavBar(WeatherTheme theme) {
    return Theme(
      data: Theme.of(context).copyWith(
        navigationBarTheme: theme.navBarTheme,
      ),
      child: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: '首页',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: '设置',
          ),
          NavigationDestination(
            icon: Icon(Icons.shield_outlined),
            selectedIcon: Icon(Icons.shield_rounded),
            label: '权限',
          ),
        ],
      ),
    );
  }
}
