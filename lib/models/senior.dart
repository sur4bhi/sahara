import 'package:hive/hive.dart';

part 'senior.g.dart';

@HiveType(typeId: 0)
class Senior extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String phone;

  @HiveField(3)
  String? photoUrl;

  @HiveField(4)
  int age;

  @HiveField(5)
  String language;

  @HiveField(6)
  List<String> likes;

  @HiveField(7)
  List<String> dislikes;

  @HiveField(8)
  String? religion;

  @HiveField(9)
  Location location;

  @HiveField(10)
  bool shareWithNGO;

  @HiveField(11)
  List<String> joinedGroups;

  @HiveField(12)
  Map<String, String> eventsRSVP;

  @HiveField(13)
  DateTime createdAt;

  Senior({
    required this.id,
    required this.name,
    required this.phone,
    this.photoUrl,
    required this.age,
    required this.language,
    required this.likes,
    required this.dislikes,
    this.religion,
    required this.location,
    this.shareWithNGO = false,
    required this.joinedGroups,
    required this.eventsRSVP,
    required this.createdAt,
  });

  factory Senior.fromJson(Map<String, dynamic> json) {
    return Senior(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      photoUrl: json['photoUrl'],
      age: json['age'] ?? 0,
      language: json['language'] ?? 'hindi',
      likes: List<String>.from(json['likes'] ?? []),
      dislikes: List<String>.from(json['dislikes'] ?? []),
      religion: json['religion'],
      location: Location.fromJson(json['location'] ?? {}),
      shareWithNGO: json['shareWithNGO'] ?? false,
      joinedGroups: List<String>.from(json['joinedGroups']?.keys ?? []),
      eventsRSVP: Map<String, String>.from(json['eventsRSVP'] ?? {}),
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt'] ?? 0),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'photoUrl': photoUrl,
      'age': age,
      'language': language,
      'likes': likes,
      'dislikes': dislikes,
      'religion': religion,
      'location': location.toJson(),
      'shareWithNGO': shareWithNGO,
      'joinedGroups': {for (var group in joinedGroups) group: true},
      'eventsRSVP': eventsRSVP,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  Senior copyWith({
    String? id,
    String? name,
    String? phone,
    String? photoUrl,
    int? age,
    String? language,
    List<String>? likes,
    List<String>? dislikes,
    String? religion,
    Location? location,
    bool? shareWithNGO,
    List<String>? joinedGroups,
    Map<String, String>? eventsRSVP,
    DateTime? createdAt,
  }) {
    return Senior(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      photoUrl: photoUrl ?? this.photoUrl,
      age: age ?? this.age,
      language: language ?? this.language,
      likes: likes ?? this.likes,
      dislikes: dislikes ?? this.dislikes,
      religion: religion ?? this.religion,
      location: location ?? this.location,
      shareWithNGO: shareWithNGO ?? this.shareWithNGO,
      joinedGroups: joinedGroups ?? this.joinedGroups,
      eventsRSVP: eventsRSVP ?? this.eventsRSVP,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

@HiveType(typeId: 1)
class Location extends HiveObject {
  @HiveField(0)
  double lat;

  @HiveField(1)
  double lng;

  @HiveField(2)
  String city;

  @HiveField(3)
  double areaRadiusKm;

  Location({
    required this.lat,
    required this.lng,
    required this.city,
    this.areaRadiusKm = 2.0,
  });

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      lat: (json['lat'] ?? 0.0).toDouble(),
      lng: (json['lng'] ?? 0.0).toDouble(),
      city: json['city'] ?? '',
      areaRadiusKm: (json['areaRadiusKm'] ?? 2.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'lat': lat,
      'lng': lng,
      'city': city,
      'areaRadiusKm': areaRadiusKm,
    };
  }
}