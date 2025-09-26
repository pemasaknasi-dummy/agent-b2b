class Trip {
  final int id;
  final String title;
  final String subtitle;
  final String description;
  final String location;
  final int price;
  final int? promoPrice;
  final String days;
  final String nights;
  final List<String> facilities;
  // final List<TripImage> images;
  final List<MeetingPoint> meetingPoints;
  final List<Itinerary> itineraries;
  final List<AvailableDate> availableDates;

  Trip({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.location,
    required this.price,
    this.promoPrice,
    required this.days,
    required this.nights,
    required this.facilities,
    // required this.images,
    required this.meetingPoints,
    required this.itineraries,
    required this.availableDates,
  });

  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? "0") ?? 0,
      title: json['title']?.toString() ?? "",
      subtitle: json['subtitle']?.toString() ?? "",
      description: json['description']?.toString() ?? "",
      location: json['location']?.toString() ?? "",
      price: int.tryParse(json['price']?.toString() ?? "0") ?? 0,
      promoPrice: json['promoPrice'] == null
          ? null
          : int.tryParse(json['promoPrice'].toString()),
      days: json['days']?.toString() ?? "",
      nights: json['nights']?.toString() ?? "",
      facilities: (json["facilities"] as List<dynamic>?)
              ?.map((f) => f.toString())
              .toList() ??
          [],
      // images: (json['images'] as List)
      //     .map((i) => TripImage.fromJson(i))
      //     .toList(),
      meetingPoints: (json['meetingPoint'] as List<dynamic>?)
              ?.map((m) => MeetingPoint.fromJson(m))
              .toList() ??
          [],
      itineraries: (json['itineraries'] as List)
          .map((i) => Itinerary.fromJson(i))
          .toList(),
      availableDates: (json['avilable_dates'] as List)
          .map((d) => AvailableDate.fromJson(d))
          .toList(),
    );
  }
}

class MeetingPoint {
  final String time;
  final String location;

  MeetingPoint({required this.time, required this.location});

  factory MeetingPoint.fromJson(Map<String, dynamic> json) {
    return MeetingPoint(
      time: json["time"] ?? "",
      location: json["location"] ?? "",
    );
  }
}

class Itinerary {
  final int day;
  final List<Activity> activities;

  Itinerary({required this.day, required this.activities});
  factory Itinerary.fromJson(Map<String, dynamic> json) {
    return Itinerary(
      day: json['day'],
      activities: (json['activity'] as List)
          .map((a) => Activity.fromJson(a))
          .toList(),
    );
  }
}

class Activity {
  final String time;
  final String activity;

  Activity({required this.time, required this.activity});
  
  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(time: json['time'], activity: json['activity']);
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

class AvailableDate {
  final String date;
  final int quota;
  final int booked;

  int get remaining => quota - booked;

  AvailableDate({required this.date, required this.quota, required this.booked});

  factory AvailableDate.fromJson(Map<String, dynamic> json) {
    return AvailableDate(
      date: json['date']?.toString() ?? "",
      quota: int.tryParse(json['quota']?.toString() ?? "0") ?? 0,
      booked: int.tryParse(json['booked']?.toString() ?? "0") ?? 0,
    );
  }
}
