import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/format.dart';

class OrderItem {
  final String foodId;
  final String name;
  final String category;
  final int price;
  final int quantity;
  final int lineTotal;

  const OrderItem({
    required this.foodId,
    required this.name,
    required this.category,
    required this.price,
    required this.quantity,
    required this.lineTotal,
  });

  factory OrderItem.fromMap(Map<String, dynamic> m) {
    final price = asInt(m['price']);
    final qty = asInt(m['quantity']);
    return OrderItem(
      foodId: asString(m['foodId']),
      name: asString(m['name']),
      category: asString(m['category']),
      price: price,
      quantity: qty,
      lineTotal: m['lineTotal'] != null ? asInt(m['lineTotal']) : price * qty,
    );
  }
}

/// Mirrors the document the Customer App writes to /orders/{orderId}.
class OrderModel {
  final String id; // Firestore document id (= orderId)
  final String orderId;
  final String customerName;
  final String phone;
  final String orderType; // 'Pickup' | 'Delivery'
  final String address;
  final String notes;
  final List<OrderItem> items;
  final int itemCount;
  final int total;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const OrderModel({
    required this.id,
    required this.orderId,
    required this.customerName,
    required this.phone,
    required this.orderType,
    required this.address,
    required this.notes,
    required this.items,
    required this.itemCount,
    required this.total,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isDelivery => orderType == 'Delivery';
  DateTime get time => createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);

  factory OrderModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    final rawItems = d['items'];
    final items = <OrderItem>[];
    if (rawItems is List) {
      for (final e in rawItems) {
        if (e is Map) items.add(OrderItem.fromMap(Map<String, dynamic>.from(e)));
      }
    }
    final orderId = asString(d['orderId']);
    return OrderModel(
      id: doc.id,
      orderId: orderId.isEmpty ? doc.id : orderId,
      customerName: asString(d['customerName']),
      phone: asString(d['phone']),
      orderType: asString(d['orderType']),
      address: asString(d['address']),
      notes: asString(d['notes']),
      items: items,
      itemCount: d['itemCount'] != null ? asInt(d['itemCount']) : items.fold(0, (s, i) => s + i.quantity),
      total: asInt(d['total']),
      status: asString(d['status']).isEmpty ? 'Pending' : asString(d['status']),
      createdAt: asDate(d['createdAt']),
      updatedAt: asDate(d['updatedAt']),
    );
  }
}
