import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../services/speech_service.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final SpeechService _speechService = SpeechService();
  String _currentLanguage = 'hindi';
  
  // Settings state
  bool _notificationsEnabled = true;
  bool _voiceEnabled = true;
  bool _hapticFeedback = true;
  bool _highContrast = false;
  double _textSize = 1.0; // 1.0 is normal, 1.5 is large
  double _voiceSpeed = 1.0;

  @override
  void initState() {
    super.initState();
    _loadUserLanguage();
    _speakWelcomeMessage();
  }

  void _loadUserLanguage() {
    final senior = ref.read(seniorProfileProvider);
    if (senior != null) {
      setState(() {
        _currentLanguage = senior.preferredLanguage;
      });
    }
  }

  void _speakWelcomeMessage() async {
    await _speechService.speak(
      _currentLanguage == 'hindi' 
          ? 'सेटिंग्स और वरीयताएं। यहां आप ऐप को अपने अनुसार बना सकते हैं।'
          : 'Settings and preferences. Here you can customize the app according to your needs.',
      language: _currentLanguage,
    );
  }

  void _changeLanguage() async {
    final languages = ['hindi', 'english', 'marathi'];
    final languageNames = ['हिंदी', 'English', 'मराठी'];
    
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'भाषा चुनें / Select Language',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 20),
            ...languages.asMap().entries.map((entry) {
              int index = entry.key;
              String lang = entry.value;
              return SeniorListTile(
                leadingIcon: Icons.language,
                title: languageNames[index],
                onTap: () {
                  setState(() {
                    _currentLanguage = lang;
                  });
                  Navigator.pop(context);
                  _speechService.speak(
                    lang == 'hindi' ? 'हिंदी चुनी गई' :
                    lang == 'english' ? 'English selected' : 'मराठी चुनली',
                    language: lang,
                  );
                },
                iconColor: _currentLanguage == lang ? AppTheme.successColor : AppTheme.textSecondary,
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  void _testVoiceSpeed() async {
    await _speechService.speak(
      _currentLanguage == 'hindi'
          ? 'यह आवाज़ की गति का परीक्षण है। क्या यह सही लग रहा है?'
          : 'This is a voice speed test. Does this sound right to you?',
      language: _currentLanguage,
    );
  }

  void _showAbout() {
    SeniorDialogs.showSuccess(
      context,
      title: _currentLanguage == 'hindi' ? 'ऐप के बारे में' : 'About App',
      message: _currentLanguage == 'hindi'
          ? 'सीनियर कम्युनिटी ऐप v1.0\n\nबुजुर्गों के लिए विशेष रूप से डिज़ाइन किया गया। वॉइस सपोर्ट और आसान नेविगेशन के साथ।'
          : 'Senior Community App v1.0\n\nSpecially designed for seniors. With voice support and easy navigation.',
      language: _currentLanguage,
    );
  }

  void _clearCache() async {
    final confirmed = await SeniorDialogs.showConfirmation(
      context,
      title: _currentLanguage == 'hindi' ? 'कैश साफ़ करें' : 'Clear Cache',
      message: _currentLanguage == 'hindi'
          ? 'क्या आप ऐप का कैश डेटा साफ़ करना चाहते हैं? इससे ऐप तेज़ हो सकता है।'
          : 'Do you want to clear app cache data? This might make the app faster.',
      confirmText: _currentLanguage == 'hindi' ? 'हाँ, साफ़ करें' : 'Yes, Clear',
      cancelText: _currentLanguage == 'hindi' ? 'रद्द करें' : 'Cancel',
      language: _currentLanguage,
    );

    if (confirmed) {
      // Simulate cache clearing
      await Future.delayed(Duration(seconds: 2));
      SeniorDialogs.showSuccess(
        context,
        title: _currentLanguage == 'hindi' ? 'सफल' : 'Success',
        message: _currentLanguage == 'hindi'
            ? 'कैश सफलतापूर्वक साफ़ किया गया।'
            : 'Cache cleared successfully.',
        language: _currentLanguage,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentLanguage == 'hindi' ? 'सेटिंग्स' : 'Settings',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Language Settings
            Text(
              _currentLanguage == 'hindi' ? 'भाषा सेटिंग्स' : 'Language Settings',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 16),
            SeniorCard(
              child: Column(
                children: [
                  SeniorListTile(
                    leadingIcon: Icons.language,
                    title: _currentLanguage == 'hindi' ? 'भाषा बदलें' : 'Change Language',
                    subtitle: _currentLanguage == 'hindi' ? 'हिंदी' : 
                             _currentLanguage == 'english' ? 'English' : 'मराठी',
                    onTap: _changeLanguage,
                    iconColor: AppTheme.accentColor,
                    voiceText: _currentLanguage == 'hindi' ? 'भाषा बदलने के लिए दबाएं' : 'Press to change language',
                    language: _currentLanguage,
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),

            // Voice & Sound Settings
            Text(
              _currentLanguage == 'hindi' ? 'आवाज़ और ध्वनि' : 'Voice & Sound',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 16),
            SeniorCard(
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text(
                      _currentLanguage == 'hindi' ? 'आवाज़ सक्रिय करें' : 'Enable Voice',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      _currentLanguage == 'hindi'
                          ? 'बटन दबाने पर आवाज़ सुनाई देगी'
                          : 'Voice feedback when pressing buttons',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    value: _voiceEnabled,
                    onChanged: (value) {
                      setState(() {
                        _voiceEnabled = value;
                      });
                      if (value) {
                        _speechService.speak(
                          _currentLanguage == 'hindi' ? 'आवाज़ चालू की गई' : 'Voice enabled',
                          language: _currentLanguage,
                        );
                      }
                    },
                    activeColor: AppTheme.successColor,
                  ),
                  
                  ListTile(
                    leading: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppTheme.accentColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.speed,
                        size: 28,
                        color: AppTheme.accentColor,
                      ),
                    ),
                    title: Text(
                      _currentLanguage == 'hindi' ? 'आवाज़ की गति' : 'Voice Speed',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _voiceSpeed == 0.5 ? (_currentLanguage == 'hindi' ? 'धीमी' : 'Slow') :
                          _voiceSpeed == 1.0 ? (_currentLanguage == 'hindi' ? 'सामान्य' : 'Normal') :
                          (_currentLanguage == 'hindi' ? 'तेज़' : 'Fast'),
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        SizedBox(height: 8),
                        Slider(
                          value: _voiceSpeed,
                          min: 0.5,
                          max: 1.5,
                          divisions: 2,
                          activeColor: AppTheme.accentColor,
                          onChanged: (value) {
                            setState(() {
                              _voiceSpeed = value;
                            });
                          },
                          onChangeEnd: (value) => _testVoiceSpeed(),
                        ),
                      ],
                    ),
                  ),
                  
                  SeniorListTile(
                    leadingIcon: Icons.volume_up,
                    title: _currentLanguage == 'hindi' ? 'आवाज़ टेस्ट करें' : 'Test Voice',
                    subtitle: _currentLanguage == 'hindi' 
                        ? 'आवाज़ की गुणवत्ता जांचें'
                        : 'Check voice quality',
                    onTap: _testVoiceSpeed,
                    iconColor: AppTheme.accentColor,
                    voiceText: _currentLanguage == 'hindi' ? 'आवाज़ टेस्ट करने के लिए दबाएं' : 'Press to test voice',
                    language: _currentLanguage,
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),

            // Accessibility Settings
            Text(
              _currentLanguage == 'hindi' ? 'पहुंच सेटिंग्स' : 'Accessibility',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 16),
            SeniorCard(
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text(
                      _currentLanguage == 'hindi' ? 'स्पर्श प्रतिक्रिया' : 'Haptic Feedback',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      _currentLanguage == 'hindi'
                          ? 'बटन दबाने पर कंपन होगी'
                          : 'Vibration when pressing buttons',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    value: _hapticFeedback,
                    onChanged: (value) {
                      setState(() {
                        _hapticFeedback = value;
                      });
                      _speechService.speak(
                        _currentLanguage == 'hindi'
                            ? value ? 'स्पर्श प्रतिक्रिया चालू की गई' : 'स्पर्श प्रतिक्रिया बंद की गई'
                            : value ? 'Haptic feedback enabled' : 'Haptic feedback disabled',
                        language: _currentLanguage,
                      );
                    },
                    activeColor: AppTheme.successColor,
                  ),
                  
                  ListTile(
                    leading: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.text_fields,
                        size: 28,
                        color: Colors.blue,
                      ),
                    ),
                    title: Text(
                      _currentLanguage == 'hindi' ? 'टेक्स्ट का आकार' : 'Text Size',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _textSize == 0.8 ? (_currentLanguage == 'hindi' ? 'छोटा' : 'Small') :
                          _textSize == 1.0 ? (_currentLanguage == 'hindi' ? 'सामान्य' : 'Normal') :
                          (_currentLanguage == 'hindi' ? 'बड़ा' : 'Large'),
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        SizedBox(height: 8),
                        Slider(
                          value: _textSize,
                          min: 0.8,
                          max: 1.5,
                          divisions: 2,
                          activeColor: Colors.blue,
                          onChanged: (value) {
                            setState(() {
                              _textSize = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),

            // Notifications
            Text(
              _currentLanguage == 'hindi' ? 'सूचनाएं' : 'Notifications',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 16),
            SeniorCard(
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text(
                      _currentLanguage == 'hindi' ? 'सूचनाएं चालू करें' : 'Enable Notifications',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      _currentLanguage == 'hindi'
                          ? 'कार्यक्रम और समूह की अपडेट पाएं'
                          : 'Get updates about events and groups',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    value: _notificationsEnabled,
                    onChanged: (value) {
                      setState(() {
                        _notificationsEnabled = value;
                      });
                      _speechService.speak(
                        _currentLanguage == 'hindi'
                            ? value ? 'सूचनाएं चालू की गईं' : 'सूचनाएं बंद की गईं'
                            : value ? 'Notifications enabled' : 'Notifications disabled',
                        language: _currentLanguage,
                      );
                    },
                    activeColor: AppTheme.successColor,
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),

            // App Management
            Text(
              _currentLanguage == 'hindi' ? 'ऐप प्रबंधन' : 'App Management',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 16),
            SeniorCard(
              child: Column(
                children: [
                  SeniorListTile(
                    leadingIcon: Icons.cleaning_services,
                    title: _currentLanguage == 'hindi' ? 'कैश साफ़ करें' : 'Clear Cache',
                    subtitle: _currentLanguage == 'hindi' 
                        ? 'ऐप को तेज़ बनाने के लिए'
                        : 'To make the app faster',
                    onTap: _clearCache,
                    iconColor: Colors.orange,
                    voiceText: _currentLanguage == 'hindi' ? 'कैश साफ़ करने के लिए दबाएं' : 'Press to clear cache',
                    language: _currentLanguage,
                  ),
                  SeniorListTile(
                    leadingIcon: Icons.info,
                    title: _currentLanguage == 'hindi' ? 'ऐप के बारे में' : 'About App',
                    subtitle: _currentLanguage == 'hindi' 
                        ? 'वर्जन और डेवलपर की जानकारी'
                        : 'Version and developer information',
                    onTap: _showAbout,
                    iconColor: AppTheme.primaryColor,
                    voiceText: _currentLanguage == 'hindi' ? 'ऐप की जानकारी देखने के लिए दबाएं' : 'Press to view app information',
                    language: _currentLanguage,
                  ),
                ],
              ),
            ),
            SizedBox(height: 100),
          ],
        ),
      ),
      floatingActionButton: VoiceAssistantButton(
        onPressed: () async {
          final result = await SeniorDialogs.showVoiceInput(
            context,
            title: _currentLanguage == 'hindi' ? 'वॉइस कमांड' : 'Voice Command',
            prompt: _currentLanguage == 'hindi'
                ? 'आप क्या बदलना चाहते हैं? भाषा, आवाज़, सूचनाएं?'
                : 'What would you like to change? Language, voice, notifications?',
            language: _currentLanguage,
          );

          if (result != null) {
            String command = result.toLowerCase();
            if (command.contains('language') || command.contains('भाषा')) {
              _changeLanguage();
            } else if (command.contains('voice') || command.contains('आवाज़')) {
              _testVoiceSpeed();
            } else if (command.contains('about') || command.contains('जानकारी')) {
              _showAbout();
            }
          }
        },
        language: _currentLanguage,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
