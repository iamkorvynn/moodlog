import 'package:material_ui/material_ui.dart';

import '../models/mood_level.dart';
import '../theme/app_theme.dart';

/// Circular emoji-free mood face avatar with a soft tinted halo matching the Stitch design.
class MoodFaceAvatar extends StatelessWidget {
  const MoodFaceAvatar({
    super.key,
    required this.level,
    this.size = 38,
    this.showHalo = true,
    this.selected = true,
  });

  final MoodLevel level;
  final double size;
  final bool showHalo;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final moodColor = level.colorFor(brightness);
    final haloPadding = showHalo ? (size * 0.14).clamp(3.0, 7.0) : 0.0;
    final innerSize = size - (haloPadding * 2);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: size,
      height: size,
      padding: EdgeInsets.all(haloPadding),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: showHalo
            ? moodColor.withValues(
                alpha: selected ? (isDark ? 0.28 : 0.2) : (isDark ? 0.16 : 0.12),
              )
            : Colors.transparent,
      ),
      child: Container(
        width: innerSize,
        height: innerSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? moodColor : moodColor.withValues(alpha: 0.8),
        ),
        alignment: Alignment.center,
        child: Icon(
          level.icon,
          size: innerSize * 0.82,
          color: isDark ? AppTheme.darkEspresso : AppTheme.warmCream,
        ),
      ),
    );
  }
}
