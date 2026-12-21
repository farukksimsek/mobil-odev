import 'package:flutter/material.dart';

import '../models/restaurant_table.dart';
import '../utils/formatters.dart';

/// Masalar ekranındaki ızgara (GridView) hücresi.
class TableTile extends StatelessWidget {
  final RestaurantTable table;
  final VoidCallback? onTap;

  const TableTile({super.key, required this.table, this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = StatusColors.table(table.status);
    return Material(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: color.withValues(alpha: 0.6), width: 1.5),
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.table_restaurant_rounded, color: color, size: 28),
              const SizedBox(height: 4),
              Text(
                'Masa ${table.number}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(
                table.status == TableStatus.occupied
                    ? '${table.guestCount}/${table.capacity} kişi'
                    : '${table.capacity} kişilik',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 2),
              Text(
                table.status.label,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
