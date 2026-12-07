import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../providers/auth_provider.dart';
import '../providers/orders_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/order_widgets.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback onSeeAllOrders;
  const DashboardScreen({super.key, required this.onSeeAllOrders});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<OrdersProvider>();
    final auth = context.read<AuthProvider>();

    if (p.error != null) return ErrorState(message: p.error!, onRetry: p.retry);
    if (p.loading) return const LoadingView(message: 'Loading orders...');

    final today = p.ordersToday;
    final delivered = today.where((o) => o.status == OrderStatus.delivered).toList();
    final salesToday = delivered.fold<int>(0, (s, o) => s + o.total);
    final recent = p.orders.take(8).toList();
    final name = auth.adminName;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Text(name == null || name.isEmpty ? 'Welcome back' : 'Welcome, $name',
            style: const TextStyle(fontSize: 14, color: AppColors.muted)),
        const SizedBox(height: 2),
        Text(formatDate(DateTime.now()), style: const TextStyle(fontSize: 13, color: AppColors.muted)),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              colors: [Color(0xFF3A2D08), Color(0xFF1A1405)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: AppColors.gold.withAlpha(120)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Today's Sales", style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(formatPrice(salesToday),
                          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: AppColors.gold)),
                    ),
                    const SizedBox(height: 4),
                    const Text('Delivered orders only', style: TextStyle(color: AppColors.muted, fontSize: 12)),
                  ],
                ),
              ),
              const Icon(Icons.payments_outlined, size: 44, color: AppColors.gold),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.25,
          children: [
            StatCard(icon: Icons.receipt_long, label: 'Total orders today', value: '${today.length}'),
            StatCard(
                icon: Icons.notifications_active,
                label: 'New orders',
                value: '${p.newCount}',
                color: statusColor(OrderStatus.pending),
                highlight: p.newCount > 0),
            StatCard(
                icon: Icons.soup_kitchen_outlined,
                label: 'Preparing',
                value: '${p.preparingCount}',
                color: statusColor(OrderStatus.preparing)),
            StatCard(
                icon: Icons.check_circle_outline,
                label: 'Completed today',
                value: '${delivered.length}',
                color: statusColor(OrderStatus.delivered)),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            const Expanded(
                child: Text('Recent Orders', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
            TextButton(onPressed: onSeeAllOrders, child: const Text('See all')),
          ],
        ),
        const SizedBox(height: 6),
        if (recent.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: EmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'No orders yet',
                message: 'New customer orders will appear here instantly.'),
          )
        else
          for (final o in recent) OrderCard(order: o, showActions: false),
      ],
    );
  }
}
