import 'package:flutter/material.dart';
import '../main.dart';
import '../mock/mock_data.dart';
import '../theme/weather_theme_controller.dart';
import '../services/widget_service.dart' hide debugPrint;
import '../logic/rain_analyzer.dart';
import '../widgets/home/main_umbrella_card.dart';
import '../widgets/home/weather_status_bar.dart';
import '../theme/weather_theme.dart';
import '../widgets/home/bottom_action_buttons.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final RainAnalyzer _rainAnalyzer = RainAnalyzer();
  final WidgetService _widgetService = WidgetService(settingsStorage);
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startup();
    });
  }

  /// ═══ 启动流程：秒开缓存 → 按新鲜度决定刷新策略 ═══
  Future<void> _startup() async {
    final controller = WeatherThemeScope.of(context);

    // ── Step 1: 秒开天气缓存 ──
    final hasCache = settingsStorage.hasWeatherCache;
    if (hasCache) {
      debugPrint('[Cache] Weather cache hit — ${settingsStorage.cachedWeatherCity}');
      _widgetService.syncAndUpdate();
      controller.loadFromCache(WeatherData(
        state: settingsStorage.cachedWeatherState == 'sunny' ||
                settingsStorage.cachedWeatherState == 'cloudy' ||
                settingsStorage.cachedWeatherState == 'overcast'
            ? WeatherState.sunny
            : WeatherState.rainy,
        intensity: RainIntensity.light,
        displayState: _parseDisplayState(settingsStorage.cachedWeatherState),
        tip: settingsStorage.cachedWeatherHeadline,
        subtitle: settingsStorage.cachedWeatherSubtitle,
        timeUntil: settingsStorage.cachedWeatherTimeUntil,
        duration: settingsStorage.cachedWeatherDuration,
        city: settingsStorage.cachedWeatherCity,
        temperature: settingsStorage.cachedWeatherTemp,
        rainProbability: settingsStorage.cachedWeatherProb,
      ));
    } else {
      debugPrint('[Cache] No weather cache');
    }

    // ── Step 2: 无缓存 → 完整加载（首次启动） ──
    if (!hasCache) {
      debugPrint('[Weather] No cache, full refresh with loading');
      setState(() => _loading = true);
      await _doRefreshWeather();
      if (!locationService.isLocationFresh) {
        debugPrint('[GPS] No location cache, initial locate');
        final changed = await _silentRelocate();
        if (changed && mounted) await _doRefreshWeather();
      }
      if (mounted) setState(() => _loading = false);
      return;
    }

    // ── Step 3: 有缓存 → 按新鲜度处理 ──
    final cacheFresh = settingsStorage.isWeatherCacheFresh;

    if (!cacheFresh) {
      debugPrint('[Weather] Cache expired, background refresh');
      _backgroundRefresh();
    } else {
      debugPrint('[Weather] Cache fresh, using cached weather');
    }

    if (!locationService.isLocationFresh) {
      if (cacheFresh) {
        debugPrint('[GPS] Skipped (weather cache still fresh)');
      } else {
        debugPrint('[GPS] Location cache expired, background relocate');
        _backgroundRelocate();
      }
    } else {
      debugPrint('[Cache] Location cache hit — ${locationService.cachedCity}');
      debugPrint('[GPS] Skipped (within 1h)');
    }
  }

  WeatherDisplayState _parseDisplayState(String s) => switch (s) {
        'sunny' => WeatherDisplayState.sunny,
        'cloudy' => WeatherDisplayState.cloudy,
        'overcast' => WeatherDisplayState.overcast,
        'lightRain' => WeatherDisplayState.lightRain,
        'moderateRain' => WeatherDisplayState.moderateRain,
        'heavyRain' => WeatherDisplayState.heavyRain,
        _ => WeatherDisplayState.sunny,
      };

  /// ═══ 核心：从 API 获取天气并保存缓存 ═══
  Future<void> _doRefreshWeather() async {
    final controller = WeatherThemeScope.of(context);
    final (lat, lon, city) = locationService.getWeatherLocation();
    debugPrint('[Weather] API request — $city ($lat, $lon)');

    final bundle = await weatherService.fetchWeatherData(
      lat: lat,
      lon: lon,
      cityName: city,
    );

    if (!mounted) return;

    if (bundle != null) {
      debugPrint('[Weather] API success — ${bundle.current.cityName}');
      final forecast = _rainAnalyzer.analyze(bundle.hourly);
      controller.updateFromApi(forecast: forecast, current: bundle.current);
      await settingsStorage.saveWeatherCache(
        city: bundle.current.cityName,
        temp: '${bundle.current.temperature}°',
        displayState: forecast.displayState.name,
        probability: forecast.probability,
        timeUntil: forecast.timeUntil,
        duration: forecast.duration,
        headline: forecast.headline,
        subtitle: forecast.subtitle,
      );
      _widgetService.syncAndUpdate();
    } else {
      debugPrint('[Weather] API returned null');
      if (controller.weatherData == WeatherData.loading) {
        controller.setError();
      }
    }
  }

  /// ═══ 刷新天气（供下拉刷新 / 手动重定位调用） ═══
  Future<void> _refreshWeather() async {
    await _doRefreshWeather();
  }

  /// ═══ 后台静默刷新天气（不显示 loading） ═══
  void _backgroundRefresh() {
    _doRefreshWeather();
  }

  /// ═══ 后台静默重定位 + 城市变化时刷新天气 ═══
  Future<void> _backgroundRelocate() async {
    final changed = await _silentRelocate();
    if (!mounted) return;
    if (changed) {
      debugPrint('[GPS] City changed, refreshing weather');
      await _doRefreshWeather();
    }
  }

  /// ═══ 后台静默定位（定位有效期外才执行） ═══
  Future<bool> _silentRelocate() async {
    if (locationService.isLocationFresh) return false;

    final oldCity = locationService.cachedCity;
    await locationService.locateAndCache();
    return locationService.cachedCity != oldCity;
  }

  /// ═══ 手动重新定位 ═══
  Future<void> _relocate() async {
    setState(() => _loading = true);
    final ok = await locationService.locateAndCache();
    if (ok) {
      await _refreshWeather();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('已定位到 ${locationService.cachedCity}'),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('定位失败，使用上次位置'),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
    setState(() => _loading = false);
  }

  Future<void> _addWidget() async {
    // 尝试系统一键添加（部分桌面支持）
    _widgetService.requestPinWidget();

    if (!mounted) return;
    final theme = WeatherThemeScope.themeOf(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.widgets_outlined, size: 32, color: theme.accent),
            const SizedBox(height: 12),
            Text(
              '添加桌面组件',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: theme.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            _guideStep(theme, Icons.touch_app_rounded, '长按桌面空白处'),
            const SizedBox(height: 8),
            _guideStep(theme, Icons.widgets_rounded, '选择「桌面挂件」/「服务卡片」/「小部件」'),
            const SizedBox(height: 8),
            _guideStep(theme, Icons.search_rounded, '找到「记得带伞」并添加'),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                style: FilledButton.styleFrom(
                  backgroundColor: theme.accent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text('知道了', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _guideStep(WeatherTheme theme, IconData icon, String text) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: theme.accent.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: theme.accent),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 14, color: theme.textPrimary),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = WeatherThemeScope.of(context);
    final theme = controller.theme;
    final data = controller.weatherData;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          await _refreshWeather();
        },
        color: theme.highlight,
        backgroundColor: theme.cardBg,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    _buildModeChip(controller, theme),
                    if (_loading) ...[
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.5,
                          color: theme.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: MainUmbrellaCard(data: data),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: WeatherStatusBar(data: data),
              ),
              const SizedBox(height: 32),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: BottomActionButtons(
                  onRelocate: _relocate,
                  onAddWidget: _addWidget,
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeChip(WeatherThemeController controller, WeatherTheme theme) {
    return GestureDetector(
      onTap: () {
        if (controller.autoMode) {
          controller.toggle();
        } else {
          controller.resumeAutoMode();
          _refreshWeather();
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: theme.isRainy
              ? theme.accent.withValues(alpha: 0.2)
              : const Color(0x20AABBCC),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              controller.isRainy
                  ? Icons.water_drop_rounded
                  : Icons.wb_sunny_rounded,
              size: 16,
              color: controller.isRainy
                  ? theme.highlight
                  : const Color(0xFFFFB74D),
            ),
            const SizedBox(width: 6),
            Text(
              controller.isRainy ? '雨天' : '晴天',
              style: TextStyle(
                fontSize: 12,
                color: controller.isRainy
                    ? theme.highlight
                    : theme.textSecondary,
              ),
            ),
            if (controller.autoMode) ...[
              const SizedBox(width: 4),
              Text(
                '自动',
                style: TextStyle(
                  fontSize: 10,
                  color: theme.textSecondary.withValues(alpha: 0.6),
                ),
              ),
            ],
            const SizedBox(width: 4),
            Icon(
              controller.autoMode
                  ? Icons.refresh_rounded
                  : Icons.swap_horiz_rounded,
              size: 14,
              color: theme.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
