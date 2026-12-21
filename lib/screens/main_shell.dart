import 'package:flutter/material.dart';

import 'home/home_screen.dart';
import 'orders/orders_screen.dart';
import 'reviews/reviews_screen.dart';
import 'tables/tables_screen.dart';

/// Alt gezinme çubuğunu (NavigationBar) ve 4 ana sekmeyi barındıran iskelet.
///
/// IndexedStack kullanıldığı için sekmeler arasında geçiş yapıldığında
/// her sekmenin durumu (kaydırma konumu, filtreler vb.) korunur.
class MainShell extends StatefulWidget {
  final int initialIndex;

  const MainShell({super.key, this.initialIndex = 0});

  /// Alt ekranlardan (ör. paneldeki "Tümünü gör") sekme değiştirmek için.
  static void switchTab(BuildContext context, int index) {
    context.findAncestorStateOfType<_MainShellState>()?.select(index);
  }

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _index = widget.initialIndex;

  static const _pages = <Widget>[
    HomeScreen(),
    TablesScreen(),
    OrdersScreen(),
    ReviewsScreen(),
  ];

  void select(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: select,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Panel',
          ),
          NavigationDestination(
            icon: Icon(Icons.table_restaurant_outlined),
            selectedIcon: Icon(Icons.table_restaurant_rounded),
            label: 'Masalar',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'Siparişler',
          ),
          NavigationDestination(
            icon: Icon(Icons.reviews_outlined),
            selectedIcon: Icon(Icons.reviews_rounded),
            label: 'Yorumlar',
          ),
        ],
      ),
    );
  }
}
