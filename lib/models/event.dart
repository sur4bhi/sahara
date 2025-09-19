import 'package:hive/hive.dart';

part 'event.g.dart';

@HiveType(typeId: 2)
class Event extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  String groupId;

  @HiveField(4)
  DateTime startTime;

  @HiveField(5)
  DateTime endTime;

  @HiveField(6)
  EventLocation location;

  @HiveField(7)
  String language;

  @HiveField(8)
  String createdBy;

  @HiveField(9)
  Map<String, String> attendees;

  @HiveField(10)
  List<String> tags;

  @HiveField(11)
  DateTime createdAt;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.groupId,
    required this.startTime,
    required this.endTime,
    required this.location,
    required this.language,
    required this.createdBy,
    required this.attendees,
    required this.tags,
    required this.createdAt,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['desc'] ?? json['description'] ?? '',
      groupId: json['groupId'] ?? '',
      startTime: DateTime.fromMillisecondsSinceEpoch(json['startTime'] ?? 0),
      endTime: DateTime.fromMillisecondsSinceEpoch(json['endTime'] ?? 0),
      location: EventLocation.fromJson(json['location'] ?? {}),
      language: json['language'] ?? 'hindi',
      createdBy: json['createdBy'] ?? '',
      attendees: Map<String, String>.from(json['attendees'] ?? {}),
      tags: List<String>.from(json['tags'] ?? []),
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt'] ?? DateTime.now().millisecondsSinceEpoch),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'desc': description,
      'groupId': groupId,
      'startTime': startTime.millisecondsSinceEpoch,
      'endTime': endTime.millisecondsSinceEpoch,
      'location': location.toJson(),
      'language': language,
      'createdBy': createdBy,
      'attendees': attendees,
      'tags': tags,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  String get formattedStartTime {
    final hour = startTime.hour;
    final minute = startTime.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : hour == 0 ? 12 : hour;
    return '$displayHour:$minute $period';
  }

  String get formattedDate {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${startTime.day} ${months[startTime.month - 1]}';
  }

  bool get isToday {
    final now = DateTime.now();
    return startTime.year == now.year &&
           startTime.month == now.month &&
           startTime.day == now.day;
  }

  bool get isTomorrow {
    final tomorrow = DateTime.now().add(Duration(days: 1));
    return startTime.year == tomorrow.year &&
           startTime.month == tomorrow.month &&
           startTime.day == tomorrow.day;
  }

  String getAttendeeStatus(String userId) {
    return attendees[userId] ?? 'not_responded';
  }

  Event copyWith({
    String? id,
    String? title,
    String? description,
    String? groupId,
    DateTime? startTime,
    DateTime? endTime,
    EventLocation? location,
    String? language,
    String? createdBy,
    Map<String, String>? attendees,
    List<String>? tags,
    DateTime? createdAt,
  }) {
    return Event(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      groupId: groupId ?? this.groupId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      location: location ?? this.location,
      language: language ?? this.language,
      createdBy: createdBy ?? this.createdBy,
      attendees: attendees ?? this.attendees,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

@HiveType(typeId: 3)
class EventLocation extends HiveObject {
  @HiveField(0)
  double lat;

  @HiveField(1)
  double lng;

  @HiveField(2)
  String placeName;

  @HiveField(3)
  String? address;

  EventLocation({
    required this.lat,
    required this.lng,
    required this.placeName,
    this.address,
  });

  factory EventLocation.fromJson(Map<String, dynamic> json) {
    return EventLocation(
      lat: (json['lat'] ?? 0.0).toDouble(),
      lng: (json['lng'] ?? 0.0).toDouble(),
      placeName: json['placeName'] ?? '',
      address: json['address'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'lat': lat,
      'lng': lng,
      'placeName': placeName,
      'address': address,
    };
  }
}

enum RSVPStatus {
  accepted,
  maybe,
  declined,
  notResponded;

  static RSVPStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'accepted':
        return RSVPStatus.accepted;
      case 'maybe':
        return RSVPStatus.maybe;
      case 'declined':
        return RSVPStatus.declined;
      default:
        return RSVPStatus.notResponded;
    }
  }

  String get displayName {
    switch (this) {
      case RSVPStatus.accepted:
        return 'Going';
      case RSVPStatus.maybe:
        return 'Maybe';
      case RSVPStatus.declined:
        return 'Not Going';
      case RSVPStatus.notResponded:
        return 'Respond';
    }
  }
}