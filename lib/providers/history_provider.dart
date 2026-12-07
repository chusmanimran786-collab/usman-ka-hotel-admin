import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../models/order_model.dart';
import '../utils/format.dart';

/// Older orders, loaded page by page. The date range is applied by Firestore;
/// status filter and search are applied on the orders already loaded.
class HistoryProvider extends ChangeNotifier {
  static const int pageSize = 50;

  bool _active = false;
  bool _loading = false;
  bool _loadingMore = false;
  bool _hasMore = false;
  bool _everLoaded = false;
  String? _error;
  final List<OrderModel> _loaded = [];
  DocumentSnapshot<Map<String, dynamic>>? _last;

  DateTimeRange? range;
  String? statusFilter;
  String query = '';

  bool get loading => _loading;
  bool get loadingMore => _loadingMore;
  bool get hasMore => _hasMore;
  bool get everLoaded => _everLoaded;
  String? get error => _error;
  int get loadedCount => _loaded.length;

  List<OrderModel> get filtered {
    final q = query.trim().toLowerCase();
    return _loaded.where((o) {
      if (statusFilter != null && o.status != statusFilter) return false;
      if (q.isEmpty) return true;
      return o.orderId.toLowerCase().contains(q) ||
          o.customerName.toLowerCase().contains(q) ||
          o.phone.contains(q);
    }).toList();
  }

  void setActive(bool active) {
    if (active == _active) return;
    _active = active;
    if (!active) {
      _loaded.clear();
      _last = null;
      _hasMore = false;
      _everLoaded = false;
      _loading = false;
      _error = null;
      range = null;
      statusFilter = null;
      query = '';
    }
  }

  Query<Map<String, dynamic>> _baseQuery() {
    Query<Map<String, dynamic>> q = FirebaseFirestore.instance
        .collection(Collections.orders)
        .orderBy('createdAt', descending: true);
    final r = range;
    if (r != null) {
      final from = startOfDay(r.start);
      final to = DateTime(r.end.year, r.end.month, r.end.day + 1);
      q = q
          .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
          .where('createdAt', isLessThan: Timestamp.fromDate(to));
    }
    return q;
  }

  Future<void> load() async {
    if (!_active) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final snap = await _baseQuery().limit(pageSize).get();
      _loaded
        ..clear()
        ..addAll(snap.docs.map(OrderModel.fromDoc));
      _last = snap.docs.isEmpty ? null : snap.docs.last;
      _hasMore = snap.docs.length == pageSize;
      _everLoaded = true;
    } catch (e) {
      _error = friendlyError(e);
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (_loadingMore || !_hasMore || _last == null) return;
    _loadingMore = true;
    notifyListeners();
    try {
      final snap = await _baseQuery().startAfterDocument(_last!).limit(pageSize).get();
      _loaded.addAll(snap.docs.map(OrderModel.fromDoc));
      if (snap.docs.isNotEmpty) _last = snap.docs.last;
      _hasMore = snap.docs.length == pageSize;
    } catch (e) {
      _error = friendlyError(e);
    }
    _loadingMore = false;
    notifyListeners();
  }

  void setRange(DateTimeRange? r) {
    range = r;
    load();
  }

  void setStatus(String? s) {
    statusFilter = s;
    notifyListeners();
  }

  void setQuery(String q) {
    query = q;
    notifyListeners();
  }

  void clearFilters() {
    final hadRange = range != null;
    range = null;
    statusFilter = null;
    query = '';
    if (hadRange) {
      load();
    } else {
      notifyListeners();
    }
  }
}
