import 'package:intl/intl.dart';

class Formatter {
  static String formatPrice(int number) {
    final formatter = NumberFormat.currency(
      locale: "id",
      symbol: "Rp ",
      decimalDigits: 0,
    );
    return formatter.format(number);
  }
}
