import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../services/speech_service.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';
import 'settings_screen.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final SpeechService _speechService = SpeechService();
  String _currentLanguage = 'hindi';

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
    final senior = ref.read(seniorProfileProvider);
    if (senior != null) {
      await _speechService.speak(
        _currentLanguage == 'hindi'
            ? '${senior.name} जी, आपकी प्रोफाइल और सेटिंग्स।'
            : 'Hello ${senior.name}, your profile and settings.',
        language: _currentLanguage,
      );
    }
  }

  void _navigateToSettings() {
    _speechService.speak(
      _currentLanguage == 'hindi' ? 'सेटिंग्स खोल रहे हैं' : 'Opening settings',
      language: _currentLanguage,
    );
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => SettingsScreen()),
    );
  }

  void _editProfile() {
    _speechService.speak(
      _currentLanguage == 'hindi' ? 'प्रोफाइल संपादन' : 'Edit profile',
      language: _currentLanguage,
    );
    
    // Placeholder for edit profile functionality
    SeniorDialogs.showSuccess(
      context,
      title: _currentLanguage == 'hindi' ? 'जल्द आ रहा है' : 'Coming Soon',
      message: _currentLanguage == 'hindi'
          ? 'प्रोफाइल संपादन की सुविधा जल्द ही उपलब्ध होगी।'
          : 'Profile editing feature will be available soon.',
      language: _currentLanguage,
    );
  }

  void _viewMyEvents() {
    _speechService.speak(
      _currentLanguage == 'hindi' ? 'आपके कार्यक्रम देख रहे हैं' : 'Viewing your events',
      language: _currentLanguage,
    );
    
    // Placeholder for user events
    SeniorDialogs.showSuccess(
      context,
      title: _currentLanguage == 'hindi' ? 'मेरे कार्यक्रम' : 'My Events',
      message: _currentLanguage == 'hindi'
          ? 'आपके सभी कार्यक्रम यहाँ दिखाए जाएंगे।'
          : 'All your events will be displayed here.',
      language: _currentLanguage,
    );
  }

  void _viewMyGroups() {
    _speechService.speak(
      _currentLanguage == 'hindi' ? 'आपके समूह देख रहे हैं' : 'Viewing your groups',
      language: _currentLanguage,
    );
    
    // Placeholder for user groups
    SeniorDialogs.showSuccess(
      context,
      title: _currentLanguage == 'hindi' ? 'मेरे समूह' : 'My Groups',
      message: _currentLanguage == 'hindi'
          ? 'आपके सभी समूह यहाँ दिखाए जाएंगे।'
          : 'All your groups will be displayed here.',
      language: _currentLanguage,
    );
  }

  void _logout() async {
    final confirmed = await SeniorDialogs.showConfirmation(
      context,
      title: _currentLanguage == 'hindi' ? 'लॉगआउट करें' : 'Logout',
      message: _currentLanguage == 'hindi'
          ? 'क्या आप वाकई लॉगआउट करना चाहते हैं?'
          : 'Are you sure you want to logout?',
      confirmText: _currentLanguage == 'hindi' ? 'हाँ, लॉगआउट करें' : 'Yes, Logout',
      cancelText: _currentLanguage == 'hindi' ? 'रद्द करें' : 'Cancel',
      language: _currentLanguage,
    );

    if (confirmed) {
      try {
        await ref.read(authControllerProvider.notifier).signOut();
        await _speechService.speak(
          _currentLanguage == 'hindi'
              ? 'आप सफलतापूर्वक लॉगआउट हो गए।'
              : 'You have successfully logged out.',
          language: _currentLanguage,
        );
      } catch (e) {
        SeniorDialogs.showError(
          context,
          title: _currentLanguage == 'hindi' ? 'त्रुटि' : 'Error',
          message: _currentLanguage == 'hindi'
              ? 'लॉगआउट में समस्या हुई।'
              : 'Failed to logout. Please try again.',
          language: _currentLanguage,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final senior = ref.watch(seniorProfileProvider);

    if (senior == null) {
      return Scaffold(
        body: SeniorLoadingIndicator(
          message: _currentLanguage == 'hindi' 
              ? 'प्रोफाइल लोड हो रही है...'
              : 'Loading profile...',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentLanguage == 'hindi' ? 'प्रोफाइल' : 'Profile',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _navigateToSettings,
            icon: Icon(Icons.settings, size: 28),
            tooltip: _currentLanguage == 'hindi' ? 'सेटिंग्स' : 'Settings',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Header Card
            SeniorCard(
              backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.person,
                      size: 50,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    senior.name,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8),
                  Text(
                    '${_currentLanguage == 'hindi' ? 'उम्र' : 'Age'}: ${senior.age} ${_currentLanguage == 'hindi' ? 'साल' : 'years'}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  SizedBox(height: 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      senior.preferredLanguage == 'hindi' ? 'हिंदी' : 
                      senior.preferredLanguage == 'english' ? 'English' : 'मराठी',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  SeniorButton(
                    text: _currentLanguage == 'hindi' ? 'प्रोफाइल संपादित करें' : 'Edit Profile',
                    icon: Icons.edit,
                    onPressed: _editProfile,
                    backgroundColor: AppTheme.accentColor,
                    voiceText: _currentLanguage == 'hindi' ? 'प्रोफाइल संपादन' : 'Edit profile',
                    language: _currentLanguage,
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),

            // Personal Information Section
            Text(
              _currentLanguage == 'hindi' ? 'व्यक्तिगत जानकारी' : 'Personal Information',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 16),

            SeniorCard(
              child: Column(
                children: [
                  SeniorListTile(
                    leadingIcon: Icons.phone,
                    title: _currentLanguage == 'hindi' ? 'फोन नंबर' : 'Phone Number',
                    subtitle: senior.phoneNumber,
                    iconColor: AppTheme.successColor,
                  ),
                  SeniorListTile(
                    leadingIcon: Icons.location_on,
                    title: _currentLanguage == 'hindi' ? 'स्थान' : 'Location',
                    subtitle: senior.location?.name ?? 
                        (_currentLanguage == 'hindi' ? 'स्थान की जानकारी नहीं' : 'Location not set'),
                    iconColor: Colors.blue,
                  ),
                  if (senior.religion != null && senior.religion!.isNotEmpty)
                    SeniorListTile(
                      leadingIcon: Icons.wb_sunny,
                      title: _currentLanguage == 'hindi' ? 'धर्म' : 'Religion',
                      subtitle: senior.religion!,
                      iconColor: Colors.orange,
                    ),
                ],
              ),
            ),
            SizedBox(height: 24),

            // Interests Section
            Text(
              _currentLanguage == 'hindi' ? 'रुचियाँ' : 'Interests',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 16),

            SeniorCard(
              child: senior.interests.isEmpty
                  ? Text(
                      _currentLanguage == 'hindi' 
                          ? 'कोई रुचि नहीं जोड़ी गई'
                          : 'No interests added',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    )
                  : Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: senior.interests.map((interest) => Container(
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          interest,
                          style: TextStyle(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      )).toList(),
                    ),
            ),
            SizedBox(height: 24),

            // Quick Actions Section
            Text(
              _currentLanguage == 'hindi' ? 'त्वरित कार्य' : 'Quick Actions',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 16),

            SeniorCard(
              child: Column(
                children: [
                  SeniorListTile(
                    leadingIcon: Icons.event,
                    title: _currentLanguage == 'hindi' ? 'मेरे कार्यक्रम' : 'My Events',
                    subtitle: _currentLanguage == 'hindi' 
                        ? 'आपके द्वारा जॉइन किए गए कार्यक्रम'
                        : 'Events you have joined',
                    onTap: _viewMyEvents,
                    iconColor: AppTheme.successColor,
                    voiceText: _currentLanguage == 'hindi' ? 'मेरे कार्यक्रम देखें' : 'View my events',
                    language: _currentLanguage,
                  ),
                  SeniorListTile(
                    leadingIcon: Icons.people,
                    title: _currentLanguage == 'hindi' ? 'मेरे समूह' : 'My Groups',
                    subtitle: _currentLanguage == 'hindi' 
                        ? 'आपके द्वारा जॉइन किए गए समूह'
                        : 'Groups you have joined',
                    onTap: _viewMyGroups,
                    iconColor: Colors.blue,
                    voiceText: _currentLanguage == 'hindi' ? 'मेरे समूह देखें' : 'View my groups',
                    language: _currentLanguage,
                  ),
                  SeniorListTile(
                    leadingIcon: Icons.settings,
                    title: _currentLanguage == 'hindi' ? 'सेटिंग्स' : 'Settings',
                    subtitle: _currentLanguage == 'hindi' 
                        ? 'ऐप की सेटिंग्स और वरीयताएं'
                        : 'App settings and preferences',
                    onTap: _navigateToSettings,
                    iconColor: Colors.grey[600],
                    voiceText: _currentLanguage == 'hindi' ? 'सेटिंग्स खोलें' : 'Open settings',
                    language: _currentLanguage,
                  ),
                ],
              ),
            ),
            SizedBox(height: 32),

            // Logout Button
            SeniorButton(
              text: _currentLanguage == 'hindi' ? 'लॉगआउट करें' : 'Logout',
              icon: Icons.logout,
              onPressed: _logout,
              backgroundColor: AppTheme.errorColor,
              voiceText: _currentLanguage == 'hindi' ? 'लॉगआउट करने के लिए दबाएं' : 'Press to logout',
              language: _currentLanguage,
            ),

            SizedBox(height: 100), // Space for floating action button
          ],
        ),
      ),
      floatingActionButton: VoiceAssistantButton(
        onPressed: () async {
          final result = await SeniorDialogs.showVoiceInput(
            context,
            title: _currentLanguage == 'hindi' ? 'वॉइस कमांड' : 'Voice Command',
            prompt: _currentLanguage == 'hindi'
                ? 'आप क्या देखना चाहते हैं? कार्यक्रम, समूह, सेटिंग्स या प्रोफाइल संपादन?'
                : 'What would you like to view? Events, groups, settings, or edit profile?',
            language: _currentLanguage,
          );

          if (result != null) {
            final command = result.toLowerCase();
            if (command.contains('event') || command.contains('कार्यक्रम')) {
              _viewMyEvents();
            } else if (command.contains('group') || command.contains('समूह')) {
              _viewMyGroups();
            } else if (command.contains('setting') || command.contains('सेटिंग')) {
              _navigateToSettings();
            } else if (command.contains('edit') || command.contains('संपादन')) {
              _editProfile();
            } else if (command.contains('logout') || command.contains('लॉगआउट')) {
              _logout();
            }
          }
        },
        language: _currentLanguage,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}