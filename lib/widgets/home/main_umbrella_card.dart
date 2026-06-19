import 'package:flutter/material.dart';
import '../../theme/weather_theme.dart';
import '../../theme/weather_theme_controller.dart';
import '../../mock/mock_data.dart';

class MainUmbrellaCard extends StatelessWidget {
  final WeatherData data;

  const MainUmbrellaCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = WeatherThemeScope.themeOf(context);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: theme.mainCardGradient,
        borderRadius: BorderRadius.circular(32),
        boxShadow: theme.mainCardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          if (theme.isRainy) const _RainDropsDecoration(),
          if (!theme.isRainy) const _SunRaysDecoration(),

          Padding(
            padding: const EdgeInsets.fromLTRB(28, 40, 28, 36),
            child: Column(
              children: [
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              data.tip,
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
                                height: 1.2,
                                color: theme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              data.subtitle,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                height: 1.4,
                                color: theme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      _LargeIcon(theme: theme, displayState: data.displayState),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    _InfoChip(icon: Icons.location_on_outlined, text: data.city),
                    const SizedBox(width: 10),
                    _InfoChip(icon: Icons.device_thermostat_outlined, text: data.temperature),
                    const SizedBox(width: 10),
                    _InfoChip(icon: Icons.water_drop_outlined, text: data.rainProbability),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LargeIcon extends StatelessWidget {
  final WeatherTheme theme;
  final WeatherDisplayState displayState;
  const _LargeIcon({required this.theme, required this.displayState});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.mainIconBg,
        border: Border.all(color: theme.mainIconBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: theme.mainIconGlow,
            blurRadius: 40,
            spreadRadius: 8,
          ),
        ],
      ),
      child: Icon(
        _iconFor(displayState),
        size: 60,
        color: theme.mainIconColor,
      ),
    );
  }

  IconData _iconFor(WeatherDisplayState ds) => switch (ds) {
        WeatherDisplayState.sunny => Icons.wb_sunny_rounded,
        WeatherDisplayState.cloudy => Icons.cloud_rounded,
        WeatherDisplayState.overcast => Icons.wb_cloudy_rounded,
        WeatherDisplayState.lightRain => Icons.beach_access_rounded,
        WeatherDisplayState.moderateRain => Icons.beach_access_rounded,
        WeatherDisplayState.heavyRain => Icons.beach_access_rounded,
      };
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = WeatherThemeScope.themeOf(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: theme.chipBg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: theme.textSecondary),
            const SizedBox(height: 4),
            Text(
              text,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: theme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 雨滴装饰 (不变) ──
class _RainDropsDecoration extends StatelessWidget {
  const _RainDropsDecoration();
  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: CustomPaint(painter: _RainDropsPainter()),
      ),
    );
  }
}

class _RainDropsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final drops = [
      (x: 0.55, y: 0.15, r: 3.0, o: 0.10),
      (x: 0.68, y: 0.28, r: 2.0, o: 0.14),
      (x: 0.82, y: 0.12, r: 4.0, o: 0.08),
      (x: 0.72, y: 0.42, r: 3.5, o: 0.12),
      (x: 0.88, y: 0.35, r: 2.5, o: 0.16),
      (x: 0.60, y: 0.55, r: 3.0, o: 0.09),
      (x: 0.78, y: 0.62, r: 4.0, o: 0.11),
      (x: 0.90, y: 0.55, r: 2.0, o: 0.15),
      (x: 0.65, y: 0.72, r: 3.5, o: 0.10),
      (x: 0.85, y: 0.78, r: 3.0, o: 0.13),
      (x: 0.50, y: 0.82, r: 2.5, o: 0.08),
      (x: 0.92, y: 0.88, r: 2.0, o: 0.11),
    ];

    final base = const Color(0x30C1E8FF);
    for (final d in drops) {
      final paint = Paint()
        ..color = base.withValues(alpha: d.o * 1.2)
        ..style = PaintingStyle.fill;
      final cx = size.width * d.x;
      final cy = size.height * d.y;
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(0.52);
      canvas.drawOval(
        Rect.fromCenter(
            center: Offset.zero, width: d.r * 3.6, height: d.r * 2),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── 晴天光晕 (不变) ──
class _SunRaysDecoration extends StatelessWidget {
  const _SunRaysDecoration();
  @override
  Widget build(BuildContext context) {
    return const Positioned(
      right: -30,
      top: -30,
      child: SizedBox(
        width: 160,
        height: 160,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                Color(0x15FFB74D),
                Color(0x08FFB74D),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
