import 'package:flutter/material.dart';
import 'weather_theme.dart';
import '../mock/mock_data.dart';
import '../models/weather_model.dart';
import '../models/rain_forecast_result.dart';

/// 全局天气主题控制器
class WeatherThemeController extends ChangeNotifier {
  WeatherState _state = WeatherState.rainy;
  WeatherData _weatherData = WeatherData.loading;
  bool _autoMode = true;

  WeatherState get state => _state;
  WeatherTheme get theme => WeatherTheme(_state);
  bool get isRainy => _state == WeatherState.rainy;
  WeatherData get weatherData => _weatherData;
  bool get autoMode => _autoMode;

  /// 从真实天气 API 更新
  void updateFromApi({
    required RainForecastResult forecast,
    required WeatherModel current,
  }) {
    _weatherData = WeatherData.fromApi(forecast: forecast, current: current);
    if (!_autoMode) return;
    _state = forecast.weatherState;
    notifyListeners();
  }

  /// 从缓存加载（秒开用）
  void loadFromCache(WeatherData cached) {
    _weatherData = cached;
    if (!_autoMode) return;
    _state = cached.state;
    notifyListeners();
  }

  /// 设置为加载中
  void setLoading() {
    _weatherData = WeatherData.loading;
    notifyListeners();
  }

  /// 设置为错误
  void setError() {
    _weatherData = WeatherData.error;
    notifyListeners();
  }

  /// 手动切换主题（调试用，会退出自动模式）
  void toggle() {
    _autoMode = false;
    _state = _state == WeatherState.rainy
        ? WeatherState.sunny
        : WeatherState.rainy;
    notifyListeners();
  }

  /// 恢复自动模式
  void resumeAutoMode() {
    _autoMode = true;
    notifyListeners();
  }
}

/// 通过 InheritedNotifier 将 WeatherThemeController 暴露给整个 widget 树
class WeatherThemeScope extends InheritedNotifier<WeatherThemeController> {
  const WeatherThemeScope({
    super.key,
    required WeatherThemeController controller,
    required super.child,
  }) : super(notifier: controller);

  static WeatherThemeController of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<WeatherThemeScope>();
    assert(scope != null, 'WeatherThemeScope 未在 widget 树中找到');
    return scope!.notifier!;
  }

  static WeatherTheme themeOf(BuildContext context) => of(context).theme;
}
