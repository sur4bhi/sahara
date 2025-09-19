import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/firebase_service.dart';
import '../services/speech_service.dart';
import '../models/event.dart';
import '../providers/auth_provider.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';
import 'event_detail_screen.dart';

class EventsListScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<EventsListScreen> createState() => _EventsListScreenState();
}

class _EventsListScreenState extends ConsumerState<EventsListScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  final SpeechService _speechService = SpeechService();
  
  List<Event> _events = [];
  List<Event> _filteredEvents = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _currentLanguage = 'hindi';
  bool _isVoiceSearching = false;

  final List<String> _categories = [
    'All', 'Health', 'Social', 'Educational', 'Religious', 'Entertainment'
  ];

  @override
  void initState() {
    super.initState();
    _loadUserLanguage();
    _loadEvents();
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
          ? 'कार्यक्रम खोज रहे हैं। आप वॉइस द्वारा भी खोज सकते हैं।'
          : 'Loading events. You can also search using voice.',
      language: _currentLanguage,
    );
  }

  void _loadEvents() async {
    try {
      final events = await _firebaseService.getUpcomingEvents();
      setState(() {
        _events = events;
        _filteredEvents = events;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorDialog('Failed to load events: $e');
    }
  }

  void _filterEvents() {
    setState(() {
      _filteredEvents = _events.where((event) {
        final matchesSearch = event.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                             event.description.toLowerCase().contains(_searchQuery.toLowerCase());
        final matchesCategory = _selectedCategory == 'All' || 
                               event.category.toLowerCase() == _selectedCategory.toLowerCase();
        return matchesSearch && matchesCategory;
      }).toList();
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
    _filterEvents();
  }

  void _onCategoryChanged(String category) {
    setState(() {
      _selectedCategory = category;
    });
    _filterEvents();
    
    _speechService.speak(
      _currentLanguage == 'hindi' 
          ? '$category श्रेणी में ${_filteredEvents.length} कार्यक्रम मिले'
          : 'Found ${_filteredEvents.length} events in $category category',
      language: _currentLanguage,
    );
  }

  void _startVoiceSearch() async {
    if (_isVoiceSearching) return;

    setState(() {
      _isVoiceSearching = true;
    });

    try {
      await _speechService.speak(
        _currentLanguage == 'hindi' 
            ? 'आप किस प्रकार का कार्यक्रम खोज रहे हैं?'
            : 'What type of event are you looking for?',
        language: _currentLanguage,
      );

      await _speechService.startListening(
        onResult: (result) {
          _onSearchChanged(result);
          _speechService.speak(
            _currentLanguage == 'hindi' 
                ? '${_filteredEvents.length} कार्यक्रम मिले'
                : 'Found ${_filteredEvents.length} events',
            language: _currentLanguage,
          );
        },
        listenFor: 8,
      );
    } catch (e) {
      print('Voice search error: $e');
    } finally {
      setState(() {
        _isVoiceSearching = false;
      });
    }
  }

  void _showErrorDialog(String message) {
    SeniorDialogs.showError(
      context,
      title: _currentLanguage == 'hindi' ? 'त्रुटि' : 'Error',
      message: message,
      onRetry: _loadEvents,
      language: _currentLanguage,
    );
  }

  void _navigateToEvent(Event event) {
    _speechService.speak(
      '${event.title} का विवरण देख रहे हैं',
      language: _currentLanguage,
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EventDetailScreen(event: event),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentLanguage == 'hindi' ? 'कार्यक्रम' : 'Events',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppTheme.successColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? SeniorLoadingIndicator(
              message: _currentLanguage == 'hindi' 
                  ? 'कार्यक्रम लोड हो रहे हैं...'
                  : 'Loading events...',
            )
          : Column(
              children: [
                // Search and Filter Section
                Container(
                  color: AppTheme.successColor.withOpacity(0.1),
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Search Field
                      SeniorVoiceTextField(
                        controller: TextEditingController(text: _searchQuery),
                        labelText: _currentLanguage == 'hindi' ? 'खोजें' : 'Search',
                        hintText: _currentLanguage == 'hindi' 
                            ? 'कार्यक्रम का नाम...' 
                            : 'Event name...',
                        prefixIcon: Icons.search,
                        language: _currentLanguage,
                        onVoiceResult: _onSearchChanged,
                      ),
                      SizedBox(height: 16),
                      
                      // Category Filter
                      Row(
                        children: [
                          Icon(Icons.filter_list, size: 24, color: AppTheme.successColor),
                          SizedBox(width: 8),
                          Text(
                            _currentLanguage == 'hindi' ? 'श्रेणी:' : 'Category:',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _categories.map((category) {
                            final isSelected = category == _selectedCategory;
                            return Padding(
                              padding: EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text(
                                  category,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: isSelected ? Colors.white : AppTheme.successColor,
                                  ),
                                ),
                                selected: isSelected,
                                onSelected: (selected) => _onCategoryChanged(category),
                                backgroundColor: Colors.white,
                                selectedColor: AppTheme.successColor,
                                checkmarkColor: Colors.white,
                                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Events List
                Expanded(
                  child: _filteredEvents.isEmpty
                      ? SeniorEmptyState(
                          icon: Icons.event_busy,
                          title: _currentLanguage == 'hindi' 
                              ? 'कोई कार्यक्रम नहीं मिले'
                              : 'No Events Found',
                          message: _searchQuery.isNotEmpty
                              ? (_currentLanguage == 'hindi'
                                  ? '"$_searchQuery" के लिए कोई परिणाम नहीं मिले'
                                  : 'No results found for "$_searchQuery"')
                              : (_currentLanguage == 'hindi'
                                  ? 'अभी कोई कार्यक्रम उपलब्ध नहीं हैं'
                                  : 'No events available at the moment'),
                          actionText: _searchQuery.isNotEmpty 
                              ? (_currentLanguage == 'hindi' ? 'खोज साफ़ करें' : 'Clear Search')
                              : null,
                          onAction: _searchQuery.isNotEmpty 
                              ? () => _onSearchChanged('')
                              : null,
                        )
                      : ListView.builder(
                          padding: EdgeInsets.all(16),
                          itemCount: _filteredEvents.length,
                          itemBuilder: (context, index) {
                            final event = _filteredEvents[index];
                            return EventCard(
                              event: event,
                              onTap: () => _navigateToEvent(event),
                              language: _currentLanguage,
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: VoiceAssistantButton(
        onPressed: _startVoiceSearch,
        isListening: _isVoiceSearching,
        language: _currentLanguage,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

class EventCard extends StatelessWidget {
  final Event event;
  final VoidCallback onTap;
  final String language;

  const EventCard({
    Key? key,
    required this.event,
    required this.onTap,
    this.language = 'hindi',
  }) : super(key: key);

  String _formatDate(DateTime date, String language) {
    if (language == 'hindi') {
      return '${date.day}/${date.month}/${date.year}';
    }
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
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

  @override
  Widget build(BuildContext context) {
    final categoryColor = _getCategoryColor(event.category);
    
    return SeniorCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date Circle
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: categoryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: categoryColor, width: 2),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      event.date.day.toString(),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: categoryColor,
                      ),
                    ),
                    Text(
                      _formatDate(event.date, language).split('/')[1],
                      style: TextStyle(
                        fontSize: 12,
                        color: categoryColor,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 16),
              
              // Event Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            event.title,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: categoryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            event.category,
                            style: TextStyle(
                              fontSize: 12,
                              color: categoryColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    
                    Row(
                      children: [
                        Icon(Icons.access_time, size: 16, color: AppTheme.textSecondary),
                        SizedBox(width: 4),
                        Text(
                          _formatTime(event.date),
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    
                    Row(
                      children: [
                        Icon(Icons.location_on, size: 16, color: AppTheme.textSecondary),
                        SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            event.location.name,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    
                    Text(
                      event.description,
                      style: Theme.of(context).textTheme.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          
          // Participants count and Join Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.people, size: 18, color: AppTheme.textSecondary),
                  SizedBox(width: 4),
                  Text(
                    '${event.participantIds.length} ${language == 'hindi' ? 'सदस्य' : 'members'}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.successColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  language == 'hindi' ? 'विवरण देखें' : 'View Details',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}