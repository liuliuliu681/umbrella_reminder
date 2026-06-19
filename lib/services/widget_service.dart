import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../storage/settings_storage.dart';

/// Widget 数据同步服务
/// 通过 MethodChannel 将天气缓存写入 SharedPreferences → Android Widget 读取渲染
class WidgetService {
  static const _channel = MethodChannel('umbrella/widget');

  final SettingsStorage _storage;

  WidgetService(this._storage);

  Future<void> _save(String key, String value) async {
    try {
      debugPrint('[Widget] save $key=$value');
      await _channel.invokeMethod('saveWidgetData', {
        'key': key,
        'value': value,
      });
    } catch (e) {
      debugPrint('[Widget] save skipped (channel unavailable): $e');
    }
  }

  /// 从本地缓存同步数据到 Widget
  Future<void> syncFromCache() async {
    debugPrint('[Widget] syncFromCache hasCache=${_storage.hasWeatherCache}');
    if (_storage.hasWeatherCache) {
      await _save('wx_city', _storage.cachedWeatherCity);
      await _save('wx_temp', _storage.cachedWeatherTemp);
      await _save('wx_tip', _storage.cachedWeatherHeadline);
      await _save('wx_time', _storage.cachedWeatherTimeUntil);
      await _save('wx_state_name', _stateLabel(_storage.cachedWeatherState));
      await _save(
          'is_rainy',
          (_storage.cachedWeatherState == 'lightRain' ||
                  _storage.cachedWeatherState == 'moderateRain' ||
                  _storage.cachedWeatherState == 'heavyRain')
              .toString());
    }
    // 保存坐标供 Widget 后台自主获取天气
    if (_storage.lastLat != 0 || _storage.lastLon != 0) {
      await _save('wx_lat', _storage.lastLat.toString());
      await _save('wx_lon', _storage.lastLon.toString());
    }
  }

  /// 同步数据并触发 Widget 刷新
  Future<void> syncAndUpdate() async {
    await syncFromCache();
    try {
      debugPrint('[Widget] updateWidget broadcast');
      await _channel.invokeMethod('updateWidget');
    } catch (e) {
      debugPrint('[Widget] updateWidget skipped (channel unavailable): $e');
    }
  }

  /// 请求系统弹出"添加到桌面"对话框
  /// 返回 "pinned" / "not_supported" / "error"
  Future<String> requestPinWidget() async {
    try {
      final result = await _channel.invokeMethod('requestPinWidget');
      return result as String? ?? 'error';
    } catch (_) {
      return 'error';
    }
  }

  /// WeatherDisplayState → 中文
  String _stateLabel(String state) => switch (state) {
        'sunny' => '晴天',
        'cloudy' => '多云',
        'overcast' => '阴天',
        'lightRain' => '小雨',
        'moderateRain' => '中雨',
        'heavyRain' => '大雨',
        _ => '--',
      };
}
