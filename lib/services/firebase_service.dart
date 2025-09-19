import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../models/senior.dart';
import '../models/event.dart';
import '../models/group.dart';
import '../models/volunteer.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseDatabase _database = FirebaseDatabase.instance;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  // Current user getter
  User? get currentUser => _auth.currentUser;
  String? get currentUserId => _auth.currentUser?.uid;

  // Authentication methods
  Future<void> signInWithPhoneNumber(String phoneNumber) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (PhoneAuthCredential credential) async {
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: (FirebaseAuthException e) {
        throw Exception('Verification failed: ${e.message}');
      },
      codeSent: (String verificationId, int? resendToken) {
        // Store verification ID for later use
      },
      codeAutoRetrievalTimeout: (String verificationId) {},
    );
  }

  Future<UserCredential> verifyOTP(String verificationId, String smsCode) async {
    PhoneAuthCredential credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    return await _auth.signInWithCredential(credential);
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Senior citizen data operations
  Future<void> saveSenior(Senior senior) async {
    if (currentUserId == null) throw Exception('User not authenticated');
    
    final ref = _database.ref('seniors').child(currentUserId!);
    await ref.set(senior.toJson());
  }

  Future<Senior?> getSenior(String? userId) async {
    userId ??= currentUserId;
    if (userId == null) return null;
    
    final ref = _database.ref('seniors').child(userId);
    final snapshot = await ref.get();
    
    if (snapshot.exists) {
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      data['id'] = userId;
      return Senior.fromJson(data);
    }
    return null;
  }

  Stream<Senior?> seniorStream(String? userId) {
    userId ??= currentUserId;
    if (userId == null) return Stream.value(null);
    
    final ref = _database.ref('seniors').child(userId);
    return ref.onValue.map((event) {
      if (event.snapshot.exists) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        data['id'] = userId;
        return Senior.fromJson(data);
      }
      return null;
    });
  }

  Future<void> updateSeniorProfile(Map<String, dynamic> updates) async {
    if (currentUserId == null) throw Exception('User not authenticated');
    
    final ref = _database.ref('seniors').child(currentUserId!);
    await ref.update(updates);
  }

  // Group operations
  Future<List<Group>> getGroupsForSenior(Senior senior) async {
    final ref = _database.ref('groups');
    final snapshot = await ref.get();
    
    if (!snapshot.exists) return [];
    
    final groups = <Group>[];
    for (final child in snapshot.children) {
      try {
        final data = Map<String, dynamic>.from(child.value as Map);
        data['id'] = child.key;
        final group = Group.fromJson(data);
        
        // Check if group matches senior's interests and location
        final hasCommonInterests = group.interestTags.any(
          (tag) => senior.likes.contains(tag)
        );
        final isInArea = group.distanceFromLocation(senior.location) <= group.area.areaRadiusKm;
        final isSameLanguage = group.language == senior.language;
        
        if (hasCommonInterests && isInArea && isSameLanguage) {
          groups.add(group);
        }
      } catch (e) {
        print('Error parsing group ${child.key}: $e');
      }
    }
    
    return groups;
  }

  Future<List<Group>> getJoinedGroups(List<String> groupIds) async {
    if (groupIds.isEmpty) return [];
    
    final groups = <Group>[];
    for (final groupId in groupIds) {
      final ref = _database.ref('groups').child(groupId);
      final snapshot = await ref.get();
      
      if (snapshot.exists) {
        try {
          final data = Map<String, dynamic>.from(snapshot.value as Map);
          data['id'] = groupId;
          groups.add(Group.fromJson(data));
        } catch (e) {
          print('Error parsing group $groupId: $e');
        }
      }
    }
    
    return groups;
  }

  Future<void> joinGroup(String groupId) async {
    if (currentUserId == null) throw Exception('User not authenticated');
    
    // Add user to group members
    final groupRef = _database.ref('groups').child(groupId).child('members').child(currentUserId!);
    await groupRef.set(true);
    
    // Add group to user's joined groups
    final userRef = _database.ref('seniors').child(currentUserId!).child('joinedGroups').child(groupId);
    await userRef.set(true);
  }

  Future<void> leaveGroup(String groupId) async {
    if (currentUserId == null) throw Exception('User not authenticated');
    
    // Remove user from group members
    final groupRef = _database.ref('groups').child(groupId).child('members').child(currentUserId!);
    await groupRef.remove();
    
    // Remove group from user's joined groups
    final userRef = _database.ref('seniors').child(currentUserId!).child('joinedGroups').child(groupId);
    await userRef.remove();
  }

  // Event operations
  Future<List<Event>> getEventsForGroups(List<String> groupIds) async {
    if (groupIds.isEmpty) return [];
    
    final ref = _database.ref('events');
    final snapshot = await ref.get();
    
    if (!snapshot.exists) return [];
    
    final events = <Event>[];
    for (final child in snapshot.children) {
      try {
        final data = Map<String, dynamic>.from(child.value as Map);
        data['id'] = child.key;
        final event = Event.fromJson(data);
        
        if (groupIds.contains(event.groupId)) {
          events.add(event);
        }
      } catch (e) {
        print('Error parsing event ${child.key}: $e');
      }
    }
    
    // Sort by start time
    events.sort((a, b) => a.startTime.compareTo(b.startTime));
    return events;
  }

  Future<void> rsvpToEvent(String eventId, String status) async {
    if (currentUserId == null) throw Exception('User not authenticated');
    
    // Update event attendees
    final eventRef = _database.ref('events').child(eventId).child('attendees').child(currentUserId!);
    await eventRef.set(status);
    
    // Update user's RSVP list
    final userRef = _database.ref('seniors').child(currentUserId!).child('eventsRSVP').child(eventId);
    await userRef.set(status);
  }

  // Volunteer operations
  Future<List<Volunteer>> getVolunteersInArea(String areaCode) async {
    final ref = _database.ref('volunteers');
    final snapshot = await ref.get();
    
    if (!snapshot.exists) return [];
    
    final volunteers = <Volunteer>[];
    for (final child in snapshot.children) {
      try {
        final data = Map<String, dynamic>.from(child.value as Map);
        data['id'] = child.key;
        final volunteer = Volunteer.fromJson(data);
        
        // Check if volunteer serves this area through their NGO
        final ngo = await getNGO(volunteer.ngoId);
        if (ngo != null && ngo.areaCode == areaCode && volunteer.isActive) {
          volunteers.add(volunteer);
        }
      } catch (e) {
        print('Error parsing volunteer ${child.key}: $e');
      }
    }
    
    return volunteers;
  }

  Future<NGO?> getNGO(String ngoId) async {
    final ref = _database.ref('ngos').child(ngoId);
    final snapshot = await ref.get();
    
    if (snapshot.exists) {
      try {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        data['id'] = ngoId;
        return NGO.fromJson(data);
      } catch (e) {
        print('Error parsing NGO $ngoId: $e');
      }
    }
    return null;
  }

  // Notification operations
  Future<void> setupNotifications() async {
    // Request permission
    NotificationSettings settings = await _messaging.requestPermission();
    
    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      // Get FCM token
      String? token = await _messaging.getToken();
      if (token != null && currentUserId != null) {
        // Save token to user profile
        final ref = _database.ref('seniors').child(currentUserId!).child('fcmToken');
        await ref.set(token);
      }
      
      // Listen for token refresh
      _messaging.onTokenRefresh.listen((newToken) async {
        if (currentUserId != null) {
          final ref = _database.ref('seniors').child(currentUserId!).child('fcmToken');
          await ref.set(newToken);
        }
      });
    }
  }

  Future<void> createNotification({
    required String to,
    required String type,
    required Map<String, dynamic> payload,
    required String language,
  }) async {
    final ref = _database.ref('notifications').push();
    await ref.set({
      'to': to,
      'type': type,
      'payload': payload,
      'lang': language,
      'createdAt': DateTime.now().millisecondsSinceEpoch,
      'sentVia': {
        'push': false,
        'whatsapp': false,
      },
    });
  }

  // Queue WhatsApp message
  Future<void> queueWhatsAppMessage({
    required String toPhone,
    required String template,
    required Map<String, String> params,
    required String language,
  }) async {
    final ref = _database.ref('whatsappQueue').push();
    await ref.set({
      'toPhone': toPhone,
      'template': template,
      'params': params,
      'lang': language,
      'status': 'queued',
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    });
  }
}