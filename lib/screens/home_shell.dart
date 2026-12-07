import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/order_model.dart';
import '../providers/auth_provider.dart';
import '../providers/orders_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/routes.dart';
import '../widgets/common.dart';
import 'dashboard_screen.dart';
import 'history_screen.dart';
import 'menu_screen.dart';
import 'order_detail_screen.dart';
import 'orders_screen.dart';
import 'reports_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  StreamSubscription<OrderModel>? _newOrderSub;

  static const _titles = ['Dashboard', 'Orders', 'Menu', 'History', 'Sales Report'];

  @override
  void initState() {
    super.initState();
    _newOrderSub = context.read<OrdersProvider>().newOrders.listen(_onNewOrder);
  }

  void _onNewOrder(OrderModel o) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      duration: const Duration(seconds: 10),
      backgroundColor: const Color(0xFF2A2412),
      content: Row(
        children: [
          const Icon(Icons.notifications_active, color: AppColors.gold),
          const SizedBox(width: 10),
          Expanded(
            child: Text('New order ${o.orderId}\n${o.customerName} • ${formatPrice(o.total)}',
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      action: SnackBarAction(
        label: 'VIEW',
        textColor: AppColors.gold,
        onPressed: () {
          if (mounted) Navigator.of(context).push(appRoute(OrderDetailScreen(order: o)));
        },
      ),
    ));
  }

  @override
  void dispose() {
    _newOrderSub?.cancel();
    super.dispose();
  }

  Future<void> _logout() async {
    final ok = await confirmDialog(context,
        title: 'Log out?', message: 'You will need to sign in again to manage orders.', confirmLabel: 'Log out');
    if (ok && mounted) await context.read<AuthProvider>().signOut();
  }

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersProvider>();
    final pending = orders.newCount;

    final pages = <Widget>[
      DashboardScreen(onSeeAllOrders: () => setState(() => _index = 1)),
      const OrdersScreen(),
      const MenuScreen(),
      const HistoryScreen(),
      const ReportsScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          IconButton(
            tooltip: orders.soundEnabled ? 'Mute new-order sound' : 'Unmute new-order sound',
            icon: Icon(orders.soundEnabled ? Icons.volume_up : Icons.volume_off,
                color: orders.soundEnabled ? AppColors.gold : AppColors.muted),
            onPressed: () => context.read<OrdersProvider>().toggleSound(),
          ),
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: KeyedSubtree(key: ValueKey(_index), child: pages[_index]),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          const NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard, color: AppColors.gold),
              label: 'Dashboard'),
          NavigationDestination(
            icon: Badge(
                isLabelVisible: pending > 0,
                label: Text('$pending'),
                backgroundColor: AppColors.gold,
                textColor: Colors.black,
                child: const Icon(Icons.receipt_long_outlined)),
            selectedIcon: Badge(
                isLabelVisible: pending > 0,
                label: Text('$pending'),
                backgroundColor: AppColors.gold,
                textColor: Colors.black,
                child: const Icon(Icons.receipt_long, color: AppColors.gold)),
            label: 'Orders',
          ),
          const NavigationDestination(
              icon: Icon(Icons.restaurant_menu_outlined),
              selectedIcon: Icon(Icons.restaurant_menu, color: AppColors.gold),
              label: 'Menu'),
          const NavigationDestination(
              icon: Icon(Icons.history), selectedIcon: Icon(Icons.history, color: AppColors.gold), label: 'History'),
          const NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart, color: AppColors.gold),
              label: 'Reports'),
        ],
      ),
    );
  }
}
