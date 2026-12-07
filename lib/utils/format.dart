import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

String formatPrice(int value) {
  final negative = value < 0;
  final s = value.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return '${negative ? '-' : ''}Rs. $buf';
}

String compactNumber(int v) {
  if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
  if (v >= 1000) return '${(v / 1000).toStringAsFixed(v >= 10000 ? 0 : 1)}k';
  return '$v';
}

String formatDateTime(DateTime d) => DateFormat('dd MMM yyyy • hh:mm a').format(d);
String formatDate(DateTime d) => DateFormat('dd MMM yyyy').format(d);
String formatDay(DateTime d) => DateFormat('EEE').format(d);

DateTime startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);

int asInt(dynamic v) {
  if (v is num) return v.toInt();
  return int.tryParse('${v ?? ''}') ?? 0;
}

String asString(dynamic v) => v == null ? '' : '$v';

DateTime? asDate(dynamic v) => v is Timestamp ? v.toDate() : null;

/// Turns Firebase errors into messages a restaurant owner can understand.
String friendlyError(Object e) {
  if (e is FirebaseException) {
    switch (e.code) {
      case 'permission-denied':
        return 'Access denied. Check that the Firestore rules are published and your account exists in the "admins" collection.';
      case 'unavailable':
      case 'deadline-exceeded':
      case 'network-request-failed':
        return 'No internet connection. Please check your connection and try again.';
      case 'failed-precondition':
        return 'Firestore needs an index for this query: ${e.message ?? ''}';
      default:
        return 'Something went wrong (${e.code}). Please try again.';
    }
  }
  return 'Something went wrong. Please try again.';
}
