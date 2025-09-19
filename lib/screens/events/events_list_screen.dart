import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../services/speech_service.dart';
import '../../services/firebase_service.dart';
import '../../utils/theme.dart';
import '../../models/event.dart';

class EventsListScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<EventsListScreen> createState() => _EventsListScreenState();
}

class _EventsListScreenState extends ConsumerState<EventsListScreen> {
  final SpeechService _speechService = SpeechService();
  List<Event> _events = [];
  List<Event> _filteredEvents = [];
  bool _isLoading = true;
  String _selectedFilter = 'all'; // all, today, week, joined
  String _selectedLanguage = 'hindi';

  @override
  void initState() {
    super.initState();
    _initializeScreen();
  }

  Future<void> _initializeScreen() async {
    await _speechService.initialize(language: _selectedLanguage);
    await _loadEvents();
    await _announceScreen();
  }

  Future<void> _loadEvents() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final senior = ref.read(seniorProfileProvider).value;
      if (senior == null) return;

      final firebaseService = ref.read(firebaseServiceProvider);
      
      // Get available groups for senior first
      final availableGroups = await firebaseService.getGroupsForSenior(senior);
      final allGroupIds = availableGroups.map((g) => g.id).toList();
      
      // Get events for all available groups (not just joined ones)
      final events = await firebaseService.getEventsForGroups(allGroupIds);
      
      setState(() {
        _events = events;
        _filteredEvents = events;
        _isLoading = false;
      });
      
      _applyFilter(_selectedFilter);
    } catch (e) {
      print('Error loading events: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _announceScreen() async {
    await Future.delayed(Duration(milliseconds: 500));
    final eventCount = _filteredEvents.length;
    await _speechService.speak(
      'कार्यक्रम सूची। कुल $eventCount कार्यक्रम उपलब्ध हैं।',
      language: _selectedLanguage,
    );
  }

  void _applyFilter(String filter) {
    setState(() {
      _selectedFilter = filter;
      final now = DateTime.now();
      final senior = ref.read(seniorProfileProvider).value;

      switch (filter) {
        case 'today':
          _filteredEvents = _events.where((event) => 
            event.startTime.year == now.year &&
            event.startTime.month == now.month &&
            event.startTime.day == now.day
          ).toList();
          break;
        case 'week':
          final weekEnd = now.add(Duration(days: 7));
          _filteredEvents = _events.where((event) => 
            event.startTime.isAfter(now) &&
            event.startTime.isBefore(weekEnd)
          ).toList();
          break;
        case 'joined':
          _filteredEvents = _events.where((event) => 
            senior?.joinedGroups.contains(event.groupId) ?? false
          ).toList();
          break;
        default:
          _filteredEvents = _events;
      }
      
      _filteredEvents.sort((a, b) => a.startTime.compareTo(b.startTime));
    });
  }

  Widget _buildEventCard(Event event) {
    final senior = ref.read(seniorProfileProvider).value;
    final userRSVP = event.getAttendeeStatus(senior?.id ?? '');
    final isJoinedGroup = senior?.joinedGroups.contains(event.groupId) ?? false;

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: InkWell(
          onTap: () => context.go('/events/${event.id}'),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with date and RSVP status
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Text(
                            event.startTime.day.toString(),
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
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
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 4),
                          Text(
                            '${event.formattedStartTime}',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (userRSVP != 'not_responded')
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: userRSVP == 'accepted' 
                              ? AppTheme.successColor
                              : userRSVP == 'maybe'
                                  ? AppTheme.warningColor
                                  : AppTheme.errorColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          RSVPStatus.fromString(userRSVP).displayName,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 16),
                
                // Description
                if (event.description.isNotEmpty)
                  Text(
                    event.description,
                    style: Theme.of(context).textTheme.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                SizedBox(height: 12),
                
                // Location and Group info
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(Icons.location_on, 
                               size: 16, color: AppTheme.textSecondary),
                          SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              event.location.placeName.isNotEmpty 
                                  ? event.location.placeName
                                  : 'Location TBD',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppTheme.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 16),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isJoinedGroup 
                            ? AppTheme.secondaryColor.withOpacity(0.1)
                            : AppTheme.divider,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isJoinedGroup ? 'Joined Group' : 'Available',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isJoinedGroup 
                              ? AppTheme.secondaryColor
                              : AppTheme.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                
                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => context.go('/events/${event.id}'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: Size(0, 44),
                        ),
                        child: Text('विवरण देखें / View Details'),
                      ),
                    ),
                    SizedBox(width: 12),
                    IconButton(
                      onPressed: () async {
                        await _speechService.speak(
                          '${event.title} कार्यक्रम। ${event.formattedDate} को ${event.formattedStartTime} बजे। ${event.location.placeName} में।',
                          language: _selectedLanguage,
                        );
                      },
                      icon: Icon(Icons.volume_up, size: 24),
                      style: IconButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                        foregroundColor: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String filter, String label, IconData icon) {
    final isSelected = _selectedFilter == filter;
    
    return GestureDetector(
      onTap: () {
        _applyFilter(filter);
        _speechService.speak('$label filter लगाया गया', language: _selectedLanguage);
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.primaryColor : AppTheme.divider,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.white : AppTheme.textSecondary,
            ),
            SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: isSelected ? Colors.white : AppTheme.textPrimary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: Text('कार्यक्रम / Events'),
        backgroundColor: AppTheme.primaryColor,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: 28),
          onPressed: () => context.go('/home'),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, size: 28),
            onPressed: _loadEvents,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips
          Container(
            padding: EdgeInsets.all(16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('all', 'सभी / All', Icons.list),
                  SizedBox(width: 12),
                  _buildFilterChip('today', 'आज / Today', Icons.today),
                  SizedBox(width: 12),
                  _buildFilterChip('week', 'सप्ताह / Week', Icons.date_range),
                  SizedBox(width: 12),
                  _buildFilterChip('joined', 'जुड़े हुए / Joined', Icons.group),
                ],
              ),
            ),
          ),
          
          // Events list
          Expanded(
            child: _isLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: AppTheme.primaryColor),
                        SizedBox(height: 16),
                        Text(
                          'कार्यक्रम लोड हो रहे हैं...\nLoading events...',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  )
                : _filteredEvents.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.event_busy,
                              size: 80,
                              color: AppTheme.textSecondary,
                            ),
                            SizedBox(height: 24),
                            Text(
                              'कोई कार्यक्रम नहीं मिला\nNo events found',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: AppTheme.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () => context.go('/groups'),
                              icon: Icon(Icons.group_add),
                              label: Text('समूह में जुड़ें / Join Groups'),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadEvents,
                        child: ListView.builder(
                          padding: EdgeInsets.all(16),
                          itemCount: _filteredEvents.length,
                          itemBuilder: (context, index) {
                            return _buildEventCard(_filteredEvents[index]);
                          },
                        ),
                      ),
          ),
        ],
      ),
      
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await _speechService.speak(
            'कार्यक्रम सूची में ${_filteredEvents.length} कार्यक्रम हैं। किसी भी कार्यक्रम पर tap करके विवरण देख सकते हैं।',
            language: _selectedLanguage,
          );
        },
        backgroundColor: AppTheme.accentColor,
        child: Icon(Icons.volume_up, size: 28),
      ),
    );
  }
}