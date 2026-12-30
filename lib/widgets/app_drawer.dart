import 'package:flutter/material.dart';

import '../data/static_data.dart';
import '../routes/app_routes.dart';
import '../screens/main_shell.dart';
import '../theme/app_theme.dart';

/// Yan menü: alt menüdeki sekmelere ve alt menüde olmayan ekranlara
/// (İstatistikler, Ayarlar) geçiş sağlar.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    void goTab(int index) {
      Navigator.pop(context); // menüyü kapat
      MainShell.switchTab(context, index);
    }

    void goPage(String route) {
      Navigator.pop(context);
      Navigator.pushNamed(context, route);
    }

    return NavigationDrawer(
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.brand,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image(
                image: AssetImage('assets/images/logo.png'),
                width: 44,
                height: 44,
              ),
              SizedBox(height: 8),
              Text(
                'RESTFOOD',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                StaticData.restaurantName,
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        ListTile(
          leading: const Icon(Icons.dashboard_rounded),
          title: const Text('Panel'),
          onTap: () => goTab(0),
        ),
        ListTile(
          leading: const Icon(Icons.table_restaurant_rounded),
          title: const Text('Masalar / Doluluk'),
          onTap: () => goTab(1),
        ),
        ListTile(
          leading: const Icon(Icons.receipt_long_rounded),
          title: const Text('Siparişler'),
          onTap: () => goTab(2),
        ),
        ListTile(
          leading: const Icon(Icons.reviews_rounded),
          title: const Text('Yorumlar'),
          onTap: () => goTab(3),
        ),
        const Divider(indent: 16, endIndent: 16),
        ListTile(
          leading: const Icon(Icons.bar_chart_rounded),
          title: const Text('İstatistikler'),
          onTap: () => goPage(AppRoutes.statistics),
        ),
        ListTile(
          leading: const Icon(Icons.settings_rounded),
          title: const Text('Ayarlar'),
          onTap: () => goPage(AppRoutes.settings),
        ),
      ],
    );
  }
}
