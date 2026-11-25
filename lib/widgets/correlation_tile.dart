import 'package:material_ui/material_ui.dart';

import '../models/mood_stats.dart';

/// Displays how a tag correlates with higher or lower mood averages.
class CorrelationTile extends StatelessWidget {
  const CorrelationTile({
    super.key,
    required this.correlation,
  });

  final TagCorrelation correlation;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final delta = correlation.delta;
    final sign = delta >= 0 ? '+' : '';
    final deltaColor = correlation.isPositive
        ? const Color(0xFF3E8E7E)
        : correlation.isNegative
        ? const Color(0xFFD65A5A)
        : colors.onSurfaceVariant;

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: '${correlation.tag} mood difference $sign${delta.toStringAsFixed(2)}',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    correlation.tag,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'With tag: ${correlation.withTagAverage.toStringAsFixed(2)} (${correlation.withTagCount}d)  •  '
                    'Without: ${correlation.withoutTagAverage.toStringAsFixed(2)} (${correlation.withoutTagCount}d)',
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: deltaColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$sign${delta.toStringAsFixed(2)}',
                style: textTheme.labelMedium?.copyWith(
                  color: deltaColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
