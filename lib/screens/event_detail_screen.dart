import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/event.dart';
import '../services/firebase_service.dart';
import '../services/speech_service.dart';
import '../providers/auth_provider.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';

class EventDetailScreen extends ConsumerStatefulWidget {
  final Event event;

  const EventDetailScreen({Key? key, required this.event}) : super(key: key);

  @override
  ConsumerState<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends ConsumerState<EventDetailScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  final SpeechService _speechService = SpeechService();
  
  bool _isLoading = false;
  bool _hasJoined = false;
  String _currentLanguage = 'hindi';
  late Event _currentEvent;

  @override
  void initState() {
    super.initState();
    _currentEvent = widget.event;
    _loadUserLanguage();
    _checkIfUserJoined();
    _speakEventDetails();
  }

  void _loadUserLanguage() {
    final senior = ref.read(seniorProfileProvider);
    if (senior != null) {
      setState(() {
        _currentLanguage = senior.preferredLanguage;
      });
    }
  }

  void _checkIfUserJoined() {
    final senior = ref.read(seniorProfileProvider);
    if (senior != null) {
      setState(() {
        _hasJoined = _currentEvent.participantIds.contains(senior.id);
      });
    }
  }

  void _speakEventDetails() async {
    await _speechService.speak(
      _currentLanguage == 'hindi'
          ? '${_currentEvent.title} कार्यक्रम का विवरण। ${_currentEvent.date.day}/${_currentEvent.date.month} को ${_currentEvent.location.name} में।'
          : 'Event details for ${_currentEvent.title}. On ${_currentEvent.date.day}/${_currentEvent.date.month} at ${_currentEvent.location.name}.',
      language: _currentLanguage,
    );
  }

  String _formatDate(DateTime date) {
    final days = ['', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${days[date.weekday]}, ${date.day} ${months[date.month]} ${date.year}';
  }

  String _formatTime(DateTime date) {
    final hour = date.hour > 12 ? date.hour - 12 : date.hour;
    final ampm = date.hour >= 12 ? 'PM' : 'AM';
    return '${hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')} $ampm';
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'health': return Colors.red;
      case 'social': return Colors.blue;
      case 'educational': return Colors.purple;
      case 'religious': return Colors.orange;
      case 'entertainment': return Colors.green;
      default: return AppTheme.primaryColor;
    }
  }

  Future<void> _toggleRSVP() async {
    final senior = ref.read(seniorProfileProvider);
    if (senior == null) return;

    final action = _hasJoined ? 'leave' : 'join';
    final confirmed = await SeniorDialogs.showConfirmation(
      context,
      title: _currentLanguage == 'hindi' 
          ? (_hasJoined ? 'कार्यक्रम छोड़ें' : 'कार्यक्रम में शामिल हों')
          : (_hasJoined ? 'Leave Event' : 'Join Event'),
      message: _currentLanguage == 'hindi'
          ? (_hasJoined 
              ? 'क्या आप वाकई इस कार्यक्रम को छोड़ना चाहते हैं?'
              : 'क्या आप इस कार्यक्रम में शामिल होना चाहते हैं?')
          : (_hasJoined
              ? 'Are you sure you want to leave this event?'
              : 'Would you like to join this event?'),
      confirmText: _currentLanguage == 'hindi' 
          ? (_hasJoined ? 'हाँ, छोड़ें' : 'हाँ, शामिल हों')
          : (_hasJoined ? 'Yes, Leave' : 'Yes, Join'),
      cancelText: _currentLanguage == 'hindi' ? 'रद्द करें' : 'Cancel',
      language: _currentLanguage,
    );

    if (!confirmed) return;

    setState(() {
      _isLoading = true;
    });

    try {
      if (_hasJoined) {
        await _firebaseService.leaveEvent(_currentEvent.id, senior.id);
        
        // Update local event data
        setState(() {
          _currentEvent = _currentEvent.copyWith(
            participantIds: _currentEvent.participantIds.where((id) => id != senior.id).toList(),
          );
          _hasJoined = false;
        });

        await _speechService.speak(
          _currentLanguage == 'hindi'
              ? 'आपने कार्यक्रम छोड़ दिया है।'
              : 'You have left the event.',
          language: _currentLanguage,
        );

        SeniorDialogs.showSuccess(
          context,
          title: _currentLanguage == 'hindi' ? 'सफल' : 'Success',
          message: _currentLanguage == 'hindi'
              ? 'आपने सफलतापूर्वक कार्यक्रम छोड़ दिया।'
              : 'You have successfully left the event.',
          language: _currentLanguage,
        );

      } else {
        await _firebaseService.joinEvent(_currentEvent.id, senior.id);
        
        // Update local event data
        setState(() {
          _currentEvent = _currentEvent.copyWith(
            participantIds: [..._currentEvent.participantIds, senior.id],
          );
          _hasJoined = true;
        });

        await _speechService.speak(
          _currentLanguage == 'hindi'
              ? 'बधाई हो! आप कार्यक्रम में शामिल हो गए।'
              : 'Congratulations! You have joined the event.',
          language: _currentLanguage,
        );

        SeniorDialogs.showSuccess(
          context,
          title: _currentLanguage == 'hindi' ? 'बधाई हो!' : 'Congratulations!',
          message: _currentLanguage == 'hindi'
              ? 'आप सफलतापूर्वक कार्यक्रम में शामिल हो गए।'
              : 'You have successfully joined the event.',
          language: _currentLanguage,
        );
      }
    } catch (e) {
      SeniorDialogs.showError(
        context,
        title: _currentLanguage == 'hindi' ? 'त्रुटि' : 'Error',
        message: _currentLanguage == 'hindi'
            ? 'कार्यक्रम में शामिल होने/छोड़ने में समस्या हुई।'
            : 'Failed to join/leave the event. Please try again.',
        onRetry: _toggleRSVP,
        language: _currentLanguage,
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _shareEvent() async {
    await _speechService.speak(
      _currentLanguage == 'hindi'
          ? 'कार्यक्रम साझा कर रहे हैं।'
          : 'Sharing event details.',
      language: _currentLanguage,
    );

    // Simulate sharing functionality
    SeniorDialogs.showSuccess(
      context,
      title: _currentLanguage == 'hindi' ? 'साझा किया गया' : 'Shared',
      message: _currentLanguage == 'hindi'
          ? 'कार्यक्रम की जानकारी सफलतापूर्वक साझा की गई।'
          : 'Event details have been shared successfully.',
      language: _currentLanguage,
    );
  }

  void _getDirections() async {
    await _speechService.speak(
      _currentLanguage == 'hindi'
          ? 'दिशा निर्देश खोल रहे हैं।'
          : 'Opening directions.',
      language: _currentLanguage,
    );

    // Simulate directions functionality
    SeniorDialogs.showSuccess(
      context,
      title: _currentLanguage == 'hindi' ? 'दिशा निर्देश' : 'Directions',
      message: _currentLanguage == 'hindi'
          ? '${_currentEvent.location.name} के लिए दिशा निर्देश खुल रहे हैं।'
          : 'Opening directions to ${_currentEvent.location.name}.',
      language: _currentLanguage,
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoryColor = _getCategoryColor(_currentEvent.category);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentEvent.title,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: categoryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _shareEvent,
            icon: Icon(Icons.share, size: 28),
            tooltip: _currentLanguage == 'hindi' ? 'साझा करें' : 'Share',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event Header Card
            SeniorCard(
              backgroundColor: categoryColor.withOpacity(0.1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: categoryColor.withOpacity(0.2),
                          shape: BoxShape.circle,
                          border: Border.all(color: categoryColor, width: 3),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _currentEvent.date.day.toString(),
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: categoryColor,
                              ),
                            ),
                            Text(
                              _formatDate(_currentEvent.date).split(' ')[2],
                              style: TextStyle(
                                fontSize: 14,
                                color: categoryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _currentEvent.title,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: categoryColor,
                              ),
                            ),
                            SizedBox(height: 8),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: categoryColor,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                _currentEvent.category,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),

            // Event Details
            SeniorCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _currentLanguage == 'hindi' ? 'कार्यक्रम विवरण' : 'Event Details',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 16),

                  // Date & Time
                  SeniorListTile(
                    leadingIcon: Icons.calendar_today,
                    title: _formatDate(_currentEvent.date),
                    subtitle: _formatTime(_currentEvent.date),
                    iconColor: categoryColor,
                  ),

                  // Location
                  SeniorListTile(
                    leadingIcon: Icons.location_on,
                    title: _currentEvent.location.name,
                    subtitle: _currentEvent.location.address,
                    iconColor: categoryColor,
                    onTap: _getDirections,
                    voiceText: _currentLanguage == 'hindi' 
                        ? 'स्थान का पता और दिशा निर्देश'
                        : 'Location address and directions',
                    language: _currentLanguage,
                  ),

                  // Participants
                  SeniorListTile(
                    leadingIcon: Icons.people,
                    title: '${_currentEvent.participantIds.length} ${_currentLanguage == 'hindi' ? 'सदस्य शामिल' : 'Members Joined'}',
                    subtitle: _currentLanguage == 'hindi' 
                        ? 'कार्यक्रम में सम्मिलित सदस्य'
                        : 'People participating in this event',
                    iconColor: categoryColor,
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),

            // Description
            SeniorCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _currentLanguage == 'hindi' ? 'विवरण' : 'Description',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    _currentEvent.description,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 32),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: SeniorButton(
                    text: _currentLanguage == 'hindi' ? 'दिशा निर्देश' : 'Directions',
                    icon: Icons.directions,
                    onPressed: _getDirections,
                    backgroundColor: Colors.grey[300],
                    textColor: Colors.black87,
                    voiceText: _currentLanguage == 'hindi' 
                        ? 'स्थान के लिए दिशा निर्देश'
                        : 'Get directions to location',
                    language: _currentLanguage,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: SeniorButton(
                    text: _currentLanguage == 'hindi' ? 'साझा करें' : 'Share',
                    icon: Icons.share,
                    onPressed: _shareEvent,
                    backgroundColor: Colors.blue,
                    voiceText: _currentLanguage == 'hindi' 
                        ? 'कार्यक्रम साझा करें'
                        : 'Share this event',
                    language: _currentLanguage,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),

            // Main RSVP Button
            SeniorButton(
              text: _hasJoined 
                  ? (_currentLanguage == 'hindi' ? 'कार्यक्रम छोड़ें' : 'Leave Event')
                  : (_currentLanguage == 'hindi' ? 'कार्यक्रम में शामिल हों' : 'Join Event'),
              icon: _hasJoined ? Icons.exit_to_app : Icons.person_add,
              onPressed: _toggleRSVP,
              isLoading: _isLoading,
              backgroundColor: _hasJoined ? AppTheme.errorColor : AppTheme.successColor,
              voiceText: _hasJoined 
                  ? (_currentLanguage == 'hindi' ? 'कार्यक्रम छोड़ने के लिए दबाएं' : 'Press to leave event')
                  : (_currentLanguage == 'hindi' ? 'कार्यक्रम में शामिल होने के लिए दबाएं' : 'Press to join event'),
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
                ? 'आप क्या करना चाहते हैं? शामिल हों, दिशा निर्देश, या साझा करें?'
                : 'What would you like to do? Join, get directions, or share?',
            language: _currentLanguage,
          );

          if (result != null) {
            final command = result.toLowerCase();
            if (command.contains('join') || command.contains('शामिल')) {
              if (!_hasJoined) _toggleRSVP();
            } else if (command.contains('leave') || command.contains('छोड़')) {
              if (_hasJoined) _toggleRSVP();
            } else if (command.contains('direction') || command.contains('दिशा')) {
              _getDirections();
            } else if (command.contains('share') || command.contains('साझा')) {
              _shareEvent();
            }
          }
        },
        language: _currentLanguage,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}