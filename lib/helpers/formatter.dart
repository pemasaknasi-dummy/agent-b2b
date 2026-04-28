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

  static String formatPriceWithDecimal(dynamic number) {
    num value = 0;

    if (number is num) {
      value = number;
    } else if (number is String) {
      value = num.tryParse(number) ?? 0;
    }

    final hasDecimal = value is double && value % 1 != 0;

    final formatter = NumberFormat.currency(
      locale: "id",
      symbol: "Rp ",
      decimalDigits: hasDecimal ? 1 : 0,
    );
    return formatter.format(value);
  }

  static String formatPriceShort(dynamic price) {
    final priceValue = price is int ? price.toDouble() : (price as double);
    if (priceValue >= 1000000) {
      return "${(priceValue / 1000000).toStringAsFixed(priceValue % 1000000 == 0 ? 0 : 1)}jt";
    } else if (priceValue >= 1000) {
      return "${(priceValue / 1000).toStringAsFixed(0)}rb";
    }
    return priceValue.toStringAsFixed(0);
  }

  static String formatDiscountLabel(PromoTrip promoTrip) {
    final value = int.tryParse(promoTrip.discountValue) ?? 0;

    if (promoTrip.discountMode == "percentage") {
      return "$value%";
    }

    if (promoTrip.discountMode == "fix-amount") {
      final formatter = NumberFormat.currency(
        locale: 'id_ID',
        symbol: 'Rp ',
        decimalDigits: 0,
      );
      return formatter.format(value);
    }

    return "";
  }

  static String formatIndonesianDate(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return "-";
    try {
      final date = DateTime.parse(isoDate).toLocal();
      final formatter = DateFormat("d MMMM yyyy", "id_ID");
      return formatter.format(date);
    } catch (e) {
      return "-";
    }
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

  static String formatApiPromoDiscount(Map<String, dynamic> promo) {
    final discountMode = promo['discountMode'];
    final discountValue = promo['discountValue'];
    final maximumDiscount = promo['maximumDiscount'];

    if (discountMode == 'fix-amount') {
      return formatPrice(discountValue);
    } else if (discountMode == 'percentage') {
      final percentageText = "$discountValue%";
      if (maximumDiscount != null) {
        final maxAmount = int.tryParse(maximumDiscount.toString()) ?? 0;
        if (maxAmount > 0) {
          return "$percentageText (Max ${formatPrice(maxAmount)})";
        }
      }
      return percentageText;
    }

    return "";
  }

  static String formatPromoPeriod(String? fromDate, String? toDate) {
    if (fromDate == null || toDate == null) return "";

    try {
      final from = DateTime.parse(fromDate);
      final to = DateTime.parse(toDate);

      final fromFormatted = DateFormat("d MMMM yyyy", "id_ID").format(from);
      final toFormatted = DateFormat("d MMMM yyyy", "id_ID").format(to);

      return "$fromFormatted – $toFormatted";
    } catch (e) {
      return "";
    }
  }

  static String formatPromoPeriodShort(String? fromDate, String? toDate) {
    if (fromDate == null || toDate == null) return "";

    try {
      final from = DateTime.parse(fromDate);
      final to = DateTime.parse(toDate);

      if (from.year == to.year) {
        // Same year - show year only once
        final fromFormatted = DateFormat("d MMM", "id_ID").format(from);
        final toFormatted = DateFormat("d MMM yyyy", "id_ID").format(to);
        return "$fromFormatted – $toFormatted";
      } else {
        // Different years - show both years
        final fromFormatted = DateFormat("d MMM yyyy", "id_ID").format(from);
        final toFormatted = DateFormat("d MMM yyyy", "id_ID").format(to);
        return "$fromFormatted – $toFormatted";
      }
    } catch (e) {
      return "";
    }
  }
}
