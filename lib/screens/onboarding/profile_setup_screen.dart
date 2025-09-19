import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';
import '../../models/senior.dart';
import '../../models/group.dart';
import '../../providers/auth_provider.dart';
import '../../services/speech_service.dart';
import '../../services/firebase_service.dart';
import '../../utils/theme.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final SpeechService _speechService = SpeechService();
  
  String _selectedLanguage = 'hindi';
  List<String> _selectedInterests = [];
  List<String> _selectedDislikes = [];
  String? _selectedReligion;
  Position? _currentPosition;
  bool _isLoadingLocation = false;
  bool _shareWithNGO = false;
  int _currentStep = 0;
  
  final List<String> _religions = ['hindu', 'muslim', 'christian', 'sikh', 'buddhist', 'jain', 'other'];
  
  @override
  void initState() {
    super.initState();
    _initializeSpeech();
    _announceScreen();
    _getCurrentLocation();
  }

  Future<void> _initializeSpeech() async {
    await _speechService.initialize(language: _selectedLanguage);
  }

  Future<void> _announceScreen() async {
    await Future.delayed(Duration(milliseconds: 500));
    await _speechService.speak(
      'प्रोफाइल सेटअप। आपकी बुनियादी जानकारी भरते हैं।',
      language: _selectedLanguage,
    );
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied || 
          permission == LocationPermission.deniedForever) {
        throw Exception('Location permission denied');
      }

      // Get current position
      _currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );
      
      await _speechService.speak('स्थान की जानकारी मिल गई', language: _selectedLanguage);
    } catch (e) {
      print('Error getting location: $e');
      await _speechService.speak('स्थान की जानकारी नहीं मिली। बाद में सेट कर सकते हैं।', 
                               language: _selectedLanguage);
    } finally {
      setState(() {
        _isLoadingLocation = false;
      });
    }
  }

  Future<void> _nextStep() async {
    if (_currentStep == 0) {
      if (!_formKey.currentState!.validate()) {
        await _speechService.speak('कृपया सभी जानकारी सही तरीके से भरें', language: _selectedLanguage);
        return;
      }
      setState(() {
        _currentStep = 1;
      });
      await _speechService.speak('अब अपनी पसंद चुनें', language: _selectedLanguage);
    } else if (_currentStep == 1) {
      if (_selectedInterests.isEmpty) {
        await _speechService.speak('कम से कम एक गतिविधि चुनें', language: _selectedLanguage);
        return;
      }
      setState(() {
        _currentStep = 2;
      });
      await _speechService.speak('अंतिम जानकारी भरते हैं', language: _selectedLanguage);
    } else {
      await _saveProfile();
    }
  }

  Future<void> _previousStep() async {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
      if (_currentStep == 0) {
        await _speechService.speak('बुनियादी जानकारी भरें', language: _selectedLanguage);
      } else {
        await _speechService.speak('अपनी पसंद चुनें', language: _selectedLanguage);
      }
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate() || _selectedInterests.isEmpty) {
      await _speechService.speak('सभी जानकारी सही तरीके से भरें', language: _selectedLanguage);
      return;
    }

    try {
      await _speechService.speak('प्रोफाइल सेव हो रहा है...', language: _selectedLanguage);
      
      final user = ref.read(currentUserProvider);
      if (user == null) throw Exception('User not authenticated');

      final location = Location(
        lat: _currentPosition?.latitude ?? 18.5204, // Default to Pune
        lng: _currentPosition?.longitude ?? 73.8567,
        city: 'Pune', // This should be determined from geocoding
        areaRadiusKm: 2.0,
      );

      final senior = Senior(
        id: user.uid,
        name: _nameController.text.trim(),
        phone: user.phoneNumber ?? '',
        age: int.parse(_ageController.text),
        language: _selectedLanguage,
        likes: _selectedInterests,
        dislikes: _selectedDislikes,
        religion: _selectedReligion,
        location: location,
        shareWithNGO: _shareWithNGO,
        joinedGroups: [],
        eventsRSVP: {},
        createdAt: DateTime.now(),
      );

      final firebaseService = ref.read(firebaseServiceProvider);
      await firebaseService.saveSenior(senior);
      
      await _speechService.speak('प्रोफाइल सफलतापूर्वक बनाई गई। अब आप ऐप का उपयोग कर सकते हैं।', 
                               language: _selectedLanguage);
      
      context.go('/home');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving profile: ${e.toString()}'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      await _speechService.speak('प्रोफाइल सेव करने में समस्या हुई। कृपया दोबारा कोशिश करें।', 
                               language: _selectedLanguage);
    }
  }

  void _toggleInterest(String interest) {
    setState(() {
      if (_selectedInterests.contains(interest)) {
        _selectedInterests.remove(interest);
      } else {
        _selectedInterests.add(interest);
      }
    });
    
    final action = _selectedInterests.contains(interest) ? 'चुना' : 'हटाया';
    _speechService.speak('${InterestCategory.getDisplayName(interest)} $action', 
                        language: _selectedLanguage);
  }

  void _toggleDislike(String interest) {
    setState(() {
      if (_selectedDislikes.contains(interest)) {
        _selectedDislikes.remove(interest);
      } else {
        _selectedDislikes.add(interest);
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Widget _buildBasicInfoStep() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'बुनियादी जानकारी\nBasic Information',
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 32),
          
          // Name field
          Container(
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'आपका नाम / Your Name',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                SizedBox(height: 12),
                TextFormField(
                  controller: _nameController,
                  style: Theme.of(context).textTheme.bodyLarge,
                  decoration: InputDecoration(
                    hintText: 'श्री राम शर्मा',
                    prefixIcon: Icon(Icons.person, size: 28),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'नाम आवश्यक है';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 20),
          
          // Age field
          Container(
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'आपकी उम्र / Your Age',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                SizedBox(height: 12),
                TextFormField(
                  controller: _ageController,
                  keyboardType: TextInputType.number,
                  style: Theme.of(context).textTheme.bodyLarge,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(2),
                  ],
                  decoration: InputDecoration(
                    hintText: '65',
                    prefixIcon: Icon(Icons.cake, size: 28),
                    suffixText: 'साल',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'उम्र आवश्यक है';
                    }
                    final age = int.tryParse(value);
                    if (age == null || age < 55 || age > 100) {
                      return 'कृपया 55-100 के बीच उम्र दर्ज करें';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 20),
          
          // Language selection
          Container(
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'भाषा चुनें / Choose Language',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<String>(
                        title: Text('हिंदी', style: Theme.of(context).textTheme.bodyLarge),
                        value: 'hindi',
                        groupValue: _selectedLanguage,
                        onChanged: (value) {
                          setState(() {
                            _selectedLanguage = value!;
                          });
                          _speechService.changeLanguage(value!);
                        },
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<String>(
                        title: Text('मराठी', style: Theme.of(context).textTheme.bodyLarge),
                        value: 'marathi',
                        groupValue: _selectedLanguage,
                        onChanged: (value) {
                          setState(() {
                            _selectedLanguage = value!;
                          });
                          _speechService.changeLanguage(value!);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          if (_isLoadingLocation) ...[
            SizedBox(height: 20),
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'स्थान की जानकारी प्राप्त कर रहे हैं...\nGetting location information...',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInterestsStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'आपकी पसंद\nYour Interests',
          style: Theme.of(context).textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 16),
        
        Text(
          'आप किन गतिविधियों में रुचि रखते हैं? (कम से कम एक चुनें)',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppTheme.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 24),
        
        Expanded(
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
            child: GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 2.5,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: InterestCategory.available.length,
              itemBuilder: (context, index) {
                final interest = InterestCategory.available[index];
                final isSelected = _selectedInterests.contains(interest);
                
                return GestureDetector(
                  onTap: () => _toggleInterest(interest),
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected 
                          ? AppTheme.primaryColor.withOpacity(0.1)
                          : AppTheme.backgroundLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected 
                            ? AppTheme.primaryColor 
                            : AppTheme.divider,
                        width: isSelected ? 3 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isSelected ? Icons.check_circle : Icons.circle_outlined,
                          color: isSelected ? AppTheme.primaryColor : AppTheme.textSecondary,
                          size: 24,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            InterestCategory.getDisplayName(interest),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: isSelected ? AppTheme.primaryColor : AppTheme.textPrimary,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFinalStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'अंतिम जानकारी\nFinal Details',
          style: Theme.of(context).textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 32),
        
        // Religion selection
        Container(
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'धर्म (वैकल्पिक) / Religion (Optional)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedReligion,
                decoration: InputDecoration(
                  hintText: 'चुनें / Select',
                  prefixIcon: Icon(Icons.account_balance, size: 28),
                ),
                items: _religions.map((religion) {
                  return DropdownMenuItem(
                    value: religion,
                    child: Text(religion.toUpperCase(), 
                              style: Theme.of(context).textTheme.bodyLarge),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedReligion = value;
                  });
                },
              ),
            ],
          ),
        ),
        SizedBox(height: 20),
        
        // Privacy settings
        Container(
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'प्राइवेसी सेटिंग / Privacy Setting',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: 16),
              SwitchListTile(
                title: Text(
                  'NGO के साथ जानकारी साझा करें',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                subtitle: Text(
                  'स्वयंसेवकों को आपसे संपर्क करने में मदद मिलेगी',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                value: _shareWithNGO,
                onChanged: (value) {
                  setState(() {
                    _shareWithNGO = value;
                  });
                  final message = value 
                      ? 'जानकारी साझा करना चालू किया गया' 
                      : 'जानकारी साझा करना बंद किया गया';
                  _speechService.speak(message, language: _selectedLanguage);
                },
              ),
            ],
          ),
        ),
        SizedBox(height: 20),
        
        // Summary
        Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.successColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.successColor.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              Icon(Icons.check_circle, color: AppTheme.successColor, size: 48),
              SizedBox(height: 16),
              Text(
                'प्रोफाइल तैयार है!\nProfile Ready!',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppTheme.successColor,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8),
              Text(
                '${_selectedInterests.length} गतिविधियाँ चुनी गई हैं',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: Text('प्रोफाइल सेटअप'),
        backgroundColor: AppTheme.primaryColor,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Column(
            children: [
              // Progress indicator
              Container(
                margin: EdgeInsets.only(bottom: 32),
                child: Row(
                  children: List.generate(3, (index) {
                    return Expanded(
                      child: Container(
                        margin: EdgeInsets.symmetric(horizontal: 2),
                        height: 6,
                        decoration: BoxDecoration(
                          color: index <= _currentStep 
                              ? AppTheme.primaryColor 
                              : AppTheme.divider,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              
              Expanded(
                child: _currentStep == 0 
                    ? _buildBasicInfoStep()
                    : _currentStep == 1
                        ? _buildInterestsStep()
                        : _buildFinalStep(),
              ),
              
              SizedBox(height: 24),
              
              // Navigation buttons
              Row(
                children: [
                  if (_currentStep > 0)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _previousStep,
                        icon: Icon(Icons.arrow_back),
                        label: Text('पिछला'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: Size(0, 56),
                          side: BorderSide(color: AppTheme.textSecondary, width: 2),
                        ),
                      ),
                    ),
                  
                  if (_currentStep > 0) SizedBox(width: 16),
                  
                  Expanded(
                    flex: _currentStep == 0 ? 1 : 2,
                    child: ElevatedButton.icon(
                      onPressed: _nextStep,
                      icon: Icon(_currentStep == 2 
                          ? Icons.check 
                          : Icons.arrow_forward),
                      label: Text(_currentStep == 2 
                          ? 'शुरू करें / Start' 
                          : 'अगला / Next'),
                      style: SeniorButtonStyles.primaryLarge.copyWith(
                        minimumSize: MaterialStateProperty.all(Size(0, 56)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}