import 'package:hive/hive.dart';
import 'senior.dart';

part 'group.g.dart';

@HiveType(typeId: 4)
class Group extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  List<String> interestTags;

  @HiveField(4)
  String language;

  @HiveField(5)
  Location area;

  @HiveField(6)
  List<String> members;

  @HiveField(7)
  String createdBy;

  @HiveField(8)
  List<String> suggestedEvents;

  @HiveField(9)
  DateTime createdAt;

  @HiveField(10)
  bool isActive;

  Group({
    required this.id,
    required this.title,
    required this.description,
    required this.interestTags,
    required this.language,
    required this.area,
    required this.members,
    required this.createdBy,
    required this.suggestedEvents,
    required this.createdAt,
    this.isActive = true,
  });

  factory Group.fromJson(Map<String, dynamic> json) {
    return Group(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      interestTags: List<String>.from(json['interestTags'] ?? []),
      language: json['language'] ?? 'hindi',
      area: Location.fromJson(json['area'] ?? {}),
      members: List<String>.from(json['members']?.keys ?? []),
      createdBy: json['createdBy'] ?? 'system',
      suggestedEvents: List<String>.from(json['suggestedEvents']?.keys ?? []),
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt'] ?? DateTime.now().millisecondsSinceEpoch),
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'interestTags': interestTags,
      'language': language,
      'area': area.toJson(),
      'members': {for (var member in members) member: true},
      'createdBy': createdBy,
      'suggestedEvents': {for (var event in suggestedEvents) event: true},
      'createdAt': createdAt.millisecondsSinceEpoch,
      'isActive': isActive,
    };
  }

  String get memberCountText {
    if (members.length == 1) return '1 member';
    return '${members.length} members';
  }

  String get interestTagsText {
    return interestTags.take(3).join(', ') + (interestTags.length > 3 ? '...' : '');
  }

  bool hasInterest(String interest) {
    return interestTags.any((tag) => tag.toLowerCase().contains(interest.toLowerCase()));
  }

  double distanceFromLocation(Location userLocation) {
    // Haversine formula for calculating distance
    const double earthRadiusKm = 6371.0;
    
    double lat1Rad = userLocation.lat * (3.14159265359 / 180);
    double lat2Rad = area.lat * (3.14159265359 / 180);
    double deltaLatRad = (area.lat - userLocation.lat) * (3.14159265359 / 180);
    double deltaLngRad = (area.lng - userLocation.lng) * (3.14159265359 / 180);

    double a = (deltaLatRad / 2).sin() * (deltaLatRad / 2).sin() +
        lat1Rad.cos() * lat2Rad.cos() *
        (deltaLngRad / 2).sin() * (deltaLngRad / 2).sin();
    double c = 2 * (a.sqrt()).atan2((1 - a).sqrt());

    return earthRadiusKm * c;
  }

  Group copyWith({
    String? id,
    String? title,
    String? description,
    List<String>? interestTags,
    String? language,
    Location? area,
    List<String>? members,
    String? createdBy,
    List<String>? suggestedEvents,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return Group(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      interestTags: interestTags ?? this.interestTags,
      language: language ?? this.language,
      area: area ?? this.area,
      members: members ?? this.members,
      createdBy: createdBy ?? this.createdBy,
      suggestedEvents: suggestedEvents ?? this.suggestedEvents,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
}

class InterestCategory {
  static const List<String> available = [
    'yoga',
    'temple-visits',
    'nature-walks',
    'reading',
    'music',
    'cooking',
    'gardening',
    'art',
    'storytelling',
    'meditation',
    'exercise',
    'social-gatherings',
    'cultural-events',
    'health-talks',
    'spiritual-discussions',
  ];

  static String getDisplayName(String interest) {
    switch (interest) {
      case 'yoga':
        return 'योग / Yoga';
      case 'temple-visits':
        return 'मंदिर यात्रा / Temple Visits';
      case 'nature-walks':
        return 'प्रकृति भ्रमण / Nature Walks';
      case 'reading':
        return 'वाचन / Reading';
      case 'music':
        return 'संगीत / Music';
      case 'cooking':
        return 'खाना बनाना / Cooking';
      case 'gardening':
        return 'बागवानी / Gardening';
      case 'art':
        return 'कला / Art';
      case 'storytelling':
        return 'कहानी सुनाना / Storytelling';
      case 'meditation':
        return 'ध्यान / Meditation';
      case 'exercise':
        return 'व्यायाम / Exercise';
      case 'social-gatherings':
        return 'सामाजिक मिलन / Social Gatherings';
      case 'cultural-events':
        return 'सांस्कृतिक कार्यक्रम / Cultural Events';
      case 'health-talks':
        return 'स्वास्थ्य चर्चा / Health Talks';
      case 'spiritual-discussions':
        return 'आध्यात्मिक चर्चा / Spiritual Discussions';
      default:
        return interest.replaceAll('-', ' ').split(' ').map((word) => 
            word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : word).join(' ');
    }
  }
}