import 'package:flutter/material.dart';
import '../../theme/weather_theme.dart';
import '../../theme/weather_theme_controller.dart';
import '../../mock/mock_data.dart';

class WeatherStatusBar extends StatelessWidget {
  final WeatherData data;

  const WeatherStatusBar({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = WeatherThemeScope.themeOf(context);
    final ds = data.displayState;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: BoxDecoration(
        color: theme.isRainy
            ? const Color(0x59052559)
            : const Color(0xB3FFFFFF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.cardBorder, width: 0.8),
      ),
      child: Row(
        children: [
          _StateIcon(theme: theme, displayState: ds),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ds.headline,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: theme.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${data.timeUntil} · ${data.duration}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: theme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: theme.isRainy
                  ? const Color(0x2E5483B3)
                  : const Color(0x12FFB74D),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              data.rainProbability,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: theme.highlight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StateIcon extends StatelessWidget {
  final WeatherTheme theme;
  final WeatherDisplayState displayState;

  const _StateIcon({required this.theme, required this.displayState});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.iconBg,
        boxShadow: [
          BoxShadow(
            color: theme.mainIconGlow,
            blurRadius: 14,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Icon(
        _iconFor(displayState),
        size: 22,
        color: theme.highlight,
      ),
    );
  }

  IconData _iconFor(WeatherDisplayState ds) => switch (ds) {
        WeatherDisplayState.sunny => Icons.wb_sunny_rounded,
        WeatherDisplayState.cloudy => Icons.cloud_rounded,
        WeatherDisplayState.overcast => Icons.wb_cloudy_rounded,
        WeatherDisplayState.lightRain => Icons.grain_rounded,
        WeatherDisplayState.moderateRain => Icons.water_drop_rounded,
        WeatherDisplayState.heavyRain => Icons.thunderstorm_rounded,
      };
}
