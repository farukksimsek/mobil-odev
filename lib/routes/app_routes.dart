import 'package:flutter/material.dart';

import '../screens/main_shell.dart';
import '../screens/orders/add_order_screen.dart';
import '../screens/orders/order_detail_screen.dart';
import '../screens/reviews/review_detail_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/statistics/statistics_screen.dart';

/// Uygulamadaki bütün sayfa adları tek yerde tutulur.
class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String tables = '/tables';
  static const String orders = '/orders';
  static const String reviews = '/reviews';
  static const String orderDetail = '/order-detail';
  static const String addOrder = '/add-order';
  static const String reviewDetail = '/review-detail';
  static const String statistics = '/statistics';
  static const String settings = '/settings';

  /// Sayfa adına göre ilgili ekranı oluşturur.
  /// Detay ekranlarına veri `arguments` ile aktarılır (sipariş/yorum id'si).
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    Widget page;
    switch (settings.name) {
      case home:
        page = const MainShell(initialIndex: 0);
        break;
      case tables:
        page = const MainShell(initialIndex: 1);
        break;
      case orders:
        page = const MainShell(initialIndex: 2);
        break;
      case reviews:
        page = const MainShell(initialIndex: 3);
        break;
      case orderDetail:
        page = OrderDetailScreen(orderId: settings.arguments as int? ?? 1024);
        break;
      case addOrder:
        page = AddOrderScreen(initialTable: settings.arguments as int?);
        break;
      case reviewDetail:
        page = ReviewDetailScreen(reviewId: settings.arguments as int? ?? 1);
        break;
      case statistics:
        page = const StatisticsScreen();
        break;
      case AppRoutes.settings:
        page = const SettingsScreen();
        break;
      default:
        page = const MainShell(initialIndex: 0);
    }
    return MaterialPageRoute(builder: (_) => page, settings: settings);
  }
}
