import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../services/speech_service.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';
import 'otp_verification_screen.dart';

class PhoneLoginScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends ConsumerState<PhoneLoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final SpeechService _speechService = SpeechService();
  final _formKey = GlobalKey<FormState>();
  
  bool _isLoading = false;
  String _currentLanguage = 'hindi';

  @override
  void initState() {
    super.initState();
    _speakWelcomeMessage();
  }

  void _speakWelcomeMessage() async {
    await Future.delayed(Duration(milliseconds: 500));
    await _speechService.speak(
      _currentLanguage == 'hindi'
          ? 'नमस्कार! कृपया अपना फोन नंबर दर्ज करें। आप बोलकर भी नंबर दे सकते हैं।'
          : 'Hello! Please enter your phone number. You can also speak your number.',
      language: _currentLanguage,
    );
  }

  String? _validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return _currentLanguage == 'hindi' 
          ? 'फोन नंबर आवश्यक है'
          : 'Phone number is required';
    }
    
    // Remove any spaces or special characters
    String cleanNumber = value.replaceAll(RegExp(r'[^\d]'), '');
    
    if (cleanNumber.length != 10) {
      return _currentLanguage == 'hindi'
          ? 'फोन नंबर 10 अंकों का होना चाहिए'
          : 'Phone number must be 10 digits';
    }
    
    if (!RegExp(r'^[6-9]').hasMatch(cleanNumber)) {
      return _currentLanguage == 'hindi'
          ? 'फोन नंबर 6, 7, 8, या 9 से शुरू होना चाहिए'
          : 'Phone number must start with 6, 7, 8, or 9';
    }
    
    return null;
  }

  void _onPhoneNumberChange(String value) {
    // Auto-format phone number as user types
    String cleaned = value.replaceAll(RegExp(r'[^\d]'), '');
    if (cleaned.length <= 10) {
      if (cleaned.length > 5) {
        _phoneController.text = '${cleaned.substring(0, 5)} ${cleaned.substring(5)}';
      } else {
        _phoneController.text = cleaned;
      }
      _phoneController.selection = TextSelection.fromPosition(
        TextPosition(offset: _phoneController.text.length),
      );
    }
  }

  void _onVoicePhoneNumber(String spokenNumber) {
    // Convert spoken numbers to digits
    String digits = _convertSpokenToDigits(spokenNumber);
    if (digits.isNotEmpty) {
      _phoneController.text = digits;
      _onPhoneNumberChange(digits);
      
      _speechService.speak(
        _currentLanguage == 'hindi'
            ? 'फोन नंबर $digits दर्ज किया गया'
            : 'Phone number $digits entered',
        language: _currentLanguage,
      );
    }
  }

  String _convertSpokenToDigits(String spoken) {
    final hindiNumbers = {
      'शून्य': '0', 'एक': '1', 'दो': '2', 'तीन': '3', 'चार': '4',
      'पांच': '5', 'छह': '6', 'सात': '7', 'आठ': '8', 'नौ': '9',
      'zero': '0', 'one': '1', 'two': '2', 'three': '3', 'four': '4',
      'five': '5', 'six': '6', 'seven': '7', 'eight': '8', 'nine': '9'
    };
    
    String result = spoken.toLowerCase();
    hindiNumbers.forEach((word, digit) {
      result = result.replaceAll(word, digit);
    });
    
    // Extract only digits
    return result.replaceAll(RegExp(r'[^\d]'), '');
  }

  void _sendOTP() async {
    if (!_formKey.currentState!.validate()) {
      await _speechService.speak(
        _currentLanguage == 'hindi'
            ? 'कृपया सही फोन नंबर दर्ज करें'
            : 'Please enter a valid phone number',
        language: _currentLanguage,
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      String phoneNumber = '+91${_phoneController.text.replaceAll(' ', '')}';
      
      await _speechService.speak(
        _currentLanguage == 'hindi'
            ? 'OTP भेजा जा रहा है...'
            : 'Sending OTP...',
        language: _currentLanguage,
      );

      // Simulate OTP sending
      await Future.delayed(Duration(seconds: 2));
      
      await _speechService.speak(
        _currentLanguage == 'hindi'
            ? 'OTP सफलतापूर्वक भेजा गया। कृपया अपने SMS की जांच करें।'
            : 'OTP sent successfully. Please check your SMS.',
        language: _currentLanguage,
      );

      // Navigate to OTP verification
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => OTPVerificationScreen(
            phoneNumber: phoneNumber,
          ),
        ),
      );

    } catch (e) {
      await SeniorDialogs.showError(
        context,
        title: _currentLanguage == 'hindi' ? 'त्रुटि' : 'Error',
        message: _currentLanguage == 'hindi'
            ? 'OTP भेजने में समस्या हुई। कृपया दोबारा कोशिश करें।'
            : 'Failed to send OTP. Please try again.',
        onRetry: _sendOTP,
        language: _currentLanguage,
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _changeLanguage() async {
    final languages = ['hindi', 'english', 'marathi'];
    final languageNames = ['हिंदी', 'English', 'मराठी'];
    
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'भाषा चुनें / Select Language',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 20),
            ...languages.asMap().entries.map((entry) {
              int index = entry.key;
              String lang = entry.value;
              return SeniorListTile(
                leadingIcon: Icons.language,
                title: languageNames[index],
                onTap: () {
                  setState(() {
                    _currentLanguage = lang;
                  });
                  Navigator.pop(context);
                  _speechService.speak(
                    lang == 'hindi' ? 'हिंदी चुनी गई' :
                    lang == 'english' ? 'English selected' : 'मराठी चुनली',
                    language: lang,
                  );
                },
                iconColor: _currentLanguage == lang ? AppTheme.successColor : AppTheme.textSecondary,
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 40),
                
                // Header Section
                SeniorCard(
                  backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                  child: Column(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.phone_android,
                          size: 50,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 20),
                      Text(
                        _currentLanguage == 'hindi'
                            ? 'सीनियर कम्युनिटी'
                            : 'Senior Community',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 8),
                      Text(
                        _currentLanguage == 'hindi'
                            ? 'अपने समुदाय से जुड़ें'
                            : 'Connect with your community',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 40),

                // Phone Input Section
                Text(
                  _currentLanguage == 'hindi' 
                      ? 'लॉगिन करें'
                      : 'Login',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 20),

                SeniorVoiceTextField(
                  controller: _phoneController,
                  labelText: _currentLanguage == 'hindi' 
                      ? 'मोबाइल नंबर'
                      : 'Mobile Number',
                  hintText: _currentLanguage == 'hindi'
                      ? '98765 43210'
                      : '98765 43210',
                  prefixIcon: Icons.phone,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(11), // 10 digits + 1 space
                  ],
                  validator: _validatePhoneNumber,
                  language: _currentLanguage,
                  onVoiceResult: _onVoicePhoneNumber,
                ),
                SizedBox(height: 12),
                
                // Helper Text
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.accentColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppTheme.accentColor,
                        size: 24,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _currentLanguage == 'hindi'
                              ? 'माइक बटन दबाकर अपना नंबर बोल सकते हैं'
                              : 'Press the mic button to speak your number',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.accentColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 40),

                // Send OTP Button
                SeniorButton(
                  text: _currentLanguage == 'hindi' 
                      ? 'OTP भेजें'
                      : 'Send OTP',
                  icon: Icons.send,
                  onPressed: _sendOTP,
                  isLoading: _isLoading,
                  backgroundColor: AppTheme.successColor,
                  voiceText: _currentLanguage == 'hindi'
                      ? 'OTP भेजने के लिए दबाएं'
                      : 'Press to send OTP',
                  language: _currentLanguage,
                ),
                SizedBox(height: 20),

                // Language Change Button
                SeniorButton(
                  text: _currentLanguage == 'hindi'
                      ? 'भाषा बदलें'
                      : 'Change Language',
                  icon: Icons.language,
                  onPressed: _changeLanguage,
                  backgroundColor: Colors.grey[300],
                  textColor: Colors.black87,
                  voiceText: _currentLanguage == 'hindi'
                      ? 'भाषा बदलने के लिए दबाएं'
                      : 'Press to change language',
                  language: _currentLanguage,
                ),
                SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: VoiceAssistantButton(
        onPressed: () async {
          final result = await SeniorDialogs.showVoiceInput(
            context,
            title: _currentLanguage == 'hindi' ? 'फोन नंबर बोलें' : 'Speak Phone Number',
            prompt: _currentLanguage == 'hindi'
                ? 'कृपया अपना 10 अंकों का फोन नंबर बोलें'
                : 'Please speak your 10-digit phone number',
            language: _currentLanguage,
            listenDuration: 10,
          );

          if (result != null) {
            _onVoicePhoneNumber(result);
          }
        },
        language: _currentLanguage,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }
}