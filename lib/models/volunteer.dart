import 'package:hive/hive.dart';

part 'volunteer.g.dart';

@HiveType(typeId: 5)
class Volunteer extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String phone;

  @HiveField(3)
  String? photoUrl;

  @HiveField(4)
  String ngoId;

  @HiveField(5)
  List<String> specializations;

  @HiveField(6)
  String language;

  @HiveField(7)
  bool isActive;

  @HiveField(8)
  DateTime createdAt;

  Volunteer({
    required this.id,
    required this.name,
    required this.phone,
    this.photoUrl,
    required this.ngoId,
    required this.specializations,
    required this.language,
    this.isActive = true,
    required this.createdAt,
  });

  factory Volunteer.fromJson(Map<String, dynamic> json) {
    return Volunteer(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      photoUrl: json['photoUrl'],
      ngoId: json['ngoId'] ?? '',
      specializations: List<String>.from(json['specializations'] ?? []),
      language: json['language'] ?? 'hindi',
      isActive: json['isActive'] ?? true,
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt'] ?? DateTime.now().millisecondsSinceEpoch),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'photoUrl': photoUrl,
      'ngoId': ngoId,
      'specializations': specializations,
      'language': language,
      'isActive': isActive,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  String get specializationsText {
    if (specializations.isEmpty) return 'General Support';
    return specializations.take(2).map((s) => s.replaceAll('-', ' ')).join(', ');
  }

  Volunteer copyWith({
    String? id,
    String? name,
    String? phone,
    String? photoUrl,
    String? ngoId,
    List<String>? specializations,
    String? language,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return Volunteer(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      photoUrl: photoUrl ?? this.photoUrl,
      ngoId: ngoId ?? this.ngoId,
      specializations: specializations ?? this.specializations,
      language: language ?? this.language,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

@HiveType(typeId: 6)
class NGO extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String areaCode;

  @HiveField(3)
  String? description;

  @HiveField(4)
  String? contactEmail;

  @HiveField(5)
  String? contactPhone;

  @HiveField(6)
  List<String> volunteers;

  @HiveField(7)
  List<String> supportedLanguages;

  @HiveField(8)
  bool isActive;

  @HiveField(9)
  DateTime createdAt;

  NGO({
    required this.id,
    required this.name,
    required this.areaCode,
    this.description,
    this.contactEmail,
    this.contactPhone,
    required this.volunteers,
    required this.supportedLanguages,
    this.isActive = true,
    required this.createdAt,
  });

  factory NGO.fromJson(Map<String, dynamic> json) {
    return NGO(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      areaCode: json['areaCode'] ?? '',
      description: json['description'],
      contactEmail: json['contactEmail'],
      contactPhone: json['contactPhone'],
      volunteers: List<String>.from(json['volunteers']?.keys ?? []),
      supportedLanguages: List<String>.from(json['supportedLanguages'] ?? ['hindi']),
      isActive: json['isActive'] ?? true,
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt'] ?? DateTime.now().millisecondsSinceEpoch),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'areaCode': areaCode,
      'description': description,
      'contactEmail': contactEmail,
      'contactPhone': contactPhone,
      'volunteers': {for (var volunteer in volunteers) volunteer: true},
      'supportedLanguages': supportedLanguages,
      'isActive': isActive,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  String get volunteerCountText {
    if (volunteers.length == 1) return '1 volunteer';
    return '${volunteers.length} volunteers';
  }

  NGO copyWith({
    String? id,
    String? name,
    String? areaCode,
    String? description,
    String? contactEmail,
    String? contactPhone,
    List<String>? volunteers,
    List<String>? supportedLanguages,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return NGO(
      id: id ?? this.id,
      name: name ?? this.name,
      areaCode: areaCode ?? this.areaCode,
      description: description ?? this.description,
      contactEmail: contactEmail ?? this.contactEmail,
      contactPhone: contactPhone ?? this.contactPhone,
      volunteers: volunteers ?? this.volunteers,
      supportedLanguages: supportedLanguages ?? this.supportedLanguages,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class VolunteerSpecialization {
  static const List<String> available = [
    'digital-literacy',
    'health-support',
    'social-companionship',
    'transportation-help',
    'spiritual-guidance',
    'hobby-teaching',
    'emergency-assistance',
    'counseling',
    'exercise-guidance',
    'medication-reminders',
  ];

  static String getDisplayName(String specialization) {
    switch (specialization) {
      case 'digital-literacy':
        return 'Digital Literacy';
      case 'health-support':
        return 'Health Support';
      case 'social-companionship':
        return 'Social Companionship';
      case 'transportation-help':
        return 'Transportation Help';
      case 'spiritual-guidance':
        return 'Spiritual Guidance';
      case 'hobby-teaching':
        return 'Hobby Teaching';
      case 'emergency-assistance':
        return 'Emergency Assistance';
      case 'counseling':
        return 'Counseling';
      case 'exercise-guidance':
        return 'Exercise Guidance';
      case 'medication-reminders':
        return 'Medication Reminders';
      default:
        return specialization.replaceAll('-', ' ').split(' ').map((word) => 
            word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : word).join(' ');
    }
  }
}