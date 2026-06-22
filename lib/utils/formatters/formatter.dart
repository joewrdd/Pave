import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Display-formatting utilities.
///
/// All formatters return `null` for invalid input rather than throwing —
/// matches the validator-style API.
class Formatter {
  Formatter._();

  static String formatDate(DateTime? date) {
    final d = date ?? DateTime.now();
    return DateFormat('dd-MMM-yyyy').format(d);
  }

  /// Currency formatting. Override [locale] / [symbol] per app.
  static String formatCurrency(
    double amount, {
    String locale = 'en_US',
    String symbol = '\$',
  }) {
    return NumberFormat.currency(locale: locale, symbol: symbol).format(amount);
  }

  /// Phone format heuristic. Returns null on invalid input.
  ///   10 digits → (123) 456 7890
  ///   11 digits → (1234) 567 8901
  static String? formatPhoneNumber(String? phoneNumber) {
    if (phoneNumber == null || phoneNumber.isEmpty) return null;
    final digits = phoneNumber.replaceAll(RegExp(r'[\s\-()+ ]'), '');
    if (digits.length == 10) {
      return '(${digits.substring(0, 3)}) ${digits.substring(3, 6)} ${digits.substring(6)}';
    }
    if (digits.length == 11) {
      return '(${digits.substring(0, 4)}) ${digits.substring(4, 7)} ${digits.substring(7)}';
    }
    return null;
  }

  /// International phone format with country code.
  static String internationalFormatPhoneNumber(String phoneNumber) {
    var digits = phoneNumber.replaceAll(RegExp(r'\D'), '');
    final cc = '+${digits.substring(0, 2)}';
    digits = digits.substring(2);

    final buf = StringBuffer()..write('($cc) ');
    var i = 0;
    while (i < digits.length) {
      final groupLen = (i == 0 && cc == '+1') ? 3 : 2;
      final end = i + groupLen;
      buf.write(digits.substring(i, end.clamp(0, digits.length)));
      if (end < digits.length) buf.write(' ');
      i = end;
    }
    return buf.toString();
  }

  /// 4-digit-grouped credit card number.
  static String formatCreditCardNumber(String cardNumber) {
    final digits = cardNumber.replaceAll(RegExp(r'\D'), '');
    final buf = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buf.write(' ');
      buf.write(digits[i]);
    }
    return buf.toString();
  }

  /// Credit-card expiration as MM/YY. Returns null if not 4 digits.
  static String? formatCreditCardExpiration(String? expiration) {
    if (expiration == null || expiration.isEmpty) return null;
    final digits = expiration.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 4) {
      return '${digits.substring(0, 2)}/${digits.substring(2)}';
    }
    return null;
  }

  /// Credit-card CVV (3 or 4 digits). Returns null if invalid.
  static String? formatCreditCardCVV(String? cvv) {
    if (cvv == null || cvv.isEmpty) return null;
    final digits = cvv.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 3 || digits.length == 4) return digits;
    return null;
  }

  static String formatCreditCardName(String name) {
    final letters = name.replaceAll(RegExp(r'[^a-zA-Z\s]', multiLine: true), '');
    return letters.split(' ').map((w) => w.capitalize).join(' ');
  }

  static String dateToTimeAgo(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inSeconds < 60) return '${diff.inSeconds} seconds ago';
    if (diff.inMinutes < 60) return '${diff.inMinutes} minutes ago';
    if (diff.inHours < 24) return '${diff.inHours} hours ago';
    if (diff.inDays < 30) return '${diff.inDays} days ago';
    if (diff.inDays < 365) return '${diff.inDays ~/ 30} months ago';
    return '${diff.inDays ~/ 365} years ago';
  }

  static String averageRating(List<double> ratings) {
    if (ratings.isEmpty) return 'No ratings yet';
    final sum = ratings.reduce((a, b) => a + b);
    return (sum / ratings.length).toStringAsFixed(1);
  }
}
