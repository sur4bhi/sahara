import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../services/speech_service.dart';
import '../../utils/theme.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  final SpeechService _speechService = SpeechService();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  String _selectedLanguage = 'hindi';
  int _currentStep = 0;

  final List<Map<String, dynamic>> _onboardingSteps = [
    {
      'icon': Icons.elderly,
      'titleHindi': 'आपका स्वागत है!',
      'titleEnglish': 'Welcome!',
      'descriptionHindi': 'समुदाय सेवा ऐप में आपका स्वागत है। यहाँ आप अपने आस-पास के सामुदायिक कार्यक्रमों में भाग ले सकते हैं।',
      'descriptionEnglish': 'Welcome to the Community Service app. Here you can participate in local community activities.',
      'voiceMessageHindi': 'नमस्ते! समुदाय सेवा ऐप में आपका स्वागत है। यह ऐप आपको अपने आस-पास की गतिविधियों से जुड़ने में मदद करेगा।',
    },
    {
      'icon': Icons.group,
      'titleHindi': 'समुदाय में जुड़ें',
      'titleEnglish': 'Join Community',
      'descriptionHindi': 'अपनी रुचियों के अनुसार स्थानीय समूहों में शामिल हों। योग, मंदिर यात्रा, पढ़ने का समूह, और बहुत कुछ।',
      'descriptionEnglish': 'Join local groups based on your interests. Yoga, temple visits, reading groups, and much more.',
      'voiceMessageHindi': 'आप अपनी पसंद के अनुसार अलग-अलग समूहों में शामिल हो सकते हैं। योग, धर्म, पढ़ाई, या अन्य गतिविधियाँ।',
    },
    {
      'icon': Icons.event,
      'titleHindi': 'कार्यक्रमों में भाग लें',
      'titleEnglish': 'Join Events',
      'descriptionHindi': 'नियमित कार्यक्रमों की जानकारी पाएं। स्वास्थ्य जाँच, सांस्कृतिक कार्यक्रम, प्रकृति भ्रमण।',
      'descriptionEnglish': 'Get updates on regular events. Health checkups, cultural programs, nature walks.',
      'voiceMessageHindi': 'आपको नियमित रूप से कार्यक्रमों की जानकारी मिलती रहेगी। स्वास्थ्य, मनोरंजन, और सामाजिक गतिविधियाँ।',
    },
    {
      'icon': Icons.mic,
      'titleHindi': 'आवाज़ से उपयोग करें',
      'titleEnglish': 'Voice Control',
      'descriptionHindi': 'माइक बटन दबाकर बोलें। "कार्यक्रम खोजें", "स्वयंसेवक को कॉल करें" जैसे आदेश दे सकते हैं।',
      'descriptionEnglish': 'Press the mic button and speak. You can say "find events", "call volunteer" and other commands.',
      'voiceMessageHindi': 'इस ऐप को आप आवाज़ से भी चला सकते हैं। माइक बटन दबाकर अपने आदेश बोलें।',
    },
  ];

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _initializeSpeech();
    _announceWelcome();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    ));

    _slideAnimation = Tween<Offset>(
      begin: Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _animationController.forward();
  }

  Future<void> _initializeSpeech() async {
    await _speechService.initialize(language: _selectedLanguage);
  }

  Future<void> _announceWelcome() async {
    await Future.delayed(Duration(milliseconds: 800));
    if (_currentStep < _onboardingSteps.length) {
      await _speechService.speak(
        _onboardingSteps[_currentStep]['voiceMessageHindi'],
        language: _selectedLanguage,
      );
    }
  }

  Future<void> _nextStep() async {
    if (_currentStep < _onboardingSteps.length - 1) {
      setState(() {
        _currentStep++;
      });
      
      _animationController.reset();
      _animationController.forward();
      
      await Future.delayed(Duration(milliseconds: 300));
      await _speechService.speak(
        _onboardingSteps[_currentStep]['voiceMessageHindi'],
        language: _selectedLanguage,
      );
    } else {
      // Go to profile setup
      await _speechService.speak('अब आपकी जानकारी भरते हैं', language: _selectedLanguage);
      context.go('/onboarding/profile-setup');
    }
  }

  Future<void> _previousStep() async {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
      
      _animationController.reset();
      _animationController.forward();
      
      await Future.delayed(Duration(milliseconds: 300));
      await _speechService.speak(
        _onboardingSteps[_currentStep]['voiceMessageHindi'],
        language: _selectedLanguage,
      );
    }
  }

  void _skipOnboarding() async {
    await _speechService.speak('profile setup पर जा रहे हैं', language: _selectedLanguage);
    context.go('/onboarding/profile-setup');
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentStepData = _onboardingSteps[_currentStep];
    
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: Text('परिचय / Introduction'),
        backgroundColor: AppTheme.primaryColor,
        actions: [
          TextButton(
            onPressed: _skipOnboarding,
            child: Text(
              'Skip',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        ],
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
                  children: List.generate(_onboardingSteps.length, (index) {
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
                child: AnimatedBuilder(
                  animation: _animationController,
                  builder: (context, child) {
                    return FadeTransition(
                      opacity: _fadeAnimation,
                      child: SlideTransition(
                        position: _slideAnimation,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Icon
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                color: AppTheme.primaryColor.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                currentStepData['icon'],
                                size: 60,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                            SizedBox(height: 40),
                            
                            // Title
                            Text(
                              currentStepData['titleHindi'],
                              style: Theme.of(context).textTheme.headlineLarge,
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 8),
                            
                            Text(
                              currentStepData['titleEnglish'],
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: AppTheme.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 32),
                            
                            // Description
                            Container(
                              padding: EdgeInsets.all(24),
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
                                children: [
                                  Text(
                                    currentStepData['descriptionHindi'],
                                    style: Theme.of(context).textTheme.bodyLarge,
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(height: 16),
                                  Text(
                                    currentStepData['descriptionEnglish'],
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: AppTheme.textSecondary,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                            
                            SizedBox(height: 40),
                            
                            // Voice replay button
                            OutlinedButton.icon(
                              onPressed: () async {
                                await _speechService.speak(
                                  currentStepData['voiceMessageHindi'],
                                  language: _selectedLanguage,
                                );
                              },
                              icon: Icon(Icons.volume_up, size: 24),
                              label: Text('दोबारा सुनें / Replay'),
                              style: OutlinedButton.styleFrom(
                                minimumSize: Size(200, 48),
                                side: BorderSide(color: AppTheme.primaryColor, width: 2),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              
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
                      icon: Icon(_currentStep == _onboardingSteps.length - 1 
                          ? Icons.check 
                          : Icons.arrow_forward),
                      label: Text(_currentStep == _onboardingSteps.length - 1 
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