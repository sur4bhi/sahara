import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';

class SpeechService {
  static final SpeechService _instance = SpeechService._internal();
  factory SpeechService() => _instance;
  SpeechService._internal();

  final stt.SpeechToText _speechToText = stt.SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();
  
  bool _isListening = false;
  bool _isInitialized = false;
  String _currentLanguage = 'hi-IN'; // Default to Hindi (India)
  
  // Getters
  bool get isListening => _isListening;
  bool get isInitialized => _isInitialized;

  // Initialize speech services
  Future<bool> initialize({String language = 'hi-IN'}) async {
    try {
      // Request microphone permission
      final micPermission = await Permission.microphone.request();
      if (micPermission != PermissionStatus.granted) {
        return false;
      }

      // Initialize Speech-to-Text
      bool available = await _speechToText.initialize(
        onStatus: _onSpeechStatus,
        onError: _onSpeechError,
      );

      if (!available) {
        return false;
      }

      // Initialize Text-to-Speech
      await _setupTts(language);
      
      _currentLanguage = language;
      _isInitialized = true;
      return true;
    } catch (e) {
      print('Error initializing speech service: $e');
      return false;
    }
  }

  Future<void> _setupTts(String language) async {
    await _flutterTts.setLanguage(_getLanguageCode(language));
    await _flutterTts.setSpeechRate(0.6); // Slower for seniors
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);
    
