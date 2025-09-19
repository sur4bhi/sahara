import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../services/speech_service.dart';
import '../services/firebase_service.dart';
import '../models/event.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';
import 'events_list_screen.dart';
import 'groups_list_screen.dart';
import 'volunteers_list_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final SpeechService _speechService = SpeechService();
  final FirebaseService _firebaseService = FirebaseService();
  bool _isVoiceListening = false;
  List<Event> _upcomingEvents = [];
  bool _isLoading = true;
  String _currentLanguage = 'hindi';

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadUpcomingEvents();
  }

  void _loadUserData() async {
    final senior = ref.read(seniorProfileProvider);
    if (senior != null) {
      setState(() {
        _currentLanguage = senior.preferredLanguage;
      });
      
      // Welcome message
      await _speechService.speak(
        _currentLanguage == 'hindi' 
            ? 'नमस्कार ${senior.name}! आपका स्वागत है।' 
            : 'Welcome ${senior.name}!',
        language: _currentLanguage,
      );
    }
  }

  void _loadUpcomingEvents() async {
    try {
      final events = await _firebaseService.getUpcomingEvents();
      setState(() {
        _upcomingEvents = events.take(3).toList(); // Show only 3 events
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _handleVoiceCommand() async {
    if (_isVoiceListening) return;

    setState(() {
      _isVoiceListening = true;
    });

    try {
      await _speechService.speak(
        _currentLanguage == 'hindi' 
            ? 'आप क्या करना चाहते हैं? कार्यक्रम देखें, समुदाय देखें, या सहायता चाहिए?' 
            : 'What would you like to do? Find events, join groups, or get help?',
        language: _currentLanguage,
      );

      await _speechService.startListening(
        onResult: (command) {
          _processVoiceCommand(command.toLowerCase());
        },
        listenFor: 8,
      );
    } catch (e) {
      print('Voice command error: $e');
    } finally {
      setState(() {
        _isVoiceListening = false;
      });
    }
  }

  void _processVoiceCommand(String command) {
    if (command.contains('event') || command.contains('कार्यक्रम')) {
      _navigateToEvents();
    } else if (command.contains('group') || command.contains('समुदाय')) {
      _navigateToGroups();
    } else if (command.contains('volunteer') || command.contains('सहायता')) {
      _navigateToVolunteers();
    } else if (command.contains('profile') || command.contains('प्रोफाइल')) {
      _navigateToProfile();
    } else {
      _speechService.speak(
        _currentLanguage == 'hindi' 
            ? 'माफ़ करें, मैं समझ नहीं पाया। कृपया फिर से कोशिश करें।'
            : 'Sorry, I did not understand. Please try again.',
        language: _currentLanguage,
      );
    }
  }

  void _navigateToEvents() {
    _speechService.speak(
      _currentLanguage == 'hindi' ? 'कार्यक्रम देख रहे हैं' : 'Opening events',
      language: _currentLanguage,
    );
    Navigator.push(
      context, 
      MaterialPageRoute(builder: (context) => EventsListScreen())
    );
  }

  void _navigateToGroups() {
    _speechService.speak(
      _currentLanguage == 'hindi' ? 'समुदाय देख रहे हैं' : 'Opening groups',
      language: _currentLanguage,
    );
    Navigator.push(
      context, 
      MaterialPageRoute(builder: (context) => GroupsListScreen())
    );
  }

  void _navigateToVolunteers() {
    _speechService.speak(
      _currentLanguage == 'hindi' ? 'सहायता केंद्र खोल रहे हैं' : 'Opening volunteer help',
      language: _currentLanguage,
    );
    Navigator.push(
      context, 
      MaterialPageRoute(builder: (context) => VolunteersListScreen())
    );
  }

  void _navigateToProfile() {
    _speechService.speak(
      _currentLanguage == 'hindi' ? 'प्रोफाइल खोल रहे हैं' : 'Opening profile',
      language: _currentLanguage,
    );
    Navigator.push(
      context, 
      MaterialPageRoute(builder: (context) => ProfileScreen())
    );
  }

  void _showEmergencyOptions() async {
    final confirmed = await SeniorDialogs.showConfirmation(
      context,
      title: _currentLanguage == 'hindi' ? 'आपातकाल' : 'Emergency',
      message: _currentLanguage == 'hindi' 
          ? 'क्या आपको तुरंत सहायता की आवश्यकता है?'
          : 'Do you need immediate assistance?',
      confirmText: _currentLanguage == 'hindi' ? 'हाँ, सहायता चाहिए' : 'Yes, Need Help',
      cancelText: _currentLanguage == 'hindi' ? 'रद्द करें' : 'Cancel',
      language: _currentLanguage,
    );

    if (confirmed) {
      _navigateToVolunteers();
    }
  }

  @override
  Widget build(BuildContext context) {
    final senior = ref.watch(seniorProfileProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentLanguage == 'hindi' ? 'होम' : 'Home',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _navigateToProfile,
            icon: Icon(Icons.account_circle, size: 32),
            tooltip: _currentLanguage == 'hindi' ? 'प्रोफाइल' : 'Profile',
          ),
        ],
      ),
      body: _isLoading 
          ? SeniorLoadingIndicator(
              message: _currentLanguage == 'hindi' 
                  ? 'लोड हो रहा है...' 
                  : 'Loading...',
            )
          : SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome Section
                  SeniorCard(
                    backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.waving_hand,
                              size: 32,
                              color: AppTheme.primaryColor,
                            ),
                            SizedBox(width: 12),
                            Text(
                              _currentLanguage == 'hindi' 
                                  ? 'नमस्कार ${senior?.name ?? 'मित्र'}!'
                                  : 'Hello ${senior?.name ?? 'Friend'}!',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: AppTheme.primaryColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        Text(
                          _currentLanguage == 'hindi' 
                              ? 'आज आप क्या करना चाहेंगे?'
                              : 'What would you like to do today?',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 24),

                  // Quick Actions Grid
                  Text(
                    _currentLanguage == 'hindi' ? 'त्वरित कार्य' : 'Quick Actions',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 16),
                  
                  GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.1,
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    children: [
                      QuickActionCard(
                        icon: Icons.event,
                        titleHindi: 'कार्यक्रम',
                        titleEnglish: 'Events',
                        color: AppTheme.successColor,
                        onTap: _navigateToEvents,
                        language: _currentLanguage,
                      ),
                      QuickActionCard(
                        icon: Icons.people,
                        titleHindi: 'समुदाय',
                        titleEnglish: 'Groups',
                        color: Colors.blue,
                        onTap: _navigateToGroups,
                        language: _currentLanguage,
                      ),
                      QuickActionCard(
                        icon: Icons.volunteer_activism,
                        titleHindi: 'सहायता',
                        titleEnglish: 'Help',
                        color: Colors.orange,
                        onTap: _navigateToVolunteers,
                        language: _currentLanguage,
                      ),
                      QuickActionCard(
                        icon: Icons.emergency,
                        titleHindi: 'आपातकाल',
                        titleEnglish: 'Emergency',
                        color: AppTheme.errorColor,
                        onTap: _showEmergencyOptions,
                        language: _currentLanguage,
                      ),
                    ],
                  ),
                  SizedBox(height: 32),

                  // Upcoming Events Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _currentLanguage == 'hindi' 
                            ? 'आगामी कार्यक्रम'
                            : 'Upcoming Events',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextButton(
                        onPressed: _navigateToEvents,
                        child: Text(
                          _currentLanguage == 'hindi' ? 'सभी देखें' : 'View All',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),

                  if (_upcomingEvents.isEmpty)
                    SeniorEmptyState(
                      icon: Icons.event_note,
                      title: _currentLanguage == 'hindi' 
                          ? 'कोई कार्यक्रम नहीं'
                          : 'No Upcoming Events',
                      message: _currentLanguage == 'hindi'
                          ? 'अभी कोई आगामी कार्यक्रम नहीं हैं। नए कार्यक्रम खोजें!'
                          : 'No upcoming events found. Discover new events!',
                      actionText: _currentLanguage == 'hindi' ? 'कार्यक्रम खोजें' : 'Find Events',
                      onAction: _navigateToEvents,
                    )
                  else
                    ...(_upcomingEvents.map((event) => SeniorCard(
                      onTap: () {
                        // Navigate to event detail
                        _speechService.speak(
                          '${event.title} देख रहे हैं',
                          language: _currentLanguage,
                        );
                      },
                      child: Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: AppTheme.accentColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.event,
                              size: 30,
                              color: AppTheme.accentColor,
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  event.title,
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(height: 4),
                                Text(
                                  '${event.date.day}/${event.date.month}/${event.date.year}',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                Text(
                                  event.location.name,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 20,
                            color: AppTheme.textSecondary,
                          ),
                        ],
                      ),
                    )).toList()),
                  
                  SizedBox(height: 100), // Space for floating action button
                ],
              ),
            ),
      floatingActionButton: VoiceAssistantButton(
        onPressed: _handleVoiceCommand,
        isListening: _isVoiceListening,
        language: _currentLanguage,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}