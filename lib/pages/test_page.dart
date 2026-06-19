import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../main.dart';
import '../mock/mock_data.dart';
import '../services/notification_service.dart' hide debugPrint;
import '../services/widget_service.dart';
import '../theme/weather_theme.dart';
import '../theme/weather_theme_controller.dart';

/// Windows 桌面测试页面 — 不调 API / GPS，纯 mock 数据快速验证 UI 和通知
class TestPage extends StatefulWidget {
  const TestPage({super.key});

  @override
  State<TestPage> createState() => _TestPageState();
}

class _TestPageState extends State<TestPage> {
  WeatherThemeController get _controller =>
      WeatherThemeScope.of(context);
  final WidgetService _widgetService = WidgetService(settingsStorage);

  static const _city = '郑州市';
  static const _temp = '26°';

  @override
  Widget build(BuildContext context) {
    final theme = _controller.theme;

    return Scaffold(
      backgroundColor: theme.scaffoldBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('测试面板',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: theme.textPrimary)),
                  ),
                  Text('当前: ${_controller.weatherData.city} · ${_controller.weatherData.displayState.headline}',
                      style: TextStyle(fontSize: 12, color: theme.textSecondary)),
                ],
              ),
              const SizedBox(height: 24),

              _section(theme, '天气切换'),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                _btn(theme, '晴天', () => _setWeather(_sunny)),
                _btn(theme, '多云', () => _setWeather(_cloudy)),
                _btn(theme, '阴天', () => _setWeather(_overcast)),
                _btn(theme, '小雨', () => _setWeather(_lightRain)),
                _btn(theme, '中雨', () => _setWeather(_moderateRain)),
                _btn(theme, '大雨', () => _setWeather(_heavyRain)),
              ]),
              const SizedBox(height: 24),

              _section(theme, '城市切换'),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                _btn(theme, '北京', () => _setCity('北京市')),
                _btn(theme, '上海', () => _setCity('上海市')),
                _btn(theme, '郑州', () => _setCity('郑州市')),
              ]),
              const SizedBox(height: 24),

              _section(theme, '温度'),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                _btn(theme, '18°', () => _setTemp('18°')),
                _btn(theme, '26°', () => _setTemp('26°')),
                _btn(theme, '35°', () => _setTemp('35°')),
              ]),
              const SizedBox(height: 24),

              _section(theme, '模拟时间'),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                _btn(theme, '上午 8:00', () => _setTime('8小时后有雨', '预计持续 1 小时')),
                _btn(theme, '中午 12:00', () => _setTime('2小时后有雨', '预计持续 3 小时')),
                _btn(theme, '晚上 21:00', () => _setTime('1小时后开始', '预计持续 2 小时')),
              ]),
              const SizedBox(height: 24),

              _section(theme, '通知测试'),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                _btn(theme, '☔ 带伞提醒', () => _notify('☔ 记得带伞', '约2小时后可能降雨，建议携带雨具')),
                _btn(theme, '🌧 临近下雨', () => _notify('🌧 即将下雨', '未来2小时可能降雨')),
                _btn(theme, '⛈ 暴雨提醒', () => _notify('⛈ 暴雨预警', '未来1小时有强降雨，出门一定带伞')),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  void _setWeather(WeatherData data) {
    if (!_controller.autoMode) _controller.resumeAutoMode();
    final d = data.copyWith(
      city: _controller.weatherData.city,
      temperature: _controller.weatherData.temperature,
    );
    _controller.loadFromCache(d);
    // 写入持久化存储 → Widget 同步才能读到
    settingsStorage.saveWeatherCache(
      city: d.city,
      temp: d.temperature,
      displayState: d.displayState.name,
      probability: d.rainProbability,
      timeUntil: d.timeUntil,
      duration: d.duration,
      headline: d.tip,
      subtitle: d.subtitle,
    );
    _widgetService.syncAndUpdate();
  }

  void _setCity(String city) {
    final d = _controller.weatherData;
    _controller.loadFromCache(d.copyWith(city: city));
  }

  void _setTemp(String temp) {
    final d = _controller.weatherData;
    _controller.loadFromCache(d.copyWith(temperature: temp));
  }

  void _setTime(String timeUntil, String duration) {
    final d = _controller.weatherData;
    _controller.loadFromCache(d.copyWith(
      timeUntil: timeUntil,
      duration: duration,
      subtitle: '$timeUntil · $duration',
    ));
  }

  void _notify(String title, String body) {
    if (defaultTargetPlatform == TargetPlatform.windows) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$title — $body'),
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      notificationService.showSimple(title: title, body: body);
    }
  }

  Widget _section(WeatherTheme theme, String title) {
    return Text(title,
        style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: theme.textSecondary,
            letterSpacing: 0.8));
  }

  Widget _btn(WeatherTheme theme, String label, VoidCallback onTap) {
    return SizedBox(
      height: 36,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.cardBg,
          foregroundColor: theme.textPrimary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: theme.cardBorder),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        ),
        child: Text(label),
      ),
    );
  }

  // ── Mock 天气数据 ──
  static const _sunny = WeatherData(
    state: WeatherState.sunny,
    intensity: RainIntensity.light,
    displayState: WeatherDisplayState.sunny,
    tip: '天气晴朗',
    subtitle: '全天无降雨，安心出门',
    timeUntil: '全天',
    duration: '无降雨',
    city: _city,
    temperature: _temp,
    rainProbability: '低',
  );

  static const _cloudy = WeatherData(
    state: WeatherState.sunny,
    intensity: RainIntensity.light,
    displayState: WeatherDisplayState.cloudy,
    tip: '多云',
    subtitle: '全天无降雨',
    timeUntil: '全天',
    duration: '无降雨',
    city: _city,
    temperature: _temp,
    rainProbability: '低',
  );

  static const _overcast = WeatherData(
    state: WeatherState.sunny,
    intensity: RainIntensity.light,
    displayState: WeatherDisplayState.overcast,
    tip: '阴天',
    subtitle: '暂无需带伞',
    timeUntil: '全天',
    duration: '无降雨',
    city: _city,
    temperature: _temp,
    rainProbability: '20%',
  );

  static const _lightRain = WeatherData(
    state: WeatherState.rainy,
    intensity: RainIntensity.light,
    displayState: WeatherDisplayState.lightRain,
    tip: '记得带伞',
    subtitle: '1小时后开始 · 预计持续 1 小时',
    timeUntil: '1小时后开始',
    duration: '预计持续 1 小时',
    city: _city,
    temperature: _temp,
    rainProbability: '60%',
  );

  static const _moderateRain = WeatherData(
    state: WeatherState.rainy,
    intensity: RainIntensity.moderate,
    displayState: WeatherDisplayState.moderateRain,
    tip: '今天记得带伞',
    subtitle: '2小时后开始 · 预计持续 3 小时',
    timeUntil: '2小时后开始',
    duration: '预计持续 3 小时',
    city: _city,
    temperature: _temp,
    rainProbability: '80%',
  );

  static const _heavyRain = WeatherData(
    state: WeatherState.rainy,
    intensity: RainIntensity.heavy,
    displayState: WeatherDisplayState.heavyRain,
    tip: '出门一定带伞',
    subtitle: '1小时后开始 · 预计持续 4 小时',
    timeUntil: '1小时后开始',
    duration: '预计持续 4 小时',
    city: _city,
    temperature: _temp,
    rainProbability: '95%',
  );
}

extension _WeatherDataCopy on WeatherData {
  WeatherData copyWith({
    WeatherState? state,
    RainIntensity? intensity,
    WeatherDisplayState? displayState,
    String? tip,
    String? subtitle,
    String? timeUntil,
    String? duration,
    String? city,
    String? temperature,
    String? rainProbability,
  }) {
    return WeatherData(
      state: state ?? this.state,
      intensity: intensity ?? this.intensity,
      displayState: displayState ?? this.displayState,
      tip: tip ?? this.tip,
      subtitle: subtitle ?? this.subtitle,
      timeUntil: timeUntil ?? this.timeUntil,
      duration: duration ?? this.duration,
      city: city ?? this.city,
      temperature: temperature ?? this.temperature,
      rainProbability: rainProbability ?? this.rainProbability,
    );
  }
}
