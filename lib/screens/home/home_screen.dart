import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/auth_provider.dart';
import '../../services/speech_service.dart';
import '../../services/firebase_service.dart';
import '../../utils/theme.dart';
import '../../models/event.dart';
import '../../models/group.dart';

class HomeScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final SpeechService _speechService = SpeechService();
  bool _isListening = false;
  String _selectedLanguage = 'hindi';
  List<Event> _upcomingEvents = [];
  List<Group> _joinedGroups = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeHome();
  }

  Future<void> _initializeHome() async {
    await _speechService.initialize(language: _selectedLanguage);
    await _loadData();
    await _announceWelcome();
  }

  Future<void> _loadData() async {
    try {
      final senior = ref.read(seniorProfileProvider).value;
      if (senior == null) return;

      final firebaseService = ref.read(firebaseServiceProvider);
      
      // Load joined groups and upcoming events
      final groups = await firebaseService.getJoinedGroups(senior.joinedGroups);
      final events = await firebaseService.getEventsForGroups(senior.joinedGroups);
      
      setState(() {
        _joinedGroups = groups;
        _upcomingEvents = events.where((event) => 
          event.startTime.isAfter(DateTime.now()) &&
          event.startTime.isBefore(DateTime.now().add(Duration(days: 7)))
        ).take(3).toList();
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _announceWelcome() async {
    await Future.delayed(Duration(milliseconds: 500));
    final senior = ref.read(seniorProfileProvider).value;
    final welcomeMessage = senior != null 
        ? 'नमस्ते ${senior.name}! मुख्य पृष्ठ पर आपका स्वागत है। माइक बटन दबाकर voice commands का उपयोग कर सकते हैं।'
        : 'मुख्य पृष्ठ पर आपका स्वागत है।';
    
    await _speechService.speak(welcomeMessage, language: _selectedLanguage);
  }

  Future<void> _startVoiceCommand() async {
    if (_isListening) return;

    setState(() {
      _isListening = true;
    });

    try {
      await _speechService.speak('आपका आदेश सुन रहे हैं...', language: _selectedLanguage);
      
      await _speechService.startListening(
        onResult: (recognizedText) async {
          final command = _speechService.processVoiceCommand(recognizedText, _selectedLanguage);
          
          if (command != null) {
            await _executeVoiceCommand(command);
          } else {
            await _speechService.speak('समझ नहीं आया। कृपया "कार्यक्रम खोजें" या "स्वयंसेवक को कॉल करें" जैसा कहें।', 
                                   language: _selectedLanguage);
          }
          
          setState(() {
            _isListening = false;
          });
        },
        listenFor: 8,
      );
    } catch (e) {
      setState(() {
        _isListening = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Voice command में समस्या है। कृपया दोबारा कोशिश करें।'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  Future<void> _executeVoiceCommand(String command) async {
    switch (command) {
      case 'find_events':
        await _speechService.speak('कार्यक्रम सूची खोली जा रही है', language: _selectedLanguage);
        context.go('/events');
        break;
      case 'call_volunteer':
        await _speechService.speak('स्वयंसेवक की सूची खोली जा रही है', language: _selectedLanguage);
        context.go('/volunteers');
        break;
      case 'show_groups':
        await _speechService.speak('समूह की सूची खोली जा रही है', language: _selectedLanguage);
        context.go('/groups');
        break;
      case 'show_profile':
        await _speechService.speak('प्रोफाइल खोली जा रही है', language: _selectedLanguage);
        context.go('/profile');
        break;
      case 'show_settings':
        await _speechService.speak('सेटिंग खोली जा रही है', language: _selectedLanguage);
        context.go('/settings');
        break;
      default:
        await _speechService.speak('यह कमांड अभी उपलब्ध नहीं है', language: _selectedLanguage);
    }
  }

  Future<void> _callEmergency() async {
    const emergencyNumber = 'tel:102'; // Elder helpline in India
    if (await canLaunchUrl(Uri.parse(emergencyNumber))) {
      await launchUrl(Uri.parse(emergencyNumber));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to make emergency call'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String titleHindi,
    required String titleEnglish,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 32,
                color: color,
              ),
            ),
            SizedBox(height: 16),
            Text(
              titleHindi,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4),
            Text(
              titleEnglish,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingEventCard(Event event) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  event.startTime.day.toString(),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
                Text(
                  event.formattedDate.split(' ')[1],
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.primaryColor,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: Theme.of(context).textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
                Text(
                  event.formattedStartTime,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
                if (event.location.placeName.isNotEmpty)
                  Text(
                    event.location.placeName,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: AppTheme.textSecondary,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final senior = ref.watch(seniorProfileProvider).value;
    
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: Text('मुख्य पृष्ठ'),
        backgroundColor: AppTheme.primaryColor,
        actions: [
          IconButton(
            icon: Icon(Icons.notifications, size: 28),
            onPressed: () {
              // TODO: Show notifications
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Notifications coming soon!')),
              );
            },
          ),
          PopupMenuButton(
            icon: Icon(Icons.more_vert, size: 28),
            itemBuilder: (context) => [
              PopupMenuItem(
                child: ListTile(
                  leading: Icon(Icons.person),
                  title: Text('Profile'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go('/profile');
                  },
                ),
              ),
              PopupMenuItem(
                child: ListTile(
                  leading: Icon(Icons.settings),
                  title: Text('Settings'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go('/settings');
                  },
                ),
              ),
              PopupMenuItem(
                child: ListTile(
                  leading: Icon(Icons.logout, color: AppTheme.errorColor),
                  title: Text('Logout', style: TextStyle(color: AppTheme.errorColor)),
                  onTap: () {
                    Navigator.pop(context);
                    ref.read(authControllerProvider.notifier).signOut();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Welcome section
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryColor,
                      AppTheme.primaryColor.withOpacity(0.8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            senior?.name != null 
                                ? 'नमस्ते, ${senior!.name}!'
                                : 'नमस्ते!',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'आज क्या करना है?\nWhat would you like to do today?',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.elderly,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24),
              
              // Voice Assistant Button
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _isListening ? AppTheme.accentColor : AppTheme.successColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: GestureDetector(
                  onTap: _startVoiceCommand,
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: Duration(milliseconds: 300),
                        width: _isListening ? 80 : 70,
                        height: _isListening ? 80 : 70,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: _isListening ? [
                            BoxShadow(
                              color: Colors.white.withOpacity(0.5),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ] : [],
                        ),
                        child: Icon(
                          _isListening ? Icons.mic : Icons.mic_none,
                          size: _isListening ? 40 : 35,
                          color: _isListening ? AppTheme.accentColor : AppTheme.successColor,
                        ),
                      ),
                      SizedBox(height: 16),
                      Text(
                        _isListening ? 'सुन रहे हैं...' : 'Voice Assistant',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        _isListening 
                            ? 'आप क्या करना चाहते हैं?'
                            : 'माइक दबाकर आदेश दें\nPress mic to give commands',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white70,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 32),
              
              // Quick Actions
              Row(
                children: [
                  Text(
                    'तुरंत पहुँच / Quick Actions',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Spacer(),
                  TextButton(
                    onPressed: () => _speechService.speak(
                      'यहाँ सभी मुख्य कार्य हैं। Events, Groups, Volunteers को देख सकते हैं।',
                      language: _selectedLanguage,
                    ),
                    child: Icon(Icons.help_outline, color: AppTheme.primaryColor),
                  ),
                ],
              ),
              SizedBox(height: 16),
              
              GridView.count(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                childAspectRatio: 1.1,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildQuickActionCard(
                    icon: Icons.event,
                    titleHindi: 'कार्यक्रम',
                    titleEnglish: 'Events',
                    color: AppTheme.primaryColor,
                    onTap: () {
                      _speechService.speak('कार्यक्रम देख रहे हैं', language: _selectedLanguage);
                      context.go('/events');
                    },
                  ),
                  _buildQuickActionCard(
                    icon: Icons.group,
                    titleHindi: 'समूह',
                    titleEnglish: 'Groups',
                    color: AppTheme.secondaryColor,
                    onTap: () {
                      _speechService.speak('समूह देख रहे हैं', language: _selectedLanguage);
                      context.go('/groups');
                    },
                  ),
                  _buildQuickActionCard(
                    icon: Icons.phone,
                    titleHindi: 'स्वयंसेवक',
                    titleEnglish: 'Volunteers',
                    color: AppTheme.accentColor,
                    onTap: () {
                      _speechService.speak('स्वयंसेवक की सूची देख रहे हैं', language: _selectedLanguage);
                      context.go('/volunteers');
                    },
                  ),
                  _buildQuickActionCard(
                    icon: Icons.emergency,
                    titleHindi: 'आपातकाल',
                    titleEnglish: 'Emergency',
                    color: AppTheme.errorColor,
                    onTap: _callEmergency,
                  ),
                ],
              ),
              SizedBox(height: 32),
              
              // Upcoming Events
              if (_upcomingEvents.isNotEmpty) ...[
                Text(
                  'आगामी कार्यक्रम / Upcoming Events',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 16),
                
                ...(_upcomingEvents.map((event) => GestureDetector(
                  onTap: () => context.go('/events/${event.id}'),
                  child: _buildUpcomingEventCard(event),
                ))),
                
                SizedBox(height: 16),
                
                OutlinedButton(
                  onPressed: () => context.go('/events'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: Size(double.infinity, 48),
                  ),
                  child: Text('सभी कार्यक्रम देखें / View All Events'),
                ),
              ],
              
              SizedBox(height: 32),
              
              // Help section
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.help_center,
                      size: 48,
                      color: AppTheme.primaryColor,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'मदद चाहिए? / Need Help?',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Voice commands: "कार्यक्रम खोजें", "स्वयंसेवक को कॉल करें"\nTap the mic button and speak your command',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}