import 'package:intl/intl.dart';

/// Currency, date, and discount formatting utilities.
class Formatters {
  Formatters._();

  static final NumberFormat _inr = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static String price(num amount) => _inr.format(amount);

  static String shortDate(DateTime date) => DateFormat('d MMM y').format(date);

  static String dayMonth(DateTime date) => DateFormat('d MMM').format(date);

  static String timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';
    return DateFormat('d MMM').format(date);
  }

  static String chatTime(DateTime date) {
    final now = DateTime.now();
    final sameDay =
        now.year == date.year && now.month == date.month && now.day == date.day;
    if (sameDay) return DateFormat('h:mm a').format(date);
    if (now.difference(date).inDays == 1) return 'Yesterday';
    return DateFormat('d MMM').format(date);
  }

  static int discountPercent(double original, double current) {
    if (original <= 0 || current >= original) return 0;
    return (((original - current) / original) * 100).round();
  }
}
