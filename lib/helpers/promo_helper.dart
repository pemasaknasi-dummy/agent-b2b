class PromoHelper {
  static String? buildPromoLabel(List<dynamic>? promos) {
    if (promos == null || promos.isEmpty) return null;

    final firstName = promos.first['name'] as String?;
    if (firstName == null || firstName.isEmpty) return null;

    final extraCount = promos.length - 1;
    return extraCount > 0 ? '$firstName (+$extraCount)' : firstName;
  }
}
