import 'package:flutter/material.dart';

/// Harici paket kullanmadan Container'larla çizilen basit çubuk grafik.
/// (Aşama 4'te `fl_chart` paketiyle daha gelişmiş grafikler eklenebilir.)
class SimpleBarChart extends StatelessWidget {
  final List<int> values;
  final List<String> labels;
  final Color color;
  final double height;
  final String Function(int value)? valueLabel;

  const SimpleBarChart({
    super.key,
    required this.values,
    required this.labels,
    required this.color,
    this.height = 160,
    this.valueLabel,
  });

  @override
  Widget build(BuildContext context) {
    final maxValue = values.isEmpty ? 1 : values.reduce((a, b) => a > b ? a : b);
    final small = Theme.of(context).textTheme.labelSmall;
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(values.length, (i) {
          final ratio = maxValue == 0 ? 0.0 : values[i] / maxValue;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    valueLabel?.call(values[i]) ?? '${values[i]}',
                    style: small,
                  ),
                  const SizedBox(height: 4),
                  Flexible(
                    child: FractionallySizedBox(
                      heightFactor: ratio.clamp(0.04, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.35 + 0.65 * ratio),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(labels[i], style: small),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
