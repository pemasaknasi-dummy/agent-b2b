import 'package:intl/intl.dart';

class Formatter {
  static String formatPrice(dynamic number) {
    int value = 0;

    if (number is int) {
      value = number;
    } else if (number is String) {
      value = int.tryParse(number.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    }

    final formatter = NumberFormat.currency(
      locale: "id",
      symbol: "Rp ",
      decimalDigits: 0,
    );
    return formatter.format(value);
  }
}
