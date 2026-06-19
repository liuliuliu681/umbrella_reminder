import 'package:flutter/material.dart';
import '../../theme/weather_theme_controller.dart';

class BottomActionButtons extends StatelessWidget {
  final VoidCallback? onRelocate;
  final VoidCallback? onAddWidget;

  const BottomActionButtons({super.key, this.onRelocate, this.onAddWidget});

  @override
  Widget build(BuildContext context) {
    final theme = WeatherThemeScope.themeOf(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onRelocate,
              icon: const Icon(Icons.my_location_rounded, size: 18),
              label: const Text('重新定位'),
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.outlineFg,
                side: BorderSide(color: theme.outlineBorder, width: 1),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                textStyle: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton.icon(
              onPressed: onAddWidget,
              icon: const Icon(Icons.widgets_outlined, size: 18),
              label: const Text('添加桌面组件'),
              style: FilledButton.styleFrom(
                backgroundColor: theme.accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                textStyle: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
