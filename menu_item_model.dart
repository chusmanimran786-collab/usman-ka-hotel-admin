import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/format.dart';

/// Document at /menu_items/{id}. Field names match the Customer App's FoodItem
/// (name, category, price, description, imageUrl, isPopular) plus isAvailable.
class MenuItemModel {
  final String id;
  final String name;
  final String category; // category NAME (same as Customer App)
  final int price;
  final String description;
  final String imageUrl;
  final bool isPopular;
  final bool isAvailable;
  final int sortOrder;

  const MenuItemModel({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    this.description = '',
    this.imageUrl = '',
    this.isPopular = false,
    this.isAvailable = true,
    this.sortOrder = 0,
  });

  factory MenuItemModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return MenuItemModel(
      id: doc.id,
      name: asString(d['name']),
      category: asString(d['category']),
      price: asInt(d['price']),
      description: asString(d['description']),
      imageUrl: asString(d['imageUrl']),
      isPopular: d['isPopular'] == true,
      isAvailable: d['isAvailable'] != false,
      sortOrder: asInt(d['sortOrder']),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'category': category,
        'price': price,
        'description': description,
        'imageUrl': imageUrl,
        'isPopular': isPopular,
        'isAvailable': isAvailable,
        'sortOrder': sortOrder,
        'updatedAt': FieldValue.serverTimestamp(),
      };

  MenuItemModel copyWith({bool? isAvailable}) => MenuItemModel(
        id: id,
        name: name,
        category: category,
        price: price,
        description: description,
        imageUrl: imageUrl,
        isPopular: isPopular,
        isAvailable: isAvailable ?? this.isAvailable,
        sortOrder: sortOrder,
      );
}

class CategoryModel {
  final String id;
  final String name;
  final int sortOrder;

  const CategoryModel({required this.id, required this.name, required this.sortOrder});

  factory CategoryModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return CategoryModel(id: doc.id, name: asString(d['name']), sortOrder: asInt(d['sortOrder']));
  }
}
