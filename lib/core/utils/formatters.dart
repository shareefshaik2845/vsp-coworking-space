import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static String formatPrice(double price, String country) {
    final formatter = NumberFormat('#,##0.00', 'en_US');
    if (country == 'India') {
      if (price >= 10000000) {
        return '₹${(price / 10000000).toStringAsFixed(2)} Cr';
      } else if (price >= 100000) {
        return '₹${(price / 100000).toStringAsFixed(2)} L';
      }
      return '₹${formatter.format(price)}';
    }
    if (price >= 1000000) {
      return '\$${(price / 1000000).toStringAsFixed(2)}M';
    }
    return '\$${formatter.format(price)}';
  }

  static String formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MMM dd, yyyy').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  static String formatDateTime(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MMM dd, yyyy • HH:mm').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  static String formatBookingId(String id) {
    return 'VSP-BOOK-$id';
  }

  static String formatQrCode(String propertyId, String random) {
    return 'VSP-QR-PASS-$propertyId-$random';
  }

  static String generateRandomId({int length = 5}) {
    final random = DateTime.now().millisecondsSinceEpoch;
    return (random % (10 * length)).toString().padLeft(length, '0');
  }
}
