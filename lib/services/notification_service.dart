import 'dart:async';
import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'speech_service.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final SpeechService _speechService = SpeechService();
  
  String? _fcmToken;
  bool _isInitialized = false;
  String _preferredLanguage = 'hindi';
  
  // Getters
  String? get fcmToken => _fcmToken;
  bool get isInitialized => _isInitialized;

  // Initialize notification service
  Future<void> initialize({String language = 'hindi'}) async {
    if (_isInitialized) return;

    _preferredLanguage = language;

    try {
      // Request notification permissions
      NotificationSettings settings = await _messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      if (settings.authorizationStatus != AuthorizationStatus.authorized) {
        print('User declined or has not accepted permission for notifications');
        return;
      }

      // Get FCM token
      _fcmToken = await _messaging.getToken();
      print('FCM Token: $_fcmToken');

      // Save token to preferences
      if (_fcmToken != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('fcm_token', _fcmToken!);
      }

      // Set up message handlers
      _setupMessageHandlers();

      // Listen for token refresh
      _messaging.onTokenRefresh.listen((newToken) async {
        _fcmToken = newToken;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('fcm_token', newToken);
        // TODO: Update token on server
        print('FCM Token refreshed: $newToken');
      });

      _isInitialized = true;
    } catch (e) {
      print('Error initializing notification service: $e');
    }
  }

  void _setupMessageHandlers() {
    // Handle messages when app is in foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _handleForegroundMessage(message);
    });

    // Handle notification taps when app is in background
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleNotificationTap(message);
    });

    // Handle notification when app is terminated
    _handleTerminatedAppNotification();
  }

  Future<void> _handleTerminatedAppNotification() async {
    RemoteMessage? initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationTap(initialMessage);
    }
  }

  void _handleForegroundMessage(RemoteMessage message) {
    print('Received foreground message: ${message.messageId}');
    
    // Show in-app notification and speak the message
    _showInAppNotification(message);
    _speakNotification(message);
  }

  void _handleNotificationTap(RemoteMessage message) {
    print('Notification tapped: ${message.messageId}');
    
    // Handle navigation based on notification data
    final data = message.data;
    final type = data['type'];
    
    switch (type) {
      case 'event_reminder':
        // Navigate to event detail
        final eventId = data['eventId'];
        if (eventId != null) {
          // TODO: Navigate to event detail screen
          print('Navigate to event: $eventId');
        }
        break;
        
      case 'group_update':
        // Navigate to group detail
        final groupId = data['groupId'];
        if (groupId != null) {
          // TODO: Navigate to group detail screen
          print('Navigate to group: $groupId');
        }
        break;
        
      case 'volunteer_message':
        // Navigate to volunteers screen
        print('Navigate to volunteers screen');
        break;
        
      default:
        // Navigate to home screen
        print('Navigate to home screen');
    }
  }

  void _showInAppNotification(RemoteMessage message) {
    // This would show a custom in-app notification
    // For now, we'll just print the details
    print('In-app notification: ${message.notification?.title}');
    print('Body: ${message.notification?.body}');
  }

  Future<void> _speakNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    // Create a senior-friendly announcement
    final title = notification.title ?? 'नई सूचना';
    final body = notification.body ?? '';
    
    String announcement;
    switch (_preferredLanguage) {
      case 'marathi':
        announcement = 'नवीन संदेश: $title. $body';
        break;
      case 'english':
        announcement = 'New message: $title. $body';
        break;
      default:
        announcement = 'नई सूचना: $title। $body';
    }

    await _speechService.speak(announcement, language: _preferredLanguage);
  }

  // Create local notification templates for different scenarios
  Map<String, String> getNotificationTemplate(String type, Map<String, String> params) {
    final templates = {
      'hindi': {
        'event_reminder': 'कार्यक्रम याद दिलाना: {eventName} {time} बजे {location} में।',
        'event_starting': '{eventName} कार्यक्रम 15 मिनट में शुरू हो रहा है।',
        'group_welcome': 'स्वागत है! आप {groupName} समूह में शामिल हो गए हैं।',
        'volunteer_available': 'स्वयंसेवक {volunteerName} आपकी मदद के लिए उपलब्ध है।',
        'emergency_response': 'आपका आपातकालीन संदेश भेज दिया गया है। जल्दी मदद मिलेगी।',
      },
      'marathi': {
        'event_reminder': 'कार्यक्रम आठवण: {eventName} {time} वाजता {location} येथे।',
        'event_starting': '{eventName} कार्यक्रम 15 मिनिटांत सुरू होत आहे।',
        'group_welcome': 'स्वागत आहे! तुम्ही {groupName} गटात सामील झाला आहात।',
        'volunteer_available': 'स्वयंसेवक {volunteerName} तुमच्या मदतीसाठी उपलब्ध आहे।',
        'emergency_response': 'तुमचा आणीबाणी संदेश पाठवला आहे। लवकर मदत मिळेल।',
      },
      'english': {
        'event_reminder': 'Event Reminder: {eventName} at {time} in {location}.',
        'event_starting': '{eventName} event is starting in 15 minutes.',
        'group_welcome': 'Welcome! You have joined the {groupName} group.',
        'volunteer_available': 'Volunteer {volunteerName} is available to help you.',
        'emergency_response': 'Your emergency message has been sent. Help will arrive soon.',
      },
    };

    final languageTemplates = templates[_preferredLanguage] ?? templates['hindi']!;
    final template = languageTemplates[type] ?? languageTemplates['event_reminder']!;
    
    String message = template;
    params.forEach((key, value) {
      message = message.replaceAll('{$key}', value);
    });

    return {
      'title': _getNotificationTitle(type),
      'body': message,
    };
  }

  String _getNotificationTitle(String type) {
    final titles = {
      'hindi': {
        'event_reminder': 'कार्यक्रम याद दिलाना',
        'event_starting': 'कार्यक्रम शुरू हो रहा है',
        'group_welcome': 'समूह में स्वागत',
        'volunteer_available': 'स्वयंसेवक उपलब्ध',
        'emergency_response': 'आपातकालीन सहायता',
      },
      'marathi': {
        'event_reminder': 'कार्यक्रम आठवण',
        'event_starting': 'कार्यक्रम सुरू होत आहे',
        'group_welcome': 'गटात स्वागत',
        'volunteer_available': 'स्वयंसेवक उपलब्ध',
        'emergency_response': 'आणीबाणी मदत',
      },
      'english': {
        'event_reminder': 'Event Reminder',
        'event_starting': 'Event Starting',
        'group_welcome': 'Welcome to Group',
        'volunteer_available': 'Volunteer Available',
        'emergency_response': 'Emergency Help',
      },
    };

    final languageTitles = titles[_preferredLanguage] ?? titles['hindi']!;
    return languageTitles[type] ?? 'सूचना';
  }

  // WhatsApp integration methods
  Future<void> sendWhatsAppMessage(String phoneNumber, String message) async {
    try {
      // Format phone number (remove +91 if present, add it back)
      String cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
      if (cleanNumber.startsWith('91') && cleanNumber.length == 12) {
        cleanNumber = cleanNumber.substring(2);
      }
      
      final whatsappUrl = 'https://wa.me/91$cleanNumber?text=${Uri.encodeComponent(message)}';
      
      if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
        await launchUrl(Uri.parse(whatsappUrl));
      } else {
        throw Exception('Could not launch WhatsApp');
      }
    } catch (e) {
      print('Error sending WhatsApp message: $e');
    }
  }

  Future<void> sendEmergencyWhatsApp(String phoneNumber) async {
    final emergencyMessage = _getEmergencyMessage();
    await sendWhatsAppMessage(phoneNumber, emergencyMessage);
  }

  String _getEmergencyMessage() {
    switch (_preferredLanguage) {
      case 'marathi':
        return 'आणीबाणी! मला मदतीची गरज आहे. कृपया लवकर संपर्क साधा.';
      case 'english':
        return 'Emergency! I need help. Please contact me urgently.';
      default:
        return 'आपातकाल! मुझे मदद की जरूरत है। कृपया तुरंत संपर्क करें।';
    }
  }

  // Schedule local notifications
  Future<void> scheduleEventReminder({
    required String eventId,
    required String eventName,
    required DateTime eventTime,
    required String location,
  }) async {
    // This would integrate with local notifications plugin
    // For now, we'll prepare the notification data
    
    final reminderTime = eventTime.subtract(Duration(hours: 2)); // 2 hours before
    final quickReminderTime = eventTime.subtract(Duration(minutes: 15)); // 15 minutes before
    
    final notificationData = getNotificationTemplate('event_reminder', {
      'eventName': eventName,
      'time': '${eventTime.hour}:${eventTime.minute.toString().padLeft(2, '0')}',
      'location': location,
    });

    print('Schedule notification for $reminderTime: ${notificationData['body']}');
    print('Schedule quick reminder for $quickReminderTime');
  }

  // Update language preference
  Future<void> updateLanguage(String language) async {
    _preferredLanguage = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('notification_language', language);
  }

  // Get saved language preference
  Future<String> getSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('notification_language') ?? 'hindi';
  }

  // Check notification permissions
  Future<bool> hasNotificationPermission() async {
    NotificationSettings settings = await _messaging.getNotificationSettings();
    return settings.authorizationStatus == AuthorizationStatus.authorized;
  }

  // Request notification permissions again
  Future<bool> requestNotificationPermission() async {
    NotificationSettings settings = await _messaging.requestPermission();
    return settings.authorizationStatus == AuthorizationStatus.authorized;
  }

  // Get notification settings info for UI
  Future<Map<String, dynamic>> getNotificationInfo() async {
    final settings = await _messaging.getNotificationSettings();
    return {
      'authorized': settings.authorizationStatus == AuthorizationStatus.authorized,
      'alert': settings.alert == AppleNotificationSetting.enabled,
      'badge': settings.badge == AppleNotificationSetting.enabled,
      'sound': settings.sound == AppleNotificationSetting.enabled,
      'fcm_token': _fcmToken,
      'language': _preferredLanguage,
    };
  }

  // Clear all notifications
  Future<void> clearAllNotifications() async {
    // This would clear all local notifications
    print('Clearing all notifications');
  }

  // Subscribe to topics (for group notifications)
  Future<void> subscribeToGroupTopic(String groupId) async {
    try {
      await _messaging.subscribeToTopic('group_$groupId');
      print('Subscribed to group topic: group_$groupId');
    } catch (e) {
      print('Error subscribing to group topic: $e');
    }
  }

  // Unsubscribe from topics
  Future<void> unsubscribeFromGroupTopic(String groupId) async {
    try {
      await _messaging.unsubscribeFromTopic('group_$groupId');
      print('Unsubscribed from group topic: group_$groupId');
    } catch (e) {
      print('Error unsubscribing from group topic: $e');
    }
  }

  // Background message handler (static method required by Firebase)
  static Future<void> backgroundMessageHandler(RemoteMessage message) async {
    print('Background message received: ${message.messageId}');
    
    // Handle background notification logic here
    // Note: You can't use UI operations in background handler
  }

  // Dispose method
  Future<void> dispose() async {
    // Clean up resources
    _isInitialized = false;
  }
}