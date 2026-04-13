class RatingCache {
  static final Map<int, List<int>> _ratings = {};

  static void addRating(int tripId, int rating) {
    _ratings.putIfAbsent(tripId, () => []);
    _ratings[tripId]!.add(rating);
  }

  static double getAverage(int tripId) {
    final list = _ratings[tripId];
    if (list == null || list.isEmpty) return 0;

    final sum = list.reduce((a, b) => a + b);
    return sum / list.length;
  }
}