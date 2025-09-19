import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../services/speech_service.dart';
import '../../utils/theme.dart';

class PhoneLoginScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends ConsumerState<PhoneLoginScreen> {
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final SpeechService _speechService = SpeechService();
  
  bool _isListening = false;
  String _selectedLanguage = 'hindi';

  @override
  void initState() {
    super.initState();
    _initializeSpeech();
    _announceScreen();
  }

  Future<void> _initializeSpeech() async {
    await _speechService.initialize(language: _selectedLanguage);
  }

  Future<void> _announceScreen() async {
    await Future.delayed(Duration(milliseconds: 500));
    await _speechService.speak(
      'फोन नंबर दर्ज करके लॉगिन करें। Voice का उपयोग करने के लिए माइक बटन दबाएं।',
      language: _selectedLanguage,
    );
  }

  String? _validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'फोन नंबर आवश्यक है';
    }
    
    // Remove all non-digit characters
    String cleanNumber = value.replaceAll(RegExp(r'\D'), '');
    
    if (cleanNumber.length != 10) {
      return 'कृपया 10 अंकों का वैध फोन नंबर दर्ज करें';
    }
    
    return null;
  }

  Future<void> _startVoiceInput() async {
    if (_isListening) return;
    
    setState(() {
      _isListening = true;
    });

    try {
      await _speechService.speak('अपना फोन नंबर बोलें', language: _selectedLanguage);
      await Future.delayed(Duration(seconds: 2));
      
      await _speechService.startListening(
        onResult: (recognizedText) {
          // Extract numbers from recognized text
          String numbers = recognizedText.replaceAll(RegExp(r'\D'), '');
          if (numbers.length == 10) {
            _phoneController.text = numbers;
            _speechService.speak('फोन नंबर दर्ज किया गया: ${_formatPhoneNumber(numbers)}', 
                               language: _selectedLanguage);
          } else {
            _speechService.speak('कृपया 10 अंकों का वैध फोन नंबर बोलें', 
                               language: _selectedLanguage);
          }
          setState(() {
            _isListening = false;
          });
        },
        onPartialResult: (partialText) {
          // Show partial results for feedback
        },
        listenFor: 10,
      );
    } catch (e) {
      setState(() {
        _isListening = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Voice input में समस्या है। कृपया दोबारा कोशिश करें।'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  String _formatPhoneNumber(String phone) {
    if (phone.length == 10) {
      return '${phone.substring(0, 5)} ${phone.substring(5)}';
    }
    return phone;
  }

  Future<void> _submitPhoneNumber() async {
    if (!_formKey.currentState!.validate()) {
      await _speechService.speak('कृपया सही फोन नंबर दर्ज करें', language: _selectedLanguage);
      return;
    }

    final phoneNumber = '+91${_phoneController.text.replaceAll(RegExp(r'\D'), '')}';
    
    try {
      await _speechService.speak('OTP भेजा जा रहा है...', language: _selectedLanguage);
      await ref.read(authControllerProvider.notifier).signInWithPhone(phoneNumber);
      
      final authState = ref.read(authControllerProvider);
      if (authState.status == AuthStatus.error) {
        throw Exception(authState.error);
      }
      
      await _speechService.speak('OTP आपके फोन पर भेजा गया है', language: _selectedLanguage);
      context.go('/auth/otp?phone=${_phoneController.text}');
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      await _speechService.speak('कुछ समस्या हुई है। कृपया दोबारा कोशिश करें।', 
                               language: _selectedLanguage);
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: Text('लॉगिन'),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            onSelected: (language) {
              setState(() {
                _selectedLanguage = language;
              });
              _speechService.changeLanguage(language);
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'hindi', child: Text('हिंदी')),
              PopupMenuItem(value: 'marathi', child: Text('मराठी')),
              PopupMenuItem(value: 'english', child: Text('English')),
            ],
            icon: Icon(Icons.language, size: 28),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 40),
                
                // Welcome text
                Text(
                  'आपका स्वागत है!\nWelcome!',
                  style: Theme.of(context).textTheme.headlineLarge,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16),
                
                Text(
                  'सामुदायिक गतिविधियों में शामिल होने के लिए\nअपना फोन नंबर दर्ज करें',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 48),
                
                // Phone input section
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
                        'फोन नंबर / Phone Number',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      SizedBox(height: 16),
                      
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                            decoration: BoxDecoration(
                              border: Border.all(color: AppTheme.divider, width: 2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '+91',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ),
                          SizedBox(width: 12),
                          
                          Expanded(
                            child: TextFormField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              style: Theme.of(context).textTheme.bodyLarge,
                              validator: _validatePhoneNumber,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(10),
                              ],
                              decoration: InputDecoration(
                                hintText: '98765 43210',
                                hintStyle: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 18,
                                ),
                                suffixIcon: GestureDetector(
                                  onTap: _startVoiceInput,
                                  child: Container(
                                    margin: EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: _isListening ? AppTheme.accentColor : AppTheme.primaryColor,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      _isListening ? Icons.mic : Icons.mic_none,
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      if (_isListening) ...[
                        SizedBox(height: 16),
                        Row(
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.accentColor),
                              ),
                            ),
                            SizedBox(width: 12),
                            Text(
                              'सुन रहे हैं... Listening...',
                              style: TextStyle(
                                color: AppTheme.accentColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                
                SizedBox(height: 32),
                
                // Submit button
                ElevatedButton(
                  onPressed: authState.status == AuthStatus.loading ? null : _submitPhoneNumber,
                  style: SeniorButtonStyles.primaryLarge,
                  child: authState.status == AuthStatus.loading
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            ),
                            SizedBox(width: 12),
                            Text('भेजा जा रहा है...'),
                          ],
                        )
                      : Text('OTP भेजें / Send OTP'),
                ),
                
                SizedBox(height: 24),
                
                // Help text
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.successColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.successColor.withOpacity(0.3)),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppTheme.successColor,
                        size: 32,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'माइक बटन दबाकर अपना फोन नंबर बोलें\nया मैन्युअल रूप से टाइप करें',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                
                Spacer(),
                
                // Privacy note
                Text(
                  'आपका फोन नंबर सुरक्षित है और केवल लॉगिन के लिए उपयोग होगा।\nYour phone number is secure and only used for login.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}