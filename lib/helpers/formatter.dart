import 'package:intl/intl.dart';
import 'package:travel_buddies_apps/models/trip.dart';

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

  static String formatDiscountLabel(PromoTrip promoTrip) {
    final value = int.tryParse(promoTrip.discountValue) ?? 0;

    if (promoTrip.discountMode == "percentage") {
      return "$value%";
    }

    if (promoTrip.discountMode == "fix-amount") {
      final formatter = NumberFormat.currency(
        locale: 'id_ID',
        symbol: 'Rp',
        decimalDigits: 0,
      );
      return formatter.format(value);
    }

    return "";
  }

  static String formatDateOfBirth(dynamic value) {
    if (value == null) return '';

    DateTime? dob;

    if (value is DateTime) {
      dob = value;
    } else if (value is String && value.isNotEmpty) {
      if (value.contains('-')) {
        dob = DateTime.tryParse(value);
      } else if (value.contains('/')) {
        final parts = value.split('/');
        if (parts.length == 3) {
          final day = int.tryParse(parts[0]);
          final month = int.tryParse(parts[1]);
          final year = int.tryParse(parts[2]);
          if (day != null && month != null && year != null) {
            dob = DateTime(year, month, day);
          }
        }
      }
    }

    if (dob == null) return '';

    return DateFormat('d MMMM yyyy', 'id_ID').format(dob);
  }
}