    // Set voice if available
    List<dynamic> voices = await _flutterTts.getVoices;
    for (var voice in voices) {
      if (voice['locale'].toString().startsWith(_getLanguageCode(language))) {
        await _flutterTts.setVoice(voice);
        break;
      }
    }
  }

  String _getLanguageCode(String language) {
    switch (language) {
      case 'hindi':
        return 'hi-IN';
      case 'marathi':
        return 'mr-IN';
      case 'english':
        return 'en-IN';
      default:
        return 'hi-IN';
    }
  }

  // Speech-to-Text methods
  Future<void> startListening({
    required Function(String) onResult,
    Function(String)? onPartialResult,
    int listenFor = 30,
  }) async {
    if (!_isInitialized) {
      throw Exception('Speech service not initialized');
    }

    if (_isListening) {
      await stopListening();
    }

    _isListening = true;
    
    await _speechToText.listen(
      onResult: (result) {
        final recognizedText = result.recognizedWords;
        if (result.finalResult) {
          onResult(recognizedText);
          _isListening = false;
        } else {
          onPartialResult?.call(recognizedText);
        }
      },
      listenFor: Duration(seconds: listenFor),
      localeId: _currentLanguage,
      partialResults: onPartialResult != null,
      cancelOnError: true,
      listenMode: stt.ListenMode.confirmation,
    );
  }

  Future<void> stopListening() async {
    if (_isListening) {
      await _speechToText.stop();
      _isListening = false;
    }
  }

  void _onSpeechStatus(String status) {
    print('Speech status: $status');
    if (status == 'done' || status == 'notListening') {
      _isListening = false;
    }
  }

  void _onSpeechError(dynamic error) {
    print('Speech error: $error');
    _isListening = false;
  }

  // Text-to-Speech methods
  Future<void> speak(String text, {String? language}) async {
    if (!_isInitialized) {
      throw Exception('Speech service not initialized');
    }

    // Stop any current speech
    await _flutterTts.stop();

    // Change language if specified
    if (language != null && language != _currentLanguage) {
      await _flutterTts.setLanguage(_getLanguageCode(language));
    }

    await _flutterTts.speak(text);
  }

  Future<void> stopSpeaking() async {
    await _flutterTts.stop();
  }

  Future<bool> isSpeaking() async {
    return await _flutterTts.isSpeaking;
  }

  // Voice command processing
  String? processVoiceCommand(String recognizedText, String language) {
    final text = recognizedText.toLowerCase().trim();
    
    if (language == 'hindi' || language == 'hi-IN') {
      return _processHindiCommands(text);
    } else if (language == 'marathi' || language == 'mr-IN') {
      return _processMarathiCommands(text);
    } else {
      return _processEnglishCommands(text);
    }
  }

  String? _processHindiCommands(String text) {
    // Hindi voice commands
    if (text.contains('इवेंट') || text.contains('कार्यक्रम') || text.contains('event')) {
      return 'find_events';
    } else if (text.contains('स्वयंसेवक') || text.contains('volunteer') || text.contains('कॉल')) {
      return 'call_volunteer';
    } else if (text.contains('समूह') || text.contains('group')) {
      return 'show_groups';
    } else if (text.contains('याद दिलाना') || text.contains('reminder')) {
      return 'show_reminders';
    } else if (text.contains('प्रोफाइल') || text.contains('profile')) {
      return 'show_profile';
    } else if (text.contains('सेटिंग') || text.contains('setting')) {
      return 'show_settings';
    }
    return null;
  }

  String? _processMarathiCommands(String text) {
    // Marathi voice commands
    if (text.contains('कार्यक्रम') || text.contains('event')) {
      return 'find_events';
    } else if (text.contains('स्वयंसेवक') || text.contains('volunteer') || text.contains('कॉल')) {
      return 'call_volunteer';
    } else if (text.contains('गट') || text.contains('group')) {
      return 'show_groups';
    } else if (text.contains('आठवण') || text.contains('reminder')) {
      return 'show_reminders';
    } else if (text.contains('प्रोफाइल') || text.contains('profile')) {
      return 'show_profile';
    } else if (text.contains('सेटिंग') || text.contains('setting')) {
      return 'show_settings';
    }
    return null;
  }

  String? _processEnglishCommands(String text) {
    // English voice commands
    if (text.contains('event') || text.contains('activity')) {
      return 'find_events';
    } else if (text.contains('volunteer') || text.contains('call') || text.contains('help')) {
      return 'call_volunteer';
    } else if (text.contains('group') || text.contains('community')) {
      return 'show_groups';
    } else if (text.contains('reminder') || text.contains('notification')) {
      return 'show_reminders';
    } else if (text.contains('profile') || text.contains('account')) {
      return 'show_profile';
    } else if (text.contains('setting') || text.contains('option')) {
      return 'show_settings';
    }
    return null;
  }

  // Language management
  Future<void> changeLanguage(String language) async {
    if (!_isInitialized) return;
    
    _currentLanguage = _getLanguageCode(language);
    await _setupTts(_currentLanguage);
  }

  // Get available locales for speech recognition
  Future<List<stt.LocaleName>> getAvailableLocales() async {
    if (!_isInitialized) return [];
    return await _speechToText.locales();
  }

  // Cleanup
  Future<void> dispose() async {
    await stopListening();
    await stopSpeaking();
    _isInitialized = false;
  }

  // Helper method to announce screen changes for accessibility
  Future<void> announceScreenChange(String screenName, String language) async {
    final announcements = {
      'hindi': {
        'home': 'मुख्य पृष्ठ खुला है',
        'events': 'कार्यक्रम सूची खुली है',
        'groups': 'समूह सूची खुली है',
        'profile': 'प्रोफाइल पृष्ठ खुला है',
        'settings': 'सेटिंग पृष्ठ खुला है',
      },
      'marathi': {
        'home': 'मुख्य पान उघडले आहे',
        'events': 'कार्यक्रम यादी उघडली आहे',
        'groups': 'गट यादी उघडली आहे',
        'profile': 'प्रोफाइल पान उघडले आहे',
        'settings': 'सेटिंग पान उघडले आहे',
      },
      'english': {
        'home': 'Home screen opened',
        'events': 'Events list opened',
        'groups': 'Groups list opened',
        'profile': 'Profile screen opened',
        'settings': 'Settings screen opened',
      },
    };

    final announcement = announcements[language]?[screenName];
    if (announcement != null) {
      await speak(announcement, language: language);
    }
  }
}