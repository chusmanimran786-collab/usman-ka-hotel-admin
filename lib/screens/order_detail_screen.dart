import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../models/order_model.dart';
import '../providers/orders_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/order_widgets.dart';

class OrderDetailScreen extends StatelessWidget {
  final OrderModel order;
  const OrderDetailScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    // Use the live copy when this order is in the live window, so the status
    // updates on screen. Older orders (from History) are read-only.
    final live = context.select<OrdersProvider, OrderModel?>((p) => p.byId(order.id));
    final o = live ?? order;
    final canAct = live != null && OrderStatus.next(o.status) != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Order Details')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: statusColor(o.status).withAlpha(140)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('ORDER ID', style: TextStyle(fontSize: 11, color: AppColors.muted, letterSpacing: 1.2)),
                      const SizedBox(height: 4),
                      Text(o.orderId,
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: AppColors.gold)),
                      const SizedBox(height: 6),
                      Text(o.createdAt == null ? 'Time pending...' : formatDateTime(o.time),
                          style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    StatusChip(o.status),
                    IconButton(
                      tooltip: 'Copy order ID',
                      icon: const Icon(Icons.copy, size: 20, color: AppColors.muted),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: o.orderId));
                        showMessage(context, 'Order ID copied');
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _section('Customer', [
            _row(Icons.person_outline, 'Name', o.customerName),
            _row(Icons.phone_outlined, 'Phone', o.phone, onCopy: () {
              Clipboard.setData(ClipboardData(text: o.phone));
              showMessage(context, 'Phone number copied');
            }),
            _row(o.isDelivery ? Icons.delivery_dining_outlined : Icons.storefront_outlined, 'Order type', o.orderType),
            if (o.isDelivery) _row(Icons.location_on_outlined, 'Address', o.address),
            if (o.notes.isNotEmpty) _row(Icons.edit_note, 'Notes', o.notes),
          ]),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(18)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Items (${o.itemCount})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                if (o.items.isEmpty) const Text('No items found in this order.', style: TextStyle(color: AppColors.muted)),
                for (final i in o.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 34,
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          decoration: BoxDecoration(
                              color: AppColors.gold.withAlpha(30), borderRadius: BorderRadius.circular(8)),
                          child: Text('${i.quantity}×',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w900)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(i.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                              Text('${formatPrice(i.price)} each',
                                  style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                            ],
                          ),
                        ),
                        Text(formatPrice(i.lineTotal), style: const TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                const Divider(color: AppColors.border, height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                    Text(formatPrice(o.total),
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.gold)),
                  ],
                ),
              ],
            ),
          ),
          if (o.updatedAt != null) ...[
            const SizedBox(height: 10),
            Text('Last updated ${formatDateTime(o.updatedAt!)}',
                textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          ],
          if (canAct) ...[
            const SizedBox(height: 18),
            OrderActions(order: o),
          ] else if (live == null && OrderStatus.active.contains(o.status)) ...[
            const SizedBox(height: 14),
            const Text('This order is older than the live window. Open it from the Orders tab to update it.',
                textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, fontSize: 12)),
          ],
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> children) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(18)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      );

  Widget _row(IconData icon, String label, String value, {VoidCallback? onCopy}) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 19, color: AppColors.gold),
            const SizedBox(width: 10),
            SizedBox(width: 78, child: Text(label, style: const TextStyle(color: AppColors.muted))),
            Expanded(child: Text(value.isEmpty ? '-' : value, style: const TextStyle(fontWeight: FontWeight.w600, height: 1.3))),
            if (onCopy != null)
              InkWell(onTap: onCopy, child: const Padding(padding: EdgeInsets.all(2), child: Icon(Icons.copy, size: 17, color: AppColors.muted))),
          ],
        ),
      );
}
