import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../core/constants.dart';
import '../data/starter_menu.dart';
import '../models/menu_item_model.dart';
import '../utils/format.dart';

class MenuProvider extends ChangeNotifier {
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _itemsSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _catsSub;

  bool _active = false;
  bool _itemsLoaded = false;
  bool _catsLoaded = false;
  String? _error;
  List<MenuItemModel> _items = [];
  List<CategoryModel> _categories = [];

  bool get loading => !(_itemsLoaded && _catsLoaded) && _error == null;
  String? get error => _error;
  List<MenuItemModel> get items => _items;
  List<CategoryModel> get categories => _categories;

  CollectionReference<Map<String, dynamic>> get _itemsRef =>
      FirebaseFirestore.instance.collection(Collections.menuItems);
  CollectionReference<Map<String, dynamic>> get _catsRef =>
      FirebaseFirestore.instance.collection(Collections.categories);

  void setActive(bool active) {
    if (active == _active) return;
    _active = active;
    if (active) {
      _listen();
    } else {
      _itemsSub?.cancel();
      _catsSub?.cancel();
      _items = [];
      _categories = [];
      _itemsLoaded = false;
      _catsLoaded = false;
      _error = null;
    }
  }

  void retry() {
    if (!_active) return;
    _listen();
    notifyListeners();
  }

  void _listen() {
    _itemsSub?.cancel();
    _catsSub?.cancel();
    _itemsLoaded = false;
    _catsLoaded = false;
    _error = null;

    _itemsSub = _itemsRef.snapshots().listen((snap) {
      _items = snap.docs.map(MenuItemModel.fromDoc).toList()..sort(_compareItems);
      _itemsLoaded = true;
      notifyListeners();
    }, onError: _onError);

    _catsSub = _catsRef.snapshots().listen((snap) {
      _categories = snap.docs.map(CategoryModel.fromDoc).toList()
        ..sort((a, b) {
          final c = a.sortOrder.compareTo(b.sortOrder);
          return c != 0 ? c : a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });
      _catsLoaded = true;
      notifyListeners();
    }, onError: _onError);
  }

  int _compareItems(MenuItemModel a, MenuItemModel b) {
    final c = a.sortOrder.compareTo(b.sortOrder);
    return c != 0 ? c : a.name.toLowerCase().compareTo(b.name.toLowerCase());
  }

  void _onError(Object e) {
    _error = friendlyError(e);
    notifyListeners();
  }

  int _nextItemOrder() => _items.isEmpty ? 1 : _items.map((i) => i.sortOrder).reduce((a, b) => a > b ? a : b) + 1;
  int _nextCategoryOrder() =>
      _categories.isEmpty ? 1 : _categories.map((c) => c.sortOrder).reduce((a, b) => a > b ? a : b) + 1;

  /// Returns null on success, otherwise an error message.
  Future<String?> saveItem(MenuItemModel item, {required bool isNew}) async {
    try {
      if (isNew) {
        final ref = _itemsRef.doc();
        await ref.set({
          ...item.toMap(),
          'sortOrder': _nextItemOrder(),
          'createdAt': FieldValue.serverTimestamp(),
        }).timeout(const Duration(seconds: 15));
      } else {
        await _itemsRef.doc(item.id).update(item.toMap()).timeout(const Duration(seconds: 15));
      }
      return null;
    } on TimeoutException {
      return 'No connection. Please check your internet and try again.';
    } catch (e) {
      return friendlyError(e);
    }
  }

  Future<String?> setAvailability(MenuItemModel item, bool available) async {
    try {
      await _itemsRef
          .doc(item.id)
          .update({'isAvailable': available, 'updatedAt': FieldValue.serverTimestamp()}).timeout(const Duration(seconds: 15));
      return null;
    } on TimeoutException {
      return 'No connection. Please check your internet and try again.';
    } catch (e) {
      return friendlyError(e);
    }
  }

  Future<String?> deleteItem(MenuItemModel item) async {
    try {
      await _itemsRef.doc(item.id).delete().timeout(const Duration(seconds: 15));
      return null;
    } on TimeoutException {
      return 'No connection. Please check your internet and try again.';
    } catch (e) {
      return friendlyError(e);
    }
  }

  Future<String?> addCategory(String name) async {
    final clean = name.trim();
    if (clean.isEmpty) return 'Please enter a category name.';
    if (_categories.any((c) => c.name.toLowerCase() == clean.toLowerCase())) {
      return 'That category already exists.';
    }
    try {
      await _catsRef.doc().set({
        'name': clean,
        'sortOrder': _nextCategoryOrder(),
        'createdAt': FieldValue.serverTimestamp(),
      }).timeout(const Duration(seconds: 15));
      return null;
    } on TimeoutException {
      return 'No connection. Please check your internet and try again.';
    } catch (e) {
      return friendlyError(e);
    }
  }

  Future<String?> deleteCategory(CategoryModel cat) async {
    if (_items.any((i) => i.category == cat.name)) {
      return 'This category still has items. Move or delete them first.';
    }
    try {
      await _catsRef.doc(cat.id).delete().timeout(const Duration(seconds: 15));
      return null;
    } on TimeoutException {
      return 'No connection. Please check your internet and try again.';
    } catch (e) {
      return friendlyError(e);
    }
  }

  /// One-time import of the original menu (only meant for an empty menu).
  Future<String?> importStarterMenu() async {
    try {
      final batch = FirebaseFirestore.instance.batch();
      for (var i = 0; i < starterCategories.length; i++) {
        batch.set(_catsRef.doc('cat-$i'), {
          'name': starterCategories[i],
          'sortOrder': i + 1,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      for (var i = 0; i < starterItems.length; i++) {
        final s = starterItems[i];
        batch.set(_itemsRef.doc(s.id), {
          'name': s.name,
          'category': s.category,
          'price': s.price,
          'description': s.description,
          'imageUrl': '',
          'isPopular': s.popular,
          'isAvailable': true,
          'sortOrder': i + 1,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit().timeout(const Duration(seconds: 20));
      return null;
    } on TimeoutException {
      return 'No connection. Please check your internet and try again.';
    } catch (e) {
      return friendlyError(e);
    }
  }

  @override
  void dispose() {
    _itemsSub?.cancel();
    _catsSub?.cancel();
    super.dispose();
  }
}
