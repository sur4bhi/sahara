import 'dart:async';
import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/senior.dart';
import '../models/event.dart';
import '../models/group.dart';
import '../models/volunteer.dart';

class OfflineService {
  static final OfflineService _instance = OfflineService._internal();
  factory OfflineService() => _instance;
  OfflineService._internal();

  static const String _seniorBoxName = 'seniors';
  static const String _eventsBoxName = 'events';
  static const String _groupsBoxName = 'groups';
  static const String _volunteersBoxName = 'volunteers';
  static const String _actionsQueueBoxName = 'actions_queue';

  Box<Senior>? _seniorBox;
  Box<Event>? _eventsBox;
  Box<Group>? _groupsBox;
  Box<Volunteer>? _volunteersBox;
  Box<Map>? _actionsQueueBox;

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<ConnectivityResult>? _connectivitySubscription;
  
  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  // Initialize offline storage
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Register Hive adapters if not already registered
      if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(SeniorAdapter());
      if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(LocationAdapter());
      if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(EventAdapter());
      if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(EventLocationAdapter());
      if (!Hive.isAdapterRegistered(4)) Hive.registerAdapter(GroupAdapter());
      if (!Hive.isAdapterRegistered(5)) Hive.registerAdapter(VolunteerAdapter());
      if (!Hive.isAdapterRegistered(6)) Hive.registerAdapter(NGOAdapter());

      // Open boxes
      _seniorBox = await Hive.openBox<Senior>(_seniorBoxName);
      _eventsBox = await Hive.openBox<Event>(_eventsBoxName);
      _groupsBox = await Hive.openBox<Group>(_groupsBoxName);
      _volunteersBox = await Hive.openBox<Volunteer>(_volunteersBoxName);
      _actionsQueueBox = await Hive.openBox<Map>(_actionsQueueBoxName);

      _isInitialized = true;

      // Start listening for connectivity changes
      _startConnectivityListener();
    } catch (e) {
      print('Error initializing offline service: $e');
    }
  }

  void _startConnectivityListener() {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      (ConnectivityResult result) {
        if (result != ConnectivityResult.none) {
          _processOfflineActions();
        }
      },
    );
  }

  // Check if device is online
  Future<bool> isOnline() async {
    final connectivityResult = await _connectivity.checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  // Senior profile operations
  Future<void> cacheSenior(Senior senior) async {
    await _seniorBox?.put(senior.id, senior);
  }

  Senior? getCachedSenior(String id) {
    return _seniorBox?.get(id);
  }

  // Events operations
  Future<void> cacheEvents(List<Event> events) async {
    for (final event in events) {
      await _eventsBox?.put(event.id, event);
    }
  }

  List<Event> getCachedEvents() {
    return _eventsBox?.values.toList() ?? [];
  }

  Event? getCachedEvent(String id) {
    return _eventsBox?.get(id);
  }

  // Groups operations
  Future<void> cacheGroups(List<Group> groups) async {
    for (final group in groups) {
      await _groupsBox?.put(group.id, group);
    }
  }

  List<Group> getCachedGroups() {
    return _groupsBox?.values.toList() ?? [];
  }

  Group? getCachedGroup(String id) {
    return _groupsBox?.get(id);
  }

  // Volunteers operations
  Future<void> cacheVolunteers(List<Volunteer> volunteers) async {
    for (final volunteer in volunteers) {
      await _volunteersBox?.put(volunteer.id, volunteer);
    }
  }

  List<Volunteer> getCachedVolunteers() {
    return _volunteersBox?.values.toList() ?? [];
  }

  // Offline actions queue
  Future<void> queueAction(Map<String, dynamic> action) async {
    final actionId = DateTime.now().millisecondsSinceEpoch.toString();
    action['id'] = actionId;
    action['timestamp'] = DateTime.now().toIso8601String();
    action['synced'] = false;
    
    await _actionsQueueBox?.put(actionId, action);
  }

  Future<void> queueRSVPAction(String eventId, String status) async {
    await queueAction({
      'type': 'rsvp_event',
      'eventId': eventId,
      'status': status,
    });
  }

  Future<void> queueJoinGroupAction(String groupId) async {
    await queueAction({
      'type': 'join_group',
      'groupId': groupId,
    });
  }

  Future<void> queueLeaveGroupAction(String groupId) async {
    await queueAction({
      'type': 'leave_group',
      'groupId': groupId,
    });
  }

  Future<void> queueProfileUpdateAction(Map<String, dynamic> updates) async {
    await queueAction({
      'type': 'update_profile',
      'updates': updates,
    });
  }

  // Process offline actions when online
  Future<void> _processOfflineActions() async {
    if (_actionsQueueBox == null) return;

    final pendingActions = _actionsQueueBox!.values
        .where((action) => action['synced'] != true)
        .toList();

    for (final action in pendingActions) {
      try {
        await _processAction(action);
        
        // Mark as synced
        action['synced'] = true;
        await _actionsQueueBox!.put(action['id'], action);
      } catch (e) {
        print('Error processing offline action: $e');
        // Keep the action in queue to retry later
      }
    }

    // Clean up old synced actions (older than 7 days)
    await _cleanupOldActions();
  }

  Future<void> _processAction(Map<String, dynamic> action) async {
    // Here you would integrate with your FirebaseService
    // For now, this is a placeholder that shows the structure
    
    switch (action['type']) {
      case 'rsvp_event':
        print('Processing RSVP: ${action['eventId']} -> ${action['status']}');
        // await firebaseService.rsvpToEvent(action['eventId'], action['status']);
        break;
        
      case 'join_group':
        print('Processing join group: ${action['groupId']}');
        // await firebaseService.joinGroup(action['groupId']);
        break;
        
      case 'leave_group':
        print('Processing leave group: ${action['groupId']}');
        // await firebaseService.leaveGroup(action['groupId']);
        break;
        
      case 'update_profile':
        print('Processing profile update: ${action['updates']}');
        // await firebaseService.updateSeniorProfile(action['updates']);
        break;
        
      default:
        print('Unknown action type: ${action['type']}');
    }
  }

  Future<void> _cleanupOldActions() async {
    if (_actionsQueueBox == null) return;

    final sevenDaysAgo = DateTime.now().subtract(Duration(days: 7));
    final actionsToDelete = <String>[];

    for (final key in _actionsQueueBox!.keys) {
      final action = _actionsQueueBox!.get(key);
      if (action != null) {
        final timestamp = DateTime.tryParse(action['timestamp'] ?? '');
        if (timestamp != null && 
            action['synced'] == true && 
            timestamp.isBefore(sevenDaysAgo)) {
          actionsToDelete.add(key.toString());
        }
      }
    }

    for (final key in actionsToDelete) {
      await _actionsQueueBox!.delete(key);
    }
  }

  // Get pending actions count for UI
  int getPendingActionsCount() {
    if (_actionsQueueBox == null) return 0;
    
    return _actionsQueueBox!.values
        .where((action) => action['synced'] != true)
        .length;
  }

  // Force sync all pending actions (for manual sync button)
  Future<void> forceSyncPendingActions() async {
    if (await isOnline()) {
      await _processOfflineActions();
    }
  }

  // Clear all cached data (for logout or reset)
  Future<void> clearAllCache() async {
    await _seniorBox?.clear();
    await _eventsBox?.clear();
    await _groupsBox?.clear();
    await _volunteersBox?.clear();
    await _actionsQueueBox?.clear();
  }

  // Get cache info for debugging
  Map<String, int> getCacheInfo() {
    return {
      'seniors': _seniorBox?.length ?? 0,
      'events': _eventsBox?.length ?? 0,
      'groups': _groupsBox?.length ?? 0,
      'volunteers': _volunteersBox?.length ?? 0,
      'pending_actions': getPendingActionsCount(),
    };
  }

  // Dispose method
  Future<void> dispose() async {
    await _connectivitySubscription?.cancel();
    await _seniorBox?.close();
    await _eventsBox?.close();
    await _groupsBox?.close();
    await _volunteersBox?.close();
    await _actionsQueueBox?.close();
    _isInitialized = false;
  }

  // Search cached events by title or description
  List<Event> searchCachedEvents(String query) {
    final allEvents = getCachedEvents();
    if (query.isEmpty) return allEvents;

    return allEvents.where((event) {
      return event.title.toLowerCase().contains(query.toLowerCase()) ||
             event.description.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  // Get cached events by date range
  List<Event> getCachedEventsByDateRange(DateTime start, DateTime end) {
    return getCachedEvents().where((event) {
      return event.startTime.isAfter(start) && event.startTime.isBefore(end);
    }).toList();
  }

  // Get cached events for specific group
  List<Event> getCachedEventsForGroup(String groupId) {
    return getCachedEvents().where((event) => event.groupId == groupId).toList();
  }

  // Get cached groups by interests
  List<Group> getCachedGroupsByInterests(List<String> interests) {
    return getCachedGroups().where((group) {
      return group.interestTags.any((tag) => interests.contains(tag));
    }).toList();
  }
}