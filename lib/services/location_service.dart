import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import '../storage/settings_storage.dart';

class LocationService {
  static const _channel = MethodChannel('umbrella/location');
  final SettingsStorage _storage;

  LocationService(this._storage);

  // ═══ 缓存读取 ═══

  (double, double)? get cachedLocation {
    final lat = _storage.lastLat;
    final lon = _storage.lastLon;
    if (lat == 0 && lon == 0) return null;
    return (lat, lon);
  }

  String get cachedCity => _storage.lastCity;
  bool get hasCache => cachedLocation != null;
  bool get isLocationFresh => _storage.isLocationFresh;

  /// 获取天气用的坐标（优先缓存 → 默认上海）
  (double lat, double lon, String city) getWeatherLocation() {
    final cached = cachedLocation;
    if (cached != null) return (cached.$1, cached.$2, cachedCity);
    return (31.23, 121.47, '上海市');
  }

  // ═══ 定位核心：快速路径优先 ═══

  /// 获取位置（快速路径优先：lastKnown → GPS，失败返回 null）
  Future<Position?> _getPosition() async {
    // 权限检查
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      final p = await Geolocator.requestPermission();
      if (p == LocationPermission.denied) return null;
    }
    if (permission == LocationPermission.deniedForever) return null;

    if (!await Geolocator.isLocationServiceEnabled()) return null;

    // 快速路径：系统缓存位置（毫秒级）
    try {
      final last = await Geolocator.getLastKnownPosition();
      if (last != null) {
        debugPrint('[GPS] Last known position: ${last.latitude}, ${last.longitude}');
        return last;
      }
    } catch (_) {}

    // 慢速路径：GPS 冷启动（给足时间）
    debugPrint('[GPS] No cached position, requesting current location...');
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low, // 低精度够用
          timeLimit: Duration(seconds: 30),
        ),
      );
    } catch (e) {
      debugPrint('[GPS] GPS 失败: $e');
      return null;
    }
  }

  /// 逆地理 → 城市名
  Future<String> _cityFromCoords(double lat, double lon) async {
    try {
      final result = await _channel.invokeMethod<String>('reverseGeocode', {
        'lat': lat,
        'lon': lon,
      });
      if (result != null && result.isNotEmpty) return result;
    } catch (e) {
      debugPrint('[Location] 逆地理失败: $e');
    }
    return _storage.lastCity.isNotEmpty && _storage.lastCity != '上海市'
        ? _storage.lastCity
        : '${lat.toStringAsFixed(2)}, ${lon.toStringAsFixed(2)}';
  }

  /// 定位 + 逆地理 + 缓存（仅当需要时调用）
  Future<bool> locateAndCache() async {
    debugPrint('[GPS] locateAndCache start');
    final position = await _getPosition();
    if (position == null) {
      debugPrint('[GPS] locateAndCache failed — no position');
      return false;
    }

    final city = await _cityFromCoords(position.latitude, position.longitude);

    _storage.lastLat = position.latitude;
    _storage.lastLon = position.longitude;
    _storage.lastCity = city;
    _storage.locationTimestamp = DateTime.now().millisecondsSinceEpoch;

    debugPrint('[GPS] locateAndCache success — $city');
    return true;
  }
}
