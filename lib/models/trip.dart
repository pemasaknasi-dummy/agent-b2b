class Trip {
  final int id;
  final String title;
  final String subtitle;
  final String description;
  final String location;
  final int price;
  final int? promoPrice;
  final int days;
  final List<String> inclusions;
  final List<String> exclusions;
  final List<ImageItem> images;
  final List<Destination> destinations;
  final List<Destination> promos;
  final List<Itinerary> itineraries;
  final List<AvailableDate> availableDates;
  final int remainingQuota;


  Trip({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.location,
    required this.price,
    this.promoPrice,
    required this.days,
    required this.inclusions,
    required this.exclusions,
    required this.images,
    required this.destinations,
    required this.promos,
    required this.itineraries,
    required this.availableDates,
    required this.remainingQuota,
  });

  factory Trip.fromJson(Map<String, dynamic> json) {
    final dates = (json['availableDates'] as List?)?.map((d) => AvailableDate.fromJson(d)).toList() ?? [];
    final int remaining = json['remaining'] is int
        ? json['remaining']
        : (dates.isNotEmpty ? dates.first.remaining : 0);

    return Trip(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? "0") ?? 0,
      title: json['title']?.toString() ?? "",
      subtitle: json['subtitle']?.toString() ?? "",
      description: json['description']?.toString() ?? "",
      location: (json['location']?.toString().isNotEmpty ?? false)
        ? json['location'].toString()
        : ((json['destinations'] != null && (json['destinations'] as List).isNotEmpty)
            ? (json['destinations'][0]['location']?.toString() ?? "")
            : ""),
      price: int.tryParse(json['price']?.toString() ?? "0") ?? 0,
      promoPrice: json['promoPrice'] == null
          ? null
          : int.tryParse(json['promoPrice'].toString()),
      days: json['days'] is int ? json['days'] : int.tryParse(json['days'].toString()) ?? 0,
      inclusions: (json['inclusions'] as List?)?.map((f) => f.toString()).toList() ?? [],
      exclusions: (json['exclusions'] as List?)?.map((f) => f.toString()).toList() ?? [],
      images: (json['images'] as List?)
        ?.expand((imgGroup) {
          if (imgGroup is Map) {
            final Map<String, dynamic> group = Map<String, dynamic>.from(imgGroup);
            //* Case: nested group format like {"name": "...", "images": ["url1", "url2"]}
            if (group['images'] is List) {
              return (group['images'] as List)
                  .map((url) => ImageItem(
                        url: url.toString(),
                        title: group['name']?.toString() ?? '',
                      ))
                  .toList();
            } else if (group.containsKey('url')) {
              //* Case: flat map with "url"
              return [ImageItem.fromJson(group)];
            }
          } else if (imgGroup is String) {
            //* Case: simple string list
            return [ImageItem(url: imgGroup, title: '')];
          }
          return <ImageItem>[];
        })
        .toList() ??
        [],
      itineraries: (json['itineraries'] as List<dynamic>?)
              ?.map((i) => Itinerary.fromJson(i))
              .toList() ??
          [],
      destinations: (json['destinations'] as List<dynamic>?)
              ?.map((d) => Destination.fromJson(d))
              .toList() ??
          [],
      promos: (json['promos'] as List<dynamic>?)
              ?.map((d) => Destination.fromJson(d))
              .toList() ??
          [],
      availableDates: dates,
      remainingQuota: remaining,
    );
  }
}

class Destination {
  final int id;
  final String title;
  final String subtitle;
  final String description;
  final String location;
  final List<ImageItem> images;
  final List<DestinationMeetingPoints> destinationMeetingPoints;

  Destination({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.location,
    required this.images,
    required this.destinationMeetingPoints,
  });

  factory Destination.fromJson(Map<String, dynamic> json) {
    return Destination(
      id: json['id'] ?? 0,
      title: json['title'] ?? "",
      subtitle: json['subtitle'] ?? "",
      description: json['description'] ?? "",
      location: json['location'] ?? "",
      images: (json['images'] as List?)
        ?.expand((imgGroup) {
          if (imgGroup is Map) {
            final Map<String, dynamic> group = Map<String, dynamic>.from(imgGroup);
            //* Case: nested group format like {"name": "...", "images": ["url1", "url2"]}
            if (group['images'] is List) {
              return (group['images'] as List)
                  .map((url) => ImageItem(
                        url: url.toString(),
                        title: group['name']?.toString() ?? '',
                      ))
                  .toList();
            } else if (group.containsKey('url')) {
              //* Case: flat map with "url"
              return [ImageItem.fromJson(group)];
            }
          } else if (imgGroup is String) {
            //* Case: simple string list
            return [ImageItem(url: imgGroup, title: '')];
          }
          return <ImageItem>[];
        })
        .toList() ??
        [],
      destinationMeetingPoints: (json['destinationMeetingPoints'] as List?)
              ?.map((m) => DestinationMeetingPoints.fromJson(m))
              .toList() ??
          [],
    );
  }
}

class DestinationMeetingPoints {
  final int id;
  final int? destinationId;
  final int? meetingPointId;
  final String time;
  final MeetingPoint? meetingPoint;

  DestinationMeetingPoints({
    required this.id,
    this.destinationId,
    this.meetingPointId,
    required this.time,
    this.meetingPoint
  });

  factory DestinationMeetingPoints.fromJson(Map<String, dynamic> json) {
    return DestinationMeetingPoints(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? "0") ?? 0,
      destinationId: json['destinationId'],
      meetingPointId: json['meetingPointId'],
      time: json['time']?.toString() ?? '',
      meetingPoint: json['meetingPoint'] != null
          ? MeetingPoint.fromJson(json['meetingPoint'])
          : null,
    );
  }
}

class MeetingPoint {
  final int id;
  final String location;

  MeetingPoint({
    required this.id,
    required this.location
  });

  factory MeetingPoint.fromJson(Map<String, dynamic> json) {
    return MeetingPoint(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? "0") ?? 0,
      location: json['location']?.toString() ?? '',
    );
  }
}

class Itinerary {
  final List<Activity> activities;

  Itinerary({required this.activities});
  factory Itinerary.fromJson(Map<String, dynamic> json) {
    return Itinerary(
      activities: (json['activities'] as List?)
              ?.map((a) => Activity.fromJson(a))
              .toList() ??
          [],
    );
  }
}

class Activity {
  final String time;
  final String activity;

  Activity({required this.time, required this.activity});
  
  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      time: json['time']?.toString() ?? '',
      activity: json['activity']?.toString() ?? '',
    );
  }
}

class ImageItem {
  final String url;
  final String title;

  ImageItem({required this.url, required this.title});

  factory ImageItem.fromJson(Map<String, dynamic> json) {
    return ImageItem(
      url: json['url'] ?? "",
      title: json['title'] ?? "",
    );
  }
}

class AvailableDate {
  final int id;
  final DateTime date;
  final int quota;
  final int remaining;
  final int? price;

  AvailableDate({
    required this.id,
    required this.date,
    required this.quota,
    required this.remaining,
    this.price,
  });

  factory AvailableDate.fromJson(Map<String, dynamic> json) {
    return AvailableDate(
      id: json['id'] ?? 0,
      date: DateTime.tryParse(json['date']?.toString() ?? "") ?? DateTime.now(),
      quota: int.tryParse(json['quota']?.toString() ?? "0") ?? 0,
      remaining: int.tryParse(json['remaining']?.toString() ?? "0") ?? 0,
      price: int.tryParse(json['price']?.toString() ?? "0") ?? 0,
    );
  }
}
