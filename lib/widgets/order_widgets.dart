import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../models/order_model.dart';
import '../providers/orders_provider.dart';
import '../screens/order_detail_screen.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/routes.dart';
import 'common.dart';

/// Accept / Reject / next-step buttons for one order.
class OrderActions extends StatelessWidget {
  final OrderModel order;
  const OrderActions({super.key, required this.order});

  String _label(String next) {
    switch (next) {
      case OrderStatus.accepted:
        return 'Accept';
      case OrderStatus.preparing:
        return 'Start Preparing';
      case OrderStatus.ready:
        return 'Mark Ready';
      case OrderStatus.delivered:
        return order.isDelivery ? 'Mark Delivered' : 'Mark Handed Over';
      default:
        return next;
    }
  }

  Future<void> _change(BuildContext context, String newStatus) async {
    final provider = context.read<OrdersProvider>();
    final err = await provider.updateStatus(order, newStatus);
    if (!context.mounted) return;
    if (err != null) {
      showMessage(context, err, error: true);
    } else {
      showMessage(context, 'Order ${order.orderId} → $newStatus');
    }
  }

  Future<void> _reject(BuildContext context) async {
    final ok = await confirmDialog(context,
        title: 'Reject this order?',
        message: 'Order ${order.orderId} from ${order.customerName} will be marked Rejected. This cannot be undone.',
        confirmLabel: 'Reject',
        danger: true);
    if (ok && context.mounted) await _change(context, OrderStatus.rejected);
  }

  @override
  Widget build(BuildContext context) {
    final next = OrderStatus.next(order.status);
    if (next == null) return const SizedBox.shrink();
    final busy = context.select<OrdersProvider, bool>((p) => p.isUpdating(order.id));
    final canReject = OrderStatus.canReject(order.status);

    return Row(
      children: [
        if (canReject) ...[
          Expanded(
            child: OutlinedButton(
              onPressed: busy ? null : () => _reject(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: BorderSide(color: AppColors.error.withAlpha(140)),
                minimumSize: const Size.fromHeight(46),
              ),
              child: const Text('Reject'),
            ),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: busy ? null : () => _change(context, next),
            style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
            child: busy
                ? const SizedBox(
                    height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.black))
                : Text(_label(next)),
          ),
        ),
      ],
    );
  }
}

class OrderCard extends StatelessWidget {
  final OrderModel order;
  final bool showActions;
  const OrderCard({super.key, required this.order, this.showActions = true});

  @override
  Widget build(BuildContext context) {
    final summary = order.items.map((i) => '${i.quantity}× ${i.name}').join(', ');
    final hasActions = showActions && OrderStatus.next(order.status) != null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => Navigator.of(context).push(appRoute(OrderDetailScreen(order: order))),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: order.status == OrderStatus.pending ? AppColors.gold.withAlpha(130) : AppColors.border,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(order.orderId,
                          style: const TextStyle(
                              color: AppColors.gold, fontWeight: FontWeight.w800, fontSize: 14, letterSpacing: 0.3)),
                    ),
                    StatusChip(order.status),
                  ],
                ),
                const SizedBox(height: 4),
                Text(order.createdAt == null ? 'Time pending...' : formatDateTime(order.time),
                    style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.person_outline, size: 18, color: AppColors.muted),
                    const SizedBox(width: 6),
                    Expanded(
                        child: Text(order.customerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700))),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.phone_outlined, size: 18, color: AppColors.muted),
                    const SizedBox(width: 6),
                    Text(order.phone, style: const TextStyle(color: Colors.white70)),
                  ],
                ),
                const SizedBox(height: 10),
                Text(summary,
                    maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, height: 1.3)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: AppColors.black, borderRadius: BorderRadius.circular(10)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(order.isDelivery ? Icons.delivery_dining_outlined : Icons.storefront_outlined,
                              size: 16, color: AppColors.gold),
                          const SizedBox(width: 6),
                          Text(order.orderType, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(formatPrice(order.total),
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: AppColors.gold)),
                  ],
                ),
                if (hasActions) ...[
                  const SizedBox(height: 12),
                  OrderActions(order: order),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
