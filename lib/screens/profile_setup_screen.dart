import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../services/speech_service.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';
import 'home_screen.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final SpeechService _speechService = SpeechService();
  
  // Form controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _religionController = TextEditingController();

  // Form state
  String _currentLanguage = 'hindi';
  bool _isLoading = false;
  
  // Interests and privacy settings
  final List<String> _availableInterests = [
    'Health & Wellness', 'Arts & Crafts', 'Music & Dance', 
    'Social Activities', 'Spiritual', 'Reading', 'Gardening', 
    'Cooking', 'Technology', 'Travel', 'Games', 'Exercise'
  ];
  
  final List<String> _hindiInterests = [
    'स्वास्थ्य और कल्याण', 'कला और शिल्प', 'संगीत और नृत्य', 
    'सामाजिक गतिविधियां', 'आध्यात्मिक', 'पढ़ना', 'बागवानी', 
    'खाना बनाना', 'तकनीक', 'यात्रा', 'खेल', 'व्यायाम'
  ];

  Set<String> _selectedInterests = {};
  bool _shareLocation = true;
  bool _shareContactInfo = false;
  bool _allowVolunteerContact = true;

  @override
  void initState() {
    super.initState();
    _speakWelcomeMessage();
  }

  void _speakWelcomeMessage() async {
    await Future.delayed(Duration(milliseconds: 500));
    await _speechService.speak(
      _currentLanguage == 'hindi'
          ? 'आइए आपकी प्रोफाइल बनाते हैं। अपनी जानकारी दर्ज करें। आप बोलकर भी भर सकते हैं।'
          : 'Let\'s create your profile. Enter your information. You can also speak to fill it.',
      language: _currentLanguage,
    );
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return _currentLanguage == 'hindi' 
          ? 'नाम आवश्यक है'
          : 'Name is required';
    }
    if (value.trim().length < 2) {
      return _currentLanguage == 'hindi'
          ? 'नाम कम से कम 2 अक्षर का होना चाहिए'
          : 'Name must be at least 2 characters';
    }
    return null;
  }

  String? _validateAge(String? value) {
    if (value == null || value.isEmpty) {
      return _currentLanguage == 'hindi' 
          ? 'उम्र आवश्यक है'
          : 'Age is required';
    }
    final age = int.tryParse(value);
    if (age == null || age < 50 || age > 120) {
      return _currentLanguage == 'hindi'
          ? 'उम्र 50 से 120 के बीच होनी चाहिए'
          : 'Age must be between 50 and 120';
    }
    return null;
  }

  void _toggleInterest(String interest) {
    setState(() {
      if (_selectedInterests.contains(interest)) {
        _selectedInterests.remove(interest);
        _speechService.speak(
          _currentLanguage == 'hindi' 
              ? '${_getInterestInHindi(interest)} हटाया गया'
              : '$interest removed',
          language: _currentLanguage,
        );
      } else {
        _selectedInterests.add(interest);
        _speechService.speak(
          _currentLanguage == 'hindi' 
              ? '${_getInterestInHindi(interest)} चुना गया'
              : '$interest selected',
          language: _currentLanguage,
        );
      }
    });
  }

  String _getInterestInHindi(String englishInterest) {
    int index = _availableInterests.indexOf(englishInterest);
    return index != -1 ? _hindiInterests[index] : englishInterest;
  }

  void _selectInterestsWithVoice() async {
    final result = await SeniorDialogs.showVoiceInput(
      context,
      title: _currentLanguage == 'hindi' ? 'रुचियां बोलें' : 'Speak Interests',
      prompt: _currentLanguage == 'hindi'
          ? 'आपकी रुचियां क्या हैं? जैसे: संगीत, खेल, खाना बनाना'
          : 'What are your interests? For example: music, games, cooking',
      language: _currentLanguage,
      listenDuration: 15,
    );

    if (result != null) {
      _processVoiceInterests(result);
    }
  }

  void _processVoiceInterests(String spokenInterests) {
    // Simple matching logic - in real app, use better NLP
    String lowerInput = spokenInterests.toLowerCase();
    
    for (int i = 0; i < _availableInterests.length; i++) {
      String englishInterest = _availableInterests[i].toLowerCase();
      String hindiInterest = _hindiInterests[i].toLowerCase();
      
      if (lowerInput.contains(englishInterest) || 
          lowerInput.contains(hindiInterest) ||
          _containsKeywords(lowerInput, englishInterest)) {
        _selectedInterests.add(_availableInterests[i]);
      }
    }
    
    setState(() {});
    
    _speechService.speak(
      _currentLanguage == 'hindi'
          ? '${_selectedInterests.length} रुचियां चुनी गईं'
          : '${_selectedInterests.length} interests selected',
      language: _currentLanguage,
    );
  }

  bool _containsKeywords(String input, String interest) {
    Map<String, List<String>> keywords = {
      'health & wellness': ['health', 'wellness', 'स्वास्थ्य', 'कल्याण'],
      'music & dance': ['music', 'dance', 'संगीत', 'नृत्य'],
      'cooking': ['cook', 'food', 'खाना', 'पकाना'],
      'social activities': ['social', 'friends', 'सामाजिक', 'दोस्त'],
      'reading': ['read', 'book', 'पढ़ना', 'किताब'],
      'gardening': ['garden', 'plant', 'बागवानी', 'पौधा'],
      'games': ['game', 'play', 'खेल', 'गेम'],
      'travel': ['travel', 'trip', 'यात्रा', 'घूमना'],
    };

    List<String>? interestKeywords = keywords[interest];
    if (interestKeywords != null) {
      return interestKeywords.any((keyword) => input.contains(keyword));
    }
    return false;
  }

  void _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      await _speechService.speak(
        _currentLanguage == 'hindi'
            ? 'कृपया सभी आवश्यक जानकारी भरें'
            : 'Please fill all required information',
        language: _currentLanguage,
      );
      return;
    }

    if (_selectedInterests.isEmpty) {
      await SeniorDialogs.showConfirmation(
        context,
        title: _currentLanguage == 'hindi' ? 'कोई रुचि नहीं' : 'No Interests',
        message: _currentLanguage == 'hindi'
            ? 'क्या आप बिना रुचि के आगे बढ़ना चाहते हैं? बाद में भी जोड़ सकते हैं।'
            : 'Do you want to proceed without interests? You can add them later.',
        confirmText: _currentLanguage == 'hindi' ? 'हाँ, आगे बढ़ें' : 'Yes, Proceed',
        language: _currentLanguage,
      );
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await _speechService.speak(
        _currentLanguage == 'hindi'
            ? 'प्रोफाइल सेव हो रही है...'
            : 'Saving profile...',
        language: _currentLanguage,
      );

      // Simulate saving profile
      await Future.delayed(Duration(seconds: 2));

      // Create senior profile (simulate)
      final profileData = {
        'name': _nameController.text.trim(),
        'age': int.parse(_ageController.text),
        'location': _locationController.text.trim(),
        'religion': _religionController.text.trim(),
        'language': _currentLanguage,
        'interests': _selectedInterests.toList(),
        'privacy': {
          'shareLocation': _shareLocation,
          'shareContactInfo': _shareContactInfo,
          'allowVolunteerContact': _allowVolunteerContact,
        }
      };

      await _speechService.speak(
        _currentLanguage == 'hindi'
            ? 'बधाई हो! आपकी प्रोफाइल तैयार हो गई। अब होम स्क्रीन पर जा रहे हैं।'
            : 'Congratulations! Your profile is ready. Going to home screen now.',
        language: _currentLanguage,
      );

      // Navigate to home screen
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => HomeScreen()),
        (route) => false,
      );

    } catch (e) {
      await SeniorDialogs.showError(
        context,
        title: _currentLanguage == 'hindi' ? 'त्रुटि' : 'Error',
        message: _currentLanguage == 'hindi'
            ? 'प्रोफाइल सेव करने में समस्या हुई।'
            : 'Failed to save profile.',
        onRetry: _saveProfile,
        language: _currentLanguage,
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentLanguage == 'hindi' ? 'प्रोफाइल सेटअप' : 'Profile Setup',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Basic Information Section
              SeniorCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _currentLanguage == 'hindi' 
                          ? 'व्यक्तिगत जानकारी'
                          : 'Personal Information',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 20),

                    // Name Field
                    SeniorVoiceTextField(
                      controller: _nameController,
                      labelText: _currentLanguage == 'hindi' ? 'आपका नाम' : 'Your Name',
                      hintText: _currentLanguage == 'hindi' ? 'राम शर्मा' : 'Ram Sharma',
                      prefixIcon: Icons.person,
                      validator: _validateName,
                      language: _currentLanguage,
                    ),
                    SizedBox(height: 20),

                    // Age Field
                    SeniorVoiceTextField(
                      controller: _ageController,
                      labelText: _currentLanguage == 'hindi' ? 'आपकी उम्र' : 'Your Age',
                      hintText: _currentLanguage == 'hindi' ? '65' : '65',
                      prefixIcon: Icons.cake,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(3),
                      ],
                      validator: _validateAge,
                      language: _currentLanguage,
                    ),
                    SizedBox(height: 20),

                    // Location Field (Optional)
                    SeniorVoiceTextField(
                      controller: _locationController,
                      labelText: _currentLanguage == 'hindi' ? 'आपका शहर (वैकल्पिक)' : 'Your City (Optional)',
                      hintText: _currentLanguage == 'hindi' ? 'मुंबई' : 'Mumbai',
                      prefixIcon: Icons.location_on,
                      language: _currentLanguage,
                    ),
                    SizedBox(height: 20),

                    // Religion Field (Optional)
                    SeniorVoiceTextField(
                      controller: _religionController,
                      labelText: _currentLanguage == 'hindi' ? 'धर्म (वैकल्पिक)' : 'Religion (Optional)',
                      hintText: _currentLanguage == 'hindi' ? 'हिंदू' : 'Hindu',
                      prefixIcon: Icons.wb_sunny,
                      language: _currentLanguage,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24),

              // Interests Section
              Text(
                _currentLanguage == 'hindi' ? 'आपकी रुचियां' : 'Your Interests',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 8),
              Text(
                _currentLanguage == 'hindi'
                    ? 'आपकी रुचि के अनुसार हम कार्यक्रम और समूह सुझाएंगे'
                    : 'We\'ll suggest events and groups based on your interests',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
              SizedBox(height: 16),

              SeniorCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _currentLanguage == 'hindi' 
                              ? 'रुचियां चुनें'
                              : 'Select Interests',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SeniorButton(
                          text: _currentLanguage == 'hindi' ? 'बोलकर चुनें' : 'Voice Select',
                          icon: Icons.mic,
                          onPressed: _selectInterestsWithVoice,
                          backgroundColor: AppTheme.accentColor,
                        ),
                      ],
                    ),
                    SizedBox(height: 16),

                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: _availableInterests.map((interest) {
                        final isSelected = _selectedInterests.contains(interest);
                        final displayText = _currentLanguage == 'hindi' 
                            ? _getInterestInHindi(interest)
                            : interest;
                        
                        return GestureDetector(
                          onTap: () => _toggleInterest(interest),
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected 
                                  ? AppTheme.primaryColor 
                                  : Colors.grey[200],
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected 
                                    ? AppTheme.primaryColor 
                                    : Colors.grey[400]!,
                                width: 2,
                              ),
                            ),
                            child: Text(
                              displayText,
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.black87,
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    
                    if (_selectedInterests.isNotEmpty) ...[
                      SizedBox(height: 16),
                      Text(
                        '${_selectedInterests.length} ${_currentLanguage == 'hindi' ? 'रुचियां चुनी गईं' : 'interests selected'}',
                        style: TextStyle(
                          color: AppTheme.successColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 24),

              // Privacy Settings Section
              Text(
                _currentLanguage == 'hindi' ? 'प्राइवेसी सेटिंग्स' : 'Privacy Settings',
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
                        _currentLanguage == 'hindi' 
                            ? 'अपना स्थान साझा करें'
                            : 'Share your location',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      subtitle: Text(
                        _currentLanguage == 'hindi'
                            ? 'पास के कार्यक्रम खोजने के लिए'
                            : 'To find nearby events and groups',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      value: _shareLocation,
                      onChanged: (value) {
                        setState(() {
                          _shareLocation = value;
                        });
                        _speechService.speak(
                          _currentLanguage == 'hindi'
                              ? value ? 'स्थान साझाकरण चालू किया गया' : 'स्थान साझाकरण बंद किया गया'
                              : value ? 'Location sharing enabled' : 'Location sharing disabled',
                          language: _currentLanguage,
                        );
                      },
                      activeColor: AppTheme.successColor,
                    ),
                    
                    SwitchListTile(
                      title: Text(
                        _currentLanguage == 'hindi' 
                            ? 'स्वयंसेवकों से संपर्क की अनुमति दें'
                            : 'Allow volunteer contact',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      subtitle: Text(
                        _currentLanguage == 'hindi'
                            ? 'आपातकाल में सहायता के लिए'
                            : 'For emergency assistance',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      value: _allowVolunteerContact,
                      onChanged: (value) {
                        setState(() {
                          _allowVolunteerContact = value;
                        });
                        _speechService.speak(
                          _currentLanguage == 'hindi'
                              ? value ? 'स्वयंसेवक संपर्क की अनुमति दी गई' : 'स्वयंसेवक संपर्क की अनुमति रद्द की गई'
                              : value ? 'Volunteer contact allowed' : 'Volunteer contact disabled',
                          language: _currentLanguage,
                        );
                      },
                      activeColor: AppTheme.successColor,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 40),

              // Save Profile Button
              SeniorButton(
                text: _currentLanguage == 'hindi' ? 'प्रोफाइल सेव करें' : 'Save Profile',
                icon: Icons.save,
                onPressed: _saveProfile,
                isLoading: _isLoading,
                backgroundColor: AppTheme.successColor,
                voiceText: _currentLanguage == 'hindi'
                    ? 'प्रोफाइल सेव करने के लिए दबाएं'
                    : 'Press to save profile',
                language: _currentLanguage,
              ),
              SizedBox(height: 100),
            ],
          ),
        ),
      ),
      floatingActionButton: VoiceAssistantButton(
        onPressed: () async {
          final result = await SeniorDialogs.showVoiceInput(
            context,
            title: _currentLanguage == 'hindi' ? 'वॉइस कमांड' : 'Voice Command',
            prompt: _currentLanguage == 'hindi'
                ? 'आप क्या करना चाहते हैं? नाम, उम्र, रुचियां या सेव?'
                : 'What would you like to do? Name, age, interests, or save?',
            language: _currentLanguage,
          );

          if (result != null) {
            String command = result.toLowerCase();
            if (command.contains('save') || command.contains('सेव')) {
              _saveProfile();
            } else if (command.contains('interest') || command.contains('रुचि')) {
              _selectInterestsWithVoice();
            }
          }
        },
        language: _currentLanguage,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _locationController.dispose();
    _religionController.dispose();
    super.dispose();
  }
}