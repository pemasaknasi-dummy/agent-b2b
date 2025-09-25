class Trip {
  final int id;
  final String title;
  final String subtitle;
  final String description;
  final String location;
  final String basePrice;
  final String price;
  final String promoPrice;
  final String days;
  final String nights;
  // final List<String> inclusions;
  // final List<String> exclusions;
  // final List<String> rules;
  // final List<String> facilities;
  // final List<TripImage> images;
  // final List<MeetingPoint> meetingPoints;
  // final List<ItineraryDay> itineraries;
  // final List<AvailableDate> availableDates;

  Trip({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.location,
    required this.basePrice,
    required this.price,
    required this.promoPrice,
    required this.days,
    required this.nights,
    // required this.inclusions,
    // required this.exclusions,
    // required this.rules,
    // required this.facilities,
    // required this.images,
    // required this.meetingPoints,
    // required this.itineraries,
    // required this.availableDates,
  });

  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: json['id'] ?? 0,
      title: json['title'] ?? "",
      subtitle: json['subtitle'] ?? "",
      description: json['description'] ?? "",
      location: json['location'] ?? "",
      basePrice: json['basePrice']?.toString() ?? "",
      price: json['price']?.toString() ?? "",
      promoPrice: json['promoPrice']?.toString() ?? "",
      days: json['days']?.toString() ?? "",
      nights: json['nights']?.toString() ?? "",
      // inclusions: List<String>.from(json['inclusions']),
      // exclusions: List<String>.from(json['exclusions']),
      // rules: List<String>.from(json['rules']),
      // facilities: List<String>.from(json['facilities']),
      // images: (json['images'] as List)
      //     .map((i) => TripImage.fromJson(i))
      //     .toList(),
      // meetingPoints: (json['meetingPoint'] as List)
      //     .map((m) => MeetingPoint.fromJson(m))
      //     .toList(),
      // itineraries: (json['itineraries'] as List)
      //     .map((i) => ItineraryDay.fromJson(i))
      //     .toList(),
      // availableDates: (json['avilable_dates'] as List)
      //     .map((d) => AvailableDate.fromJson(d))
      //     .toList(),
    );
  }
}

// class TripImage {
//   final String url;
//   final String title;
//   TripImage({required this.url, required this.title});
//   factory TripImage.fromJson(Map<String, dynamic> json) {
//     return TripImage(url: json['url'], title: json['title']);
//   }
// }

// class MeetingPoint {
//   final String time;
//   final String location;
//   MeetingPoint({required this.time, required this.location});
//   factory MeetingPoint.fromJson(Map<String, dynamic> json) {
//     return MeetingPoint(time: json['time'], location: json['location']);
//   }
// }

// class ItineraryDay {
//   final int day;
//   final List<Activity> activities;
//   ItineraryDay({required this.day, required this.activities});
//   factory ItineraryDay.fromJson(Map<String, dynamic> json) {
//     return ItineraryDay(
//       day: json['day'],
//       activities: (json['activity'] as List)
//           .map((a) => Activity.fromJson(a))
//           .toList(),
//     );
//   }
// }

// class Activity {
//   final String time;
//   final String activity;
//   Activity({required this.time, required this.activity});
//   factory Activity.fromJson(Map<String, dynamic> json) {
//     return Activity(time: json['time'], activity: json['activity']);
//   }
// }

// class AvailableDate {
//   final String date;
//   final int quota;
//   final int remaining;
//   AvailableDate({required this.date, required this.quota, required this.remaining});
//   factory AvailableDate.fromJson(Map<String, dynamic> json) {
//     return AvailableDate(
//       date: json['date'],
//       quota: json['quota'],
//       remaining: json['remaining'],
//     );
//   }
// }
