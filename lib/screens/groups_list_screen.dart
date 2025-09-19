import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/firebase_service.dart';
import '../services/speech_service.dart';
import '../models/group.dart';
import '../providers/auth_provider.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';
import 'group_detail_screen.dart';

class GroupsListScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<GroupsListScreen> createState() => _GroupsListScreenState();
}

class _GroupsListScreenState extends ConsumerState<GroupsListScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  final SpeechService _speechService = SpeechService();
  
  List<Group> _groups = [];
  List<Group> _filteredGroups = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedInterest = 'All';
  String _currentLanguage = 'hindi';
  bool _isVoiceSearching = false;

  final List<String> _interests = [
    'All', 'Health & Wellness', 'Arts & Crafts', 'Social Activities', 
    'Spiritual', 'Gardening', 'Music & Dance', 'Reading', 'Games'
  ];

  @override
  void initState() {
    super.initState();
    _loadUserLanguage();
    _loadGroups();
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
          ? 'समुदाय समूह खोज रहे हैं। आप अपनी रुचि के अनुसार समूह में शामिल हो सकते हैं।'
          : 'Loading community groups. You can join groups based on your interests.',
      language: _currentLanguage,
    );
  }

  void _loadGroups() async {
    try {
      final groups = await _firebaseService.getGroups();
      setState(() {
        _groups = groups;
        _filteredGroups = groups;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorDialog('Failed to load groups: $e');
    }
  }

  void _filterGroups() {
    setState(() {
      _filteredGroups = _groups.where((group) {
        final matchesSearch = group.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                             group.description.toLowerCase().contains(_searchQuery.toLowerCase());
        final matchesInterest = _selectedInterest == 'All' || 
                               group.interests.any((interest) => 
                                 interest.toLowerCase().contains(_selectedInterest.toLowerCase()));
        return matchesSearch && matchesInterest;
      }).toList();
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
    _filterGroups();
  }

  void _onInterestChanged(String interest) {
    setState(() {
      _selectedInterest = interest;
    });
    _filterGroups();
    
    _speechService.speak(
      _currentLanguage == 'hindi' 
          ? '$interest में ${_filteredGroups.length} समूह मिले'
          : 'Found ${_filteredGroups.length} groups for $interest',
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
            ? 'आप किस प्रकार का समूह खोज रहे हैं?'
            : 'What type of group are you looking for?',
        language: _currentLanguage,
      );

      await _speechService.startListening(
        onResult: (result) {
          _onSearchChanged(result);
          _speechService.speak(
            _currentLanguage == 'hindi' 
                ? '${_filteredGroups.length} समूह मिले'
                : 'Found ${_filteredGroups.length} groups',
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
      onRetry: _loadGroups,
      language: _currentLanguage,
    );
  }

  void _navigateToGroup(Group group) {
    _speechService.speak(
      '${group.name} समूह का विवरण देख रहे हैं',
      language: _currentLanguage,
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GroupDetailScreen(group: group),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentLanguage == 'hindi' ? 'समुदाय समूह' : 'Community Groups',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? SeniorLoadingIndicator(
              message: _currentLanguage == 'hindi' 
                  ? 'समूह लोड हो रहे हैं...'
                  : 'Loading groups...',
            )
          : Column(
              children: [
                // Search and Filter Section
                Container(
                  color: Colors.blue.withOpacity(0.1),
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Search Field
                      SeniorVoiceTextField(
                        controller: TextEditingController(text: _searchQuery),
                        labelText: _currentLanguage == 'hindi' ? 'समूह खोजें' : 'Search Groups',
                        hintText: _currentLanguage == 'hindi' 
                            ? 'समूह का नाम...' 
                            : 'Group name...',
                        prefixIcon: Icons.search,
                        language: _currentLanguage,
                        onVoiceResult: _onSearchChanged,
                      ),
                      SizedBox(height: 16),
                      
                      // Interest Filter
                      Row(
                        children: [
                          Icon(Icons.interests, size: 24, color: Colors.blue),
                          SizedBox(width: 8),
                          Text(
                            _currentLanguage == 'hindi' ? 'रुचि:' : 'Interest:',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _interests.map((interest) {
                            final isSelected = interest == _selectedInterest;
                            return Padding(
                              padding: EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text(
                                  interest,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: isSelected ? Colors.white : Colors.blue,
                                  ),
                                ),
                                selected: isSelected,
                                onSelected: (selected) => _onInterestChanged(interest),
                                backgroundColor: Colors.white,
                                selectedColor: Colors.blue,
                                checkmarkColor: Colors.white,
                                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Groups List
                Expanded(
                  child: _filteredGroups.isEmpty
                      ? SeniorEmptyState(
                          icon: Icons.group_off,
                          title: _currentLanguage == 'hindi' 
                              ? 'कोई समूह नहीं मिले'
                              : 'No Groups Found',
                          message: _searchQuery.isNotEmpty
                              ? (_currentLanguage == 'hindi'
                                  ? '"$_searchQuery" के लिए कोई समूह नहीं मिले'
                                  : 'No groups found for "$_searchQuery"')
                              : (_currentLanguage == 'hindi'
                                  ? 'अभी कोई समूह उपलब्ध नहीं हैं'
                                  : 'No groups available at the moment'),
                          actionText: _searchQuery.isNotEmpty 
                              ? (_currentLanguage == 'hindi' ? 'खोज साफ़ करें' : 'Clear Search')
                              : null,
                          onAction: _searchQuery.isNotEmpty 
                              ? () => _onSearchChanged('')
                              : null,
                        )
                      : ListView.builder(
                          padding: EdgeInsets.all(16),
                          itemCount: _filteredGroups.length,
                          itemBuilder: (context, index) {
                            final group = _filteredGroups[index];
                            return GroupCard(
                              group: group,
                              onTap: () => _navigateToGroup(group),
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

class GroupCard extends StatelessWidget {
  final Group group;
  final VoidCallback onTap;
  final String language;

  const GroupCard({
    Key? key,
    required this.group,
    required this.onTap,
    this.language = 'hindi',
  }) : super(key: key);

  Color _getGroupColor(List<String> interests) {
    if (interests.any((i) => i.toLowerCase().contains('health'))) return Colors.red;
    if (interests.any((i) => i.toLowerCase().contains('arts'))) return Colors.purple;
    if (interests.any((i) => i.toLowerCase().contains('social'))) return Colors.blue;
    if (interests.any((i) => i.toLowerCase().contains('spiritual'))) return Colors.orange;
    if (interests.any((i) => i.toLowerCase().contains('music'))) return Colors.green;
    return AppTheme.primaryColor;
  }

  @override
  Widget build(BuildContext context) {
    final groupColor = _getGroupColor(group.interests);
    
    return SeniorCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Group Icon
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: groupColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: groupColor, width: 2),
                ),
                child: Icon(
                  Icons.people,
                  size: 30,
                  color: groupColor,
                ),
              ),
              SizedBox(width: 16),
              
              // Group Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 8),
                    
                    Row(
                      children: [
                        Icon(Icons.location_on, size: 16, color: AppTheme.textSecondary),
                        SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            group.meetingLocation?.name ?? 
                                (language == 'hindi' ? 'स्थान की जानकारी नहीं' : 'Location not specified'),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    
                    Row(
                      children: [
                        Icon(Icons.people, size: 16, color: AppTheme.textSecondary),
                        SizedBox(width: 4),
                        Text(
                          '${group.memberIds.length} ${language == 'hindi' ? 'सदस्य' : 'members'}',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    
                    Text(
                      group.description,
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
          
          // Interests Tags and Join Button
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: group.interests.take(3).map((interest) => Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: groupColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      interest,
                      style: TextStyle(
                        fontSize: 12,
                        color: groupColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  )).toList(),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: groupColor,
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