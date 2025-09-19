import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/speech_service.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';
import 'profile_setup_screen.dart';

class OnboardingWelcomeScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<OnboardingWelcomeScreen> createState() => _OnboardingWelcomeScreenState();
}

class _OnboardingWelcomeScreenState extends ConsumerState<OnboardingWelcomeScreen> {
  final PageController _pageController = PageController();
  final SpeechService _speechService = SpeechService();
  
  int _currentPage = 0;
  String _currentLanguage = 'hindi';

  final List<OnboardingPage> _pages = [];

  @override
  void initState() {
    super.initState();
    _initializePages();
    _speakWelcomeMessage();
  }

  void _initializePages() {
    _pages.addAll([
      OnboardingPage(
        icon: Icons.people,
        titleHindi: 'समुदाय से जुड़ें',
        titleEnglish: 'Connect with Community',
        descriptionHindi: 'अपने आसपास के बुजुर्गों से मिलें और नए दोस्त बनाएं। सामाजिक गतिविधियों में भाग लें और अकेलापन दूर करें।',
        descriptionEnglish: 'Meet seniors in your area and make new friends. Participate in social activities and overcome loneliness.',
        color: Colors.blue,
      ),
      OnboardingPage(
        icon: Icons.event,
        titleHindi: 'कार्यक्रमों में भाग लें',
        titleEnglish: 'Join Events',
        descriptionHindi: 'स्वास्थ्य, धर्म, मनोरंजन और शिक्षा से जुड़े विभिन्न कार्यक्रमों में भाग लें। अपनी रुचि के अनुसार गतिविधियां चुनें।',
        descriptionEnglish: 'Join various events related to health, religion, entertainment, and education. Choose activities based on your interests.',
        color: AppTheme.successColor,
      ),
      OnboardingPage(
        icon: Icons.mic,
        titleHindi: 'आवाज़ से नियंत्रण',
        titleEnglish: 'Voice Control',
        descriptionHindi: 'बोलकर ऐप का उपयोग करें। खोजें, जुड़ें और कार्य करें - सब कुछ आपकी आवाज़ से। तकनीक को आसान बनाया गया है।',
        descriptionEnglish: 'Use the app with your voice. Search, connect, and perform tasks - everything with your voice. Technology made simple.',
        color: AppTheme.accentColor,
      ),
      OnboardingPage(
        icon: Icons.volunteer_activism,
        titleHindi: 'सहायता प्राप्त करें',
        titleEnglish: 'Get Help',
        descriptionHindi: 'आपातकाल में तुरंत सहायता प्राप्त करें। प्रशिक्षित स्वयंसेवक और NGO हमेशा आपकी मदद के लिए तैयार हैं।',
        descriptionEnglish: 'Get immediate help in emergencies. Trained volunteers and NGOs are always ready to assist you.',
        color: Colors.orange,
      ),
    ]);
  }

  void _speakWelcomeMessage() async {
    await Future.delayed(Duration(milliseconds: 800));
    await _speechService.speak(
      _currentLanguage == 'hindi'
          ? 'सीनियर कम्युनिटी में आपका स्वागत है! आइए जानते हैं कि यह ऐप कैसे आपकी मदद कर सकता है।'
          : 'Welcome to Senior Community! Let\'s learn how this app can help you.',
      language: _currentLanguage,
    );
  }

  void _speakCurrentPage() async {
    if (_currentPage < _pages.length) {
      final page = _pages[_currentPage];
      await _speechService.speak(
        _currentLanguage == 'hindi' 
            ? '${page.titleHindi}। ${page.descriptionHindi}'
            : '${page.titleEnglish}। ${page.descriptionEnglish}',
        language: _currentLanguage,
      );
    }
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _finishOnboarding() {
    _speechService.speak(
      _currentLanguage == 'hindi'
          ? 'अब आइए आपकी प्रोफाइल बनाते हैं'
          : 'Now let\'s create your profile',
      language: _currentLanguage,
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ProfileSetupScreen(),
      ),
    );
  }

  void _skipOnboarding() async {
    final confirmed = await SeniorDialogs.showConfirmation(
      context,
      title: _currentLanguage == 'hindi' ? 'छोड़ें?' : 'Skip?',
      message: _currentLanguage == 'hindi'
          ? 'क्या आप परिचय छोड़कर सीधे प्रोफाइल सेटअप पर जाना चाहते हैं?'
          : 'Do you want to skip the introduction and go directly to profile setup?',
      confirmText: _currentLanguage == 'hindi' ? 'हाँ, छोड़ें' : 'Yes, Skip',
      cancelText: _currentLanguage == 'hindi' ? 'रद्द करें' : 'Cancel',
      language: _currentLanguage,
    );

    if (confirmed) {
      _finishOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top section with skip button
            Padding(
              padding: EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_currentPage + 1}/${_pages.length}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  TextButton(
                    onPressed: _skipOnboarding,
                    child: Text(
                      _currentLanguage == 'hindi' ? 'छोड़ें' : 'Skip',
                      style: TextStyle(
                        fontSize: 18,
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // PageView
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                  _speakCurrentPage();
                },
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Icon
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: page.color.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            page.icon,
                            size: 60,
                            color: page.color,
                          ),
                        ),
                        SizedBox(height: 40),

                        // Title
                        Text(
                          _currentLanguage == 'hindi' 
                              ? page.titleHindi 
                              : page.titleEnglish,
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: page.color,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 24),

                        // Description
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            _currentLanguage == 'hindi' 
                                ? page.descriptionHindi 
                                : page.descriptionEnglish,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              height: 1.6,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        SizedBox(height: 60),

                        // Illustration or additional info could go here
                        Container(
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: page.color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.mic,
                                color: page.color,
                                size: 24,
                              ),
                              SizedBox(width: 12),
                              Text(
                                _currentLanguage == 'hindi'
                                    ? 'वॉइस बटन दबाकर फिर से सुनें'
                                    : 'Press voice button to hear again',
                                style: TextStyle(
                                  color: page.color,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Page indicators
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (index) => Container(
                  width: 12,
                  height: 12,
                  margin: EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentPage == index
                        ? AppTheme.primaryColor
                        : AppTheme.textSecondary.withOpacity(0.3),
                  ),
                ),
              ),
            ),
            SizedBox(height: 30),

            // Navigation buttons
            Padding(
              padding: EdgeInsets.all(20),
              child: Row(
                children: [
                  if (_currentPage > 0) ...[
                    Expanded(
                      child: SeniorButton(
                        text: _currentLanguage == 'hindi' ? 'पिछला' : 'Previous',
                        icon: Icons.arrow_back,
                        onPressed: _previousPage,
                        backgroundColor: Colors.grey[300],
                        textColor: Colors.black87,
                        voiceText: _currentLanguage == 'hindi' 
                            ? 'पिछले पेज पर जाने के लिए दबाएं' 
                            : 'Press to go to previous page',
                        language: _currentLanguage,
                      ),
                    ),
                    SizedBox(width: 16),
                  ],
                  Expanded(
                    child: SeniorButton(
                      text: _currentPage == _pages.length - 1
                          ? (_currentLanguage == 'hindi' ? 'शुरू करें' : 'Get Started')
                          : (_currentLanguage == 'hindi' ? 'अगला' : 'Next'),
                      icon: _currentPage == _pages.length - 1
                          ? Icons.check
                          : Icons.arrow_forward,
                      onPressed: _nextPage,
                      backgroundColor: _pages[_currentPage].color,
                      voiceText: _currentPage == _pages.length - 1
                          ? (_currentLanguage == 'hindi' ? 'शुरू करने के लिए दबाएं' : 'Press to get started')
                          : (_currentLanguage == 'hindi' ? 'अगले पेज पर जाने के लिए दबाएं' : 'Press to go to next page'),
                      language: _currentLanguage,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
      floatingActionButton: VoiceAssistantButton(
        onPressed: _speakCurrentPage,
        language: _currentLanguage,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}

class OnboardingPage {
  final IconData icon;
  final String titleHindi;
  final String titleEnglish;
  final String descriptionHindi;
  final String descriptionEnglish;
  final Color color;

  OnboardingPage({
    required this.icon,
    required this.titleHindi,
    required this.titleEnglish,
    required this.descriptionHindi,
    required this.descriptionEnglish,
    required this.color,
  });
}