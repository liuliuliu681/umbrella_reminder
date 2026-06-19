import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'app.dart';
import 'services/notification_service.dart';
import 'services/weather_service.dart';
import 'services/location_service.dart';
import 'storage/settings_storage.dart';

final WeatherService weatherService = WeatherService();
late SettingsStorage settingsStorage;
late LocationService locationService;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (defaultTargetPlatform == TargetPlatform.windows) {
    settingsStorage = await SettingsStorage.init();
    runApp(const UmbrellaApp());
    return;
  }

  await notificationService.init();
  settingsStorage = await SettingsStorage.init();
  locationService = LocationService(settingsStorage);
  runApp(const UmbrellaApp());
}
