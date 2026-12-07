import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../core/constants.dart';
import '../models/order_model.dart';
import '../services/notification_service.dart';
import '../utils/format.dart';

class PeriodStats {
  final int sales; // Delivered orders only
  final int delivered;
  final int orders;
  const PeriodStats(this.sales, this.delivered, this.orders);
}

/// Live orders from the start of the month (or the last 7 days, whichever is
/// earlier). Drives Dashboard, Orders and Reports.
class OrdersProvider extends ChangeNotifier {
  final NotificationService _notifications;
  OrdersProvider(this._notifications);

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;
  final StreamController<OrderModel> _newOrders = StreamController<OrderModel>.broadcast();

  bool _active = false;
  bool _loading = true;
  String? _error;
  bool _baseline = false;
  List<OrderModel> _orders = [];
  final Set<String> _updating = {};
  bool soundEnabled = true;
  late DateTime windowStart;

  Stream<OrderModel> get newOrders => _newOrders.stream;
  bool get loading => _loading;
  String? get error => _error;
  List<OrderModel> get orders => _orders;
  bool isUpdating(String id) => _updating.contains(id);

  /// Called by the provider wiring whenever login state changes.
  void setActive(bool active) {
    if (active == _active) return;
    _active = active;
    if (active) {
      _listen();
    } else {
      _sub?.cancel();
      _sub = null;
      _orders = [];
      _loading = true;
      _error = null;
      _baseline = false;
    }
  }

  void retry() {
    if (!_active) return;
    _listen();
    notifyListeners();
  }

  void _listen() {
    _sub?.cancel();
    _loading = true;
    _error = null;
    _baseline = false;
    final now = DateTime.now();
    final today = startOfDay(now);
    final monthStart = DateTime(now.year, now.month, 1);
    final weekStart = today.subtract(const Duration(days: 6));
    windowStart = monthStart.isBefore(weekStart) ? monthStart : weekStart;

    final query = FirebaseFirestore.instance
        .collection(Collections.orders)
        .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(windowStart))
        .orderBy('createdAt', descending: true);

    _sub = query.snapshots().listen((snap) {
      _orders = snap.docs.map(OrderModel.fromDoc).toList();
      if (_baseline) {
        for (final c in snap.docChanges) {
          if (c.type == DocumentChangeType.added && !c.doc.metadata.hasPendingWrites) {
            final o = OrderModel.fromDoc(c.doc);
            if (o.status == OrderStatus.pending) {
              _newOrders.add(o);
              if (soundEnabled) _notifications.playNewOrder();
            }
          }
        }
      }
      // The first snapshot from the SERVER is the baseline (no alerts for it).
      if (!snap.metadata.isFromCache) _baseline = true;
      _loading = false;
      _error = null;
      notifyListeners();
    }, onError: (Object e) {
      _loading = false;
      _error = friendlyError(e);
      notifyListeners();
    });
  }

  void toggleSound() {
    soundEnabled = !soundEnabled;
    notifyListeners();
  }

  OrderModel? byId(String id) {
    for (final o in _orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  /// Moves an order to [newStatus]. Returns null on success or an error text.
  Future<String?> updateStatus(OrderModel order, String newStatus) async {
    if (_updating.contains(order.id)) return null;
    _updating.add(order.id);
    notifyListeners();
    try {
      await FirebaseFirestore.instance
          .collection(Collections.orders)
          .doc(order.id)
          .update({'status': newStatus, 'updatedAt': FieldValue.serverTimestamp()}).timeout(const Duration(seconds: 15));
      return null;
    } on TimeoutException {
      return 'No connection. The change was not confirmed - please check your internet.';
    } catch (e) {
      return friendlyError(e);
    } finally {
      _updating.remove(order.id);
      notifyListeners();
    }
  }

  // ---- numbers for Dashboard / Reports --------------------------------

  Iterable<OrderModel> since(DateTime from) => _orders.where((o) => o.createdAt != null && !o.createdAt!.isBefore(from));

  List<OrderModel> get ordersToday => since(startOfDay(DateTime.now())).toList();
  int get newCount => _orders.where((o) => o.status == OrderStatus.pending).length;
  int get preparingCount => _orders.where((o) => o.status == OrderStatus.preparing).length;
  int count(String status) => _orders.where((o) => o.status == status).length;

  PeriodStats statsSince(DateTime from) {
    var sales = 0, delivered = 0, total = 0;
    for (final o in since(from)) {
      total++;
      if (o.status == OrderStatus.delivered) {
        delivered++;
        sales += o.total;
      }
    }
    return PeriodStats(sales, delivered, total);
  }

  /// Delivered sales for one calendar day.
  int salesOnDay(DateTime day) {
    final d0 = startOfDay(day);
    final d1 = DateTime(d0.year, d0.month, d0.day + 1);
    var sum = 0;
    for (final o in _orders) {
      final t = o.createdAt;
      if (t != null && o.status == OrderStatus.delivered && !t.isBefore(d0) && t.isBefore(d1)) sum += o.total;
    }
    return sum;
  }

  @override
  void dispose() {
    _sub?.cancel();
    _newOrders.close();
    super.dispose();
  }
}
