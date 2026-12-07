/// Firestore collection names. These match the Customer App.
class Collections {
  static const String orders = 'orders';
  static const String menuItems = 'menu_items';
  static const String categories = 'categories';
  static const String admins = 'admins';
  static const String adminDevices = 'admin_devices';
}

const String pushTopic = 'new_orders';

class OrderStatus {
  static const String pending = 'Pending';
  static const String accepted = 'Accepted';
  static const String preparing = 'Preparing';
  static const String ready = 'Ready';
  static const String delivered = 'Delivered';
  static const String rejected = 'Rejected';

  static const List<String> all = [pending, accepted, preparing, ready, delivered, rejected];
  static const List<String> active = [pending, accepted, preparing, ready];

  /// The single forward step for each status (null = finished).
  static String? next(String status) {
    switch (status) {
      case pending:
        return accepted;
      case accepted:
        return preparing;
      case preparing:
        return ready;
      case ready:
        return delivered;
      default:
        return null;
    }
  }

  static bool canReject(String status) => status == pending || status == accepted;
}
