import 'package:flutter/material.dart';

import '../utils/formatters.dart';

/// Restoranın anlık doluluk oranını dairesel gösterge ile gösterir.
class OccupancyGauge extends StatelessWidget {
  final double rate; // 0.0 - 1.0
  final double size;

  const OccupancyGauge({super.key, required this.rate, this.size = 120});

  @override
  Widget build(BuildContext context) {
    final color = StatusColors.occupancy(rate);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: rate.clamp(0.0, 1.0),
            strokeWidth: 12,
            strokeCap: StrokeCap.round,
            color: color,
            backgroundColor: color.withValues(alpha: 0.15),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  Fmt.percent(rate),
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800, color: color),
                ),
                Text('Doluluk', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
