import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../models/order_model.dart';
import '../providers/orders_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/order_widgets.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  static const String _active = 'Active';
  static const String _all = 'All';
  String _filter = _active;

  List<OrderModel> _apply(List<OrderModel> all) {
    switch (_filter) {
      case _active:
        return all.where((o) => OrderStatus.active.contains(o.status)).toList();
      case _all:
        return all;
      default:
        return all.where((o) => o.status == _filter).toList();
    }
  }

  int _count(List<OrderModel> all, String f) => f == _all
      ? all.length
      : f == _active
          ? all.where((o) => OrderStatus.active.contains(o.status)).length
          : all.where((o) => o.status == f).length;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<OrdersProvider>();
    if (p.error != null) return ErrorState(message: p.error!, onRetry: p.retry);
    if (p.loading) return const LoadingView(message: 'Loading orders...');

    final filters = [_active, ...OrderStatus.all, _all];
    final list = _apply(p.orders);

    return Column(
      children: [
        SizedBox(
          height: 46,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: filters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final f = filters[i];
              final selected = f == _filter;
              final color = (f == _active || f == _all) ? AppColors.gold : statusColor(f);
              return GestureDetector(
                onTap: () => setState(() => _filter = f),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? color : AppColors.card,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: selected ? color : AppColors.border),
                  ),
                  child: Text('$f (${_count(p.orders, f)})',
                      style: TextStyle(
                          fontWeight: FontWeight.w800, color: selected ? Colors.black : Colors.white, fontSize: 13)),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: list.isEmpty
              ? EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: _filter == _active ? 'No active orders' : 'No $_filter orders',
                  message: 'New orders appear here automatically, with a sound.')
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: list.length,
                  itemBuilder: (_, i) => OrderCard(key: ValueKey(list[i].id), order: list[i]),
                ),
        ),
      ],
    );
  }
}
