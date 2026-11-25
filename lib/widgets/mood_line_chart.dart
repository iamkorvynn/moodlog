import 'package:material_ui/material_ui.dart';

import '../models/mood_level.dart';
import '../models/mood_stats.dart';
import '../utils/date_utils.dart';

/// Draws a clean 1-5 mood line chart across a trailing daily series.
class MoodLineChart extends StatelessWidget {
  const MoodLineChart({
    super.key,
    required this.points,
    this.height = 180,
  });

  final List<DailyMoodPoint> points;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final textTheme = Theme.of(context).textTheme;
    final loggedPoints = points.where((p) => p.hasEntry).toList();

    if (loggedPoints.isEmpty) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text(
            'Check in on at least one day in this window to plot your trend.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    final startLabel = MoodDateUtils.shortDateLabel(points.first.date);
    final midLabel = MoodDateUtils.shortDateLabel(
      points[points.length ~/ 2].date,
    );
    final endLabel = MoodDateUtils.shortDateLabel(points.last.date);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: height,
          child: CustomPaint(
            painter: _MoodChartPainter(
              points: points,
              lineColor: colors.primary,
              gridColor: colors.outlineVariant.withValues(alpha: 0.45),
              labelColor: colors.onSurfaceVariant,
              brightness: brightness,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                startLabel,
                style: textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              if (points.length > 4)
                Text(
                  midLabel,
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              Text(
                endLabel,
                style: textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MoodChartPainter extends CustomPainter {
  const _MoodChartPainter({
    required this.points,
    required this.lineColor,
    required this.gridColor,
    required this.labelColor,
    required this.brightness,
  });

  final List<DailyMoodPoint> points;
  final Color lineColor;
  final Color gridColor;
  final Color labelColor;
  final Brightness brightness;

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 24.0;
    const rightPad = 10.0;
    const topPad = 10.0;
    const bottomPad = 10.0;

    final chartWidth = (size.width - leftPad - rightPad).clamp(1.0, size.width);
    final chartHeight = (size.height - topPad - bottomPad).clamp(
      1.0,
      size.height,
    );

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    for (var score = 1; score <= 5; score++) {
      final y = topPad + ((5 - score) / 4) * chartHeight;
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(size.width - rightPad, y),
        gridPaint,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: '$score',
          style: TextStyle(color: labelColor, fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(2, y - tp.height / 2));
    }

    if (points.isEmpty) return;

    final coords = <({Offset offset, int mood})>[];
    final count = points.length;
    for (var i = 0; i < count; i++) {
      final point = points[i];
      if (point.mood == null) continue;
      final x = count == 1
          ? leftPad + chartWidth / 2
          : leftPad + (i / (count - 1)) * chartWidth;
      final y = topPad + ((5 - point.mood!) / 4) * chartHeight;
      coords.add((offset: Offset(x, y), mood: point.mood!));
    }

    if (coords.length >= 2) {
      final linePath = Path()
        ..moveTo(coords.first.offset.dx, coords.first.offset.dy);
      for (var i = 1; i < coords.length; i++) {
        linePath.lineTo(coords[i].offset.dx, coords[i].offset.dy);
      }

      final areaPath = Path.from(linePath)
        ..lineTo(coords.last.offset.dx, topPad + chartHeight)
        ..lineTo(coords.first.offset.dx, topPad + chartHeight)
        ..close();

      final areaPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            lineColor.withValues(alpha: 0.25),
            lineColor.withValues(alpha: 0.02),
          ],
        ).createShader(Rect.fromLTWH(leftPad, topPad, chartWidth, chartHeight));
      canvas.drawPath(areaPath, areaPaint);

      final linePaint = Paint()
        ..color = lineColor
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      canvas.drawPath(linePath, linePaint);
    }

    for (final item in coords) {
      final dotColor = MoodLevel.fromScore(item.mood).colorFor(brightness);
      canvas.drawCircle(
        item.offset,
        5.5,
        Paint()..color = dotColor,
      );
      canvas.drawCircle(
        item.offset,
        2.3,
        Paint()..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MoodChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.brightness != brightness;
  }
}
