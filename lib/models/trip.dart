class Trip {
  final int id;
  final int price;
  final int? promoPrice;
  final int days;
  final int remainingQuota;
  final int? privateTripPrice;
  final int? dpMinimumAmount;
  final String title;
  final String subtitle;
  final String description;
  final String location;
  final String? slug;
  final List<String> inclusions;
  final List<String> exclusions;
  final List<ImageItem> images;
  final List<Destination> destinations;
  final List<TripPrice> tripPrices;
  final List<PromoTrip> promoTrips;
  final List<Itinerary> itineraries;
  final List<AvailableDate> availableDates;
  final List<AdditionalPrice> additionalPrices;
  final List<AdditionalItem> additionals;
  final List<GuaranteeTier> guaranteeTiers;
  final List<SeasonalPrice> seasonalPrices;
  final List<BlackoutDate> blackoutDates;
  final List<TripVideo> videos;
  final List<FacilityImage> facilityImages;
  final bool isTripGuarantee;
  final bool dpEnabled;

  Trip({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.location,
    required this.price,
    required this.days,
    required this.inclusions,
    required this.exclusions,
    required this.images,
    required this.destinations,
    required this.tripPrices,
    required this.promoTrips,
    required this.itineraries,
    required this.availableDates,
    required this.remainingQuota,
    required this.additionalPrices,
    required this.additionals,
    this.promoPrice,
    this.slug,
    this.isTripGuarantee = false,
    this.dpEnabled = false,
    this.guaranteeTiers = const [],
    this.seasonalPrices = const [],
    this.privateTripPrice,
    this.dpMinimumAmount,
    this.blackoutDates = const [],
    this.videos = const [],
    this.facilityImages = const [],
  });

  factory Trip.fromJson(Map<String, dynamic> json) {
    final dates =
        (json['availableDates'] as List?)
            ?.map((d) => AvailableDate.fromJson(d))
            .toList() ??
        [];
    final int remaining = json['remaining'] is int
        ? json['remaining']
        : (dates.isNotEmpty ? (dates.first.remaining ?? 0) : 0);

    return Trip(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? "0") ?? 0,
      title: json['title']?.toString() ?? "",
      subtitle: json['subtitle']?.toString() ?? "",
      description: json['description']?.toString() ?? "",
      location: (json['location']?.toString().isNotEmpty ?? false)
          ? json['location'].toString()
          : ((json['destinations'] != null &&
                    (json['destinations'] as List).isNotEmpty)
                ? (json['destinations'][0]['location']?.toString() ?? "")
                : ""),
      price: int.tryParse(json['price']?.toString() ?? "0") ?? 0,
      promoPrice: json['promoPrice'] == null
          ? null
          : int.tryParse(json['promoPrice'].toString()),
      days: json['days'] is int
          ? json['days']
          : int.tryParse(json['days'].toString()) ?? 0,
      inclusions:
          (json['inclusions'] as List?)?.map((f) => f.toString()).toList() ??
          [],
      exclusions:
          (json['exclusions'] as List?)?.map((f) => f.toString()).toList() ??
          [],
      images:
          (json['images'] as List?)?.expand((imgGroup) {
            if (imgGroup is Map) {
              final Map<String, dynamic> group = Map<String, dynamic>.from(
                imgGroup,
              );
              //* Case: nested group format like {"name": "...", "images": ["url1", "url2"]}
              if (group['images'] is List) {
                return (group['images'] as List)
                    .map(
                      (url) => ImageItem(
                        url: url.toString(),
                        title: group['name']?.toString() ?? '',
                      ),
                    )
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
          }).toList() ??
          [],
      itineraries:
          (json['itineraries'] as List<dynamic>?)
              ?.map((i) => Itinerary.fromJson(i))
              .toList() ??
          [],
      destinations:
          (json['destinations'] as List<dynamic>?)
              ?.map((d) => Destination.fromJson(d))
              .toList() ??
          [],
      tripPrices: (json['tripPrices'] as List<dynamic>? ?? [])
          .map((e) => TripPrice.fromJson(e as Map<String, dynamic>))
          .toList(),
      promoTrips:
          (json['promoTrips'] as List<dynamic>?)
              ?.map((p) => PromoTrip.fromJson(p))
              .toList() ??
          [],
      availableDates: dates,
      remainingQuota: remaining,
      slug: json['slug']?.toString(),
      additionalPrices: () {
        final Map<int, AdditionalPrice> pricesMap = {};

        if (json['additional_prices'] is List) {
          for (var a in json['additional_prices']) {
            final price = AdditionalPrice.fromJson(a);
            pricesMap[price.additionalId] = price;
          }
        }

        if (json['destinations'] is List) {
          for (var d in json['destinations']) {
            if (d['additional_prices'] is List) {
              for (var a in d['additional_prices']) {
                final price = AdditionalPrice.fromJson(a);
                pricesMap[price.additionalId] = price;
              }
            }
          }
        }

        return pricesMap.values.toList();
      }(),
      additionals: () {
        final Map<int, AdditionalItem> itemsMap = {};

        if (json['additionals'] is List) {
          for (var a in json['additionals']) {
            if (a is Map<String, dynamic> && a.containsKey('name')) {
              final item = AdditionalItem.fromJson(a);
              itemsMap[item.id] = item;
            }
          }
        }

        if (json['destinations'] is List) {
          for (var d in json['destinations']) {
            if (d['additionals'] is List) {
              for (var a in d['additionals']) {
                if (a is Map<String, dynamic> && a.containsKey('name')) {
                  final item = AdditionalItem.fromJson(a);
                  itemsMap[item.id] = item;
                }
              }
            }
          }
        }

        return itemsMap.values.toList();
      }(),
      isTripGuarantee: json['isTripGuarantee'] == true,
      dpEnabled: json['dpEnabled'] == true,
      guaranteeTiers:
          (json['guaranteeTiers'] as List<dynamic>?)
              ?.map((t) => GuaranteeTier.fromJson(t))
              .toList() ??
          [],
      seasonalPrices:
          (json['seasonalPrices'] as List<dynamic>?)
              ?.map((s) => SeasonalPrice.fromJson(s))
              .toList() ??
          [],
      privateTripPrice: json['privateTripPrice'] == null
          ? null
          : int.tryParse(json['privateTripPrice'].toString()),
      dpMinimumAmount: json['dpMinimumAmount'] == null
          ? null
          : int.tryParse(json['dpMinimumAmount'].toString()),
      blackoutDates:
          (json['blackoutDates'] as List<dynamic>?)
              ?.map((b) => BlackoutDate.fromJson(b))
              .toList() ??
          [],
      videos:
          (json['videos'] as List<dynamic>?)
              ?.map((v) => TripVideo.fromJson(v))
              .toList() ??
          [],
      facilityImages:
          (json['facilityImages'] as List<dynamic>?)
              ?.map((f) => FacilityImage.fromJson(f))
              .toList() ??
          [],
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
      images:
          (json['images'] as List?)?.expand((imgGroup) {
            if (imgGroup is Map) {
              final Map<String, dynamic> group = Map<String, dynamic>.from(
                imgGroup,
              );
              //* Case: nested group format like {"name": "...", "images": ["url1", "url2"]}
              if (group['images'] is List) {
                return (group['images'] as List)
                    .map(
                      (url) => ImageItem(
                        url: url.toString(),
                        title: group['name']?.toString() ?? '',
                      ),
                    )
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
          }).toList() ??
          [],
      destinationMeetingPoints:
          (json['destinationMeetingPoints'] as List?)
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
    this.meetingPoint,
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

  MeetingPoint({required this.id, required this.location});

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
      activities:
          (json['activities'] as List?)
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
    return ImageItem(url: json['url'] ?? "", title: json['title'] ?? "");
  }
}

class AvailableDate {
  final int id;
  final DateTime date;
  final int? quota;
  final int? remaining;
  final int? price;
  final bool isGuarantee;

  AvailableDate({
    required this.id,
    required this.date,
    this.quota,
    this.remaining,
    this.price,
    this.isGuarantee = false,
  });

  factory AvailableDate.fromJson(Map<String, dynamic> json) {
    return AvailableDate(
      id: json['id'] ?? 0,
      date: DateTime.tryParse(json['date']?.toString() ?? "") ?? DateTime.now(),
      quota: json['quota'] == null
          ? null
          : int.tryParse(json['quota'].toString()),
      remaining: json['remaining'] == null
          ? null
          : int.tryParse(json['remaining'].toString()),
      price: json['price'] == null
          ? null
          : int.tryParse(json['price'].toString()),
      isGuarantee: json['isGuarantee'] == true,
    );
  }
}

class TripPrice {
  final int id;
  final String customerType;
  final int price;

  TripPrice({
    required this.id,
    required this.customerType,
    required this.price,
  });

  factory TripPrice.fromJson(Map<String, dynamic> json) {
    return TripPrice(
      id: json['id'] ?? 0,
      customerType: json['customerType']?.toString() ?? "",
      price: int.tryParse(json['price']?.toString() ?? "0") ?? 0,
    );
  }
}

class PromoTrip {
  final int id;
  final int promoId;
  final int tripId;
  final int? quotaMaximum;
  final String discountMode;
  final String discountValue;
  final Promo promo;
  final List<PromoDailyUsage> dailyUsages;

  PromoTrip({
    required this.id,
    required this.promoId,
    required this.tripId,
    required this.quotaMaximum,
    required this.discountMode,
    required this.discountValue,
    required this.promo,
    required this.dailyUsages,
  });

  factory PromoTrip.fromJson(Map<String, dynamic> json) {
    return PromoTrip(
      id: json['id'] ?? 0,
      promoId: json['promoId'] ?? 0,
      tripId: json['tripId'] ?? 0,
      quotaMaximum: json['quotaMaximum'],
      discountMode: json['discountMode']?.toString() ?? "",
      discountValue: json['discountValue']?.toString() ?? "0",
      promo: Promo.fromJson(json['promo'] ?? {}),
      dailyUsages:
          (json['dailyUsages'] as List?)
              ?.map((e) => PromoDailyUsage.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class Promo {
  final int id;
  final String name;
  final List<String> exceptionDates;

  Promo({required this.id, required this.name, required this.exceptionDates});

  factory Promo.fromJson(Map<String, dynamic> json) {
    return Promo(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? "",
      exceptionDates:
          (json['exceptionDates'] as List?)
              ?.map((f) => f.toString())
              .toList() ??
          [],
    );
  }
}

class PromoDailyUsage {
  final int id;
  final int promoTripId;
  final int tripDateId;
  final int usage;
  final int remaining;

  PromoDailyUsage({
    required this.id,
    required this.promoTripId,
    required this.tripDateId,
    required this.usage,
    required this.remaining,
  });

  factory PromoDailyUsage.fromJson(Map<String, dynamic> json) {
    return PromoDailyUsage(
      id: json['id'] ?? 0,
      promoTripId: json['promoTripId'] ?? 0,
      tripDateId: json['tripDateId'] ?? 0,
      usage: int.tryParse(json['usage']?.toString() ?? "0") ?? 0,
      remaining: int.tryParse(json['remaining']?.toString() ?? "0") ?? 0,
    );
  }
}

class AdditionalPrice {
  final int additionalId;
  final int price;
  final int basePrice;
  final int? promoPrice;

  AdditionalPrice({
    required this.additionalId,
    required this.price,
    required this.basePrice,
    this.promoPrice,
  });

  factory AdditionalPrice.fromJson(Map<String, dynamic> json) {
    return AdditionalPrice(
      additionalId: json['additionalId'] ?? 0,
      price: int.tryParse(json['price']?.toString() ?? "0") ?? 0,
      basePrice: int.tryParse(json['basePrice']?.toString() ?? "0") ?? 0,
      promoPrice: json['promoPrice'] == null
          ? null
          : int.tryParse(json['promoPrice'].toString()),
    );
  }
}

class AdditionalItem {
  final int id;
  final String name;
  final String unit;

  AdditionalItem({required this.id, required this.name, required this.unit});

  factory AdditionalItem.fromJson(Map<String, dynamic> json) {
    return AdditionalItem(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? "",
      unit: json['unit']?.toString() ?? "",
    );
  }
}

class GuaranteeTier {
  final int id;
  final int tripId;
  final int pax;
  final int price;

  GuaranteeTier({
    required this.id,
    required this.tripId,
    required this.pax,
    required this.price,
  });

  factory GuaranteeTier.fromJson(Map<String, dynamic> json) {
    return GuaranteeTier(
      id: json['id'] ?? 0,
      tripId: json['tripId'] ?? 0,
      pax: json['pax'] is int
          ? json['pax']
          : int.tryParse(json['pax']?.toString() ?? "0") ?? 0,
      price: int.tryParse(json['price']?.toString() ?? "0") ?? 0,
    );
  }
}

class SeasonalPrice {
  final int id;
  final int tripId;
  final String? label;
  final String? startDate;
  final String? endDate;
  final List<GuaranteeTier> tiers;

  SeasonalPrice({
    required this.id,
    required this.tripId,
    this.label,
    this.startDate,
    this.endDate,
    this.tiers = const [],
  });

  factory SeasonalPrice.fromJson(Map<String, dynamic> json) {
    return SeasonalPrice(
      id: json['id'] ?? 0,
      tripId: json['tripId'] ?? 0,
      label: json['label']?.toString(),
      startDate: json['startDate']?.toString(),
      endDate: json['endDate']?.toString(),
      tiers:
          (json['tiers'] as List<dynamic>?)
              ?.map((t) => GuaranteeTier.fromJson(t))
              .toList() ??
          [],
    );
  }
}

class BlackoutDate {
  final int id;
  final int tripId;
  final DateTime date;
  final String reason;

  BlackoutDate({
    required this.id,
    required this.tripId,
    required this.date,
    required this.reason,
  });

  factory BlackoutDate.fromJson(Map<String, dynamic> json) {
    return BlackoutDate(
      id: json['id'] ?? 0,
      tripId: json['tripId'] ?? 0,
      date: DateTime.tryParse(json['date']?.toString() ?? "") ?? DateTime.now(),
      reason: json['reason']?.toString() ?? "",
    );
  }
}

class TripVideo {
  final String? thumbnail;
  final String videoFile;
  final String videoTitle;

  TripVideo({
    this.thumbnail,
    required this.videoFile,
    required this.videoTitle,
  });

  factory TripVideo.fromJson(Map<String, dynamic> json) {
    return TripVideo(
      thumbnail: json['thumbnail']?.toString(),
      videoFile: json['video_file']?.toString() ?? '',
      videoTitle: json['video_title']?.toString() ?? '',
    );
  }
}

class FacilityImage {
  final String name;
  final String image;

  FacilityImage({required this.name, required this.image});

  factory FacilityImage.fromJson(Map<String, dynamic> json) {
    return FacilityImage(
      name: json['name']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
    );
  }
}
