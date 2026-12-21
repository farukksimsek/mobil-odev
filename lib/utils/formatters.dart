import 'package:flutter/material.dart';

import '../models/order.dart';
import '../models/restaurant_table.dart';
import '../theme/app_theme.dart';

/// Ekranlarda tekrar eden biçimlendirme işlemleri.
class Fmt {
  Fmt._();

  static String price(double value) {
    final whole = value.round().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      if (i > 0 && (whole.length - i) % 3 == 0) buffer.write('.');
      buffer.write(whole[i]);
    }
    return '$buffer ₺';
  }

  static String percent(double rate) => '%${(rate * 100).round()}';

  static String timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'şimdi';
    if (diff.inMinutes < 60) return '${diff.inMinutes} dk önce';
    if (diff.inHours < 24) return '${diff.inHours} sa önce';
    return '${diff.inDays} gün önce';
  }

  static String clock(DateTime date) =>
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}

/// Model durumlarını renklere eşler.
class StatusColors {
  StatusColors._();

  static Color order(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return AppTheme.warning;
      case OrderStatus.preparing:
        return AppTheme.info;
      case OrderStatus.served:
        return AppTheme.brand;
      case OrderStatus.paid:
        return AppTheme.success;
      case OrderStatus.cancelled:
        return AppTheme.danger;
    }
  }

  static Color table(TableStatus status) {
    switch (status) {
      case TableStatus.empty:
        return AppTheme.success;
      case TableStatus.occupied:
        return AppTheme.danger;
      case TableStatus.reserved:
        return AppTheme.warning;
    }
  }

  static Color occupancy(double rate) {
    if (rate >= 0.85) return AppTheme.danger;
    if (rate >= 0.6) return AppTheme.warning;
    return AppTheme.success;
  }
}
