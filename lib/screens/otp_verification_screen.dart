import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../services/speech_service.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';
import 'onboarding_welcome_screen.dart';

class OTPVerificationScreen extends ConsumerStatefulWidget {
  final String phoneNumber;

  const OTPVerificationScreen({Key? key, required this.phoneNumber}) : super(key: key);

  @override
  ConsumerState<OTPVerificationScreen> createState() => _OTPVerificationScreenState();
}

class _OTPVerificationScreenState extends ConsumerState<OTPVerificationScreen> {
  final List<TextEditingController> _otpControllers = List.generate(6, (index) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());
  final SpeechService _speechService = SpeechService();
  
  bool _isLoading = false;
  bool _isResending = false;
  String _currentLanguage = 'hindi';
  Timer? _resendTimer;
  int _resendCountdown = 30;
  String _enteredOTP = '';

  @override
  void initState() {
    super.initState();
    _startResendTimer();
    _speakWelcomeMessage();
  }

  void _speakWelcomeMessage() async {
    await Future.delayed(Duration(milliseconds: 500));
    String maskedNumber = widget.phoneNumber.replaceRange(5, 10, '*****');
    await _speechService.speak(
      _currentLanguage == 'hindi'
          ? '$maskedNumber पर भेजा गया 6 अंकों का OTP दर्ज करें। आप OTP बोल भी सकते हैं।'
          : 'Enter the 6-digit OTP sent to $maskedNumber. You can also speak the OTP.',
      language: _currentLanguage,
    );
  }

  void _startResendTimer() {
    _resendCountdown = 30;
    _resendTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_resendCountdown > 0) {
        setState(() {
          _resendCountdown--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  void _onOTPChanged(String value, int index) {
    if (value.isNotEmpty && index < 5) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }

    // Update entered OTP
    _enteredOTP = _otpControllers.map((controller) => controller.text).join();
    
    // Auto-verify when all 6 digits are entered
    if (_enteredOTP.length == 6) {
      _verifyOTP();
    }
  }

  void _onVoiceOTP(String spokenOTP) {
    String digits = _convertSpokenToDigits(spokenOTP);
    if (digits.length == 6) {
      for (int i = 0; i < 6; i++) {
        _otpControllers[i].text = digits[i];
      }
      _enteredOTP = digits;
      
      _speechService.speak(
        _currentLanguage == 'hindi'
            ? 'OTP $digits दर्ज किया गया'
            : 'OTP $digits entered',
        language: _currentLanguage,
      );
      
      // Auto-verify
      _verifyOTP();
    } else {
      _speechService.speak(
        _currentLanguage == 'hindi'
            ? 'कृपया 6 अंकों का OTP बोलें'
            : 'Please speak a 6-digit OTP',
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
    
    return result.replaceAll(RegExp(r'[^\d]'), '');
  }

  void _verifyOTP() async {
    if (_enteredOTP.length != 6) {
      await _speechService.speak(
        _currentLanguage == 'hindi'
            ? 'कृपया पूरा 6 अंकों का OTP दर्ज करें'
            : 'Please enter complete 6-digit OTP',
        language: _currentLanguage,
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await _speechService.speak(
        _currentLanguage == 'hindi'
            ? 'OTP सत्यापित कर रहे हैं...'
            : 'Verifying OTP...',
        language: _currentLanguage,
      );

      // Simulate OTP verification
      await Future.delayed(Duration(seconds: 2));
      
      // For demo, accept any 6-digit OTP
      if (_enteredOTP == '123456' || _enteredOTP.length == 6) {
        await _speechService.speak(
          _currentLanguage == 'hindi'
              ? 'सत्यापन सफल! आपका स्वागत है।'
              : 'Verification successful! Welcome.',
          language: _currentLanguage,
        );

        // Navigate to onboarding
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => OnboardingWelcomeScreen(),
          ),
        );
      } else {
        throw Exception('Invalid OTP');
      }

    } catch (e) {
      await SeniorDialogs.showError(
        context,
        title: _currentLanguage == 'hindi' ? 'गलत OTP' : 'Invalid OTP',
        message: _currentLanguage == 'hindi'
            ? 'गलत OTP दर्ज किया गया। कृपया दोबारा कोशिश करें।'
            : 'Invalid OTP entered. Please try again.',
        onRetry: () {
          // Clear OTP fields
          for (var controller in _otpControllers) {
            controller.clear();
          }
          _enteredOTP = '';
          _focusNodes[0].requestFocus();
        },
        language: _currentLanguage,
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _resendOTP() async {
    if (_isResending || _resendCountdown > 0) return;

    setState(() {
      _isResending = true;
    });

    try {
      await _speechService.speak(
        _currentLanguage == 'hindi'
            ? 'नया OTP भेजा जा रहा है...'
            : 'Sending new OTP...',
        language: _currentLanguage,
      );

      // Simulate resending OTP
      await Future.delayed(Duration(seconds: 2));
      
      await _speechService.speak(
        _currentLanguage == 'hindi'
            ? 'नया OTP भेजा गया। कृपया अपने SMS की जांच करें।'
            : 'New OTP sent. Please check your SMS.',
        language: _currentLanguage,
      );

      _startResendTimer();

    } catch (e) {
      await SeniorDialogs.showError(
        context,
        title: _currentLanguage == 'hindi' ? 'त्रुटि' : 'Error',
        message: _currentLanguage == 'hindi'
            ? 'OTP भेजने में समस्या हुई।'
            : 'Failed to send OTP.',
        language: _currentLanguage,
      );
    } finally {
      setState(() {
        _isResending = false;
      });
    }
  }

  void _clearOTP() {
    for (var controller in _otpControllers) {
      controller.clear();
    }
    _enteredOTP = '';
    _focusNodes[0].requestFocus();
    
    _speechService.speak(
      _currentLanguage == 'hindi'
          ? 'OTP साफ़ किया गया'
          : 'OTP cleared',
      language: _currentLanguage,
    );
  }

  @override
  Widget build(BuildContext context) {
    String maskedNumber = widget.phoneNumber.replaceRange(5, 10, '*****');
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentLanguage == 'hindi' ? 'OTP सत्यापन' : 'OTP Verification',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppTheme.successColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20),

              // Header Section
              SeniorCard(
                backgroundColor: AppTheme.successColor.withOpacity(0.1),
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppTheme.successColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.message,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 20),
                    Text(
                      _currentLanguage == 'hindi'
                          ? 'OTP सत्यापन'
                          : 'OTP Verification',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.successColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 12),
                    Text(
                      _currentLanguage == 'hindi'
                          ? '$maskedNumber पर भेजे गए 6 अंकों का OTP दर्ज करें'
                          : 'Enter the 6-digit OTP sent to $maskedNumber',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 40),

              // OTP Input Section
              Text(
                _currentLanguage == 'hindi' ? 'OTP दर्ज करें' : 'Enter OTP',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 20),

              // OTP Input Fields
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(6, (index) {
                  return Container(
                    width: 50,
                    height: 60,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _otpControllers[index].text.isNotEmpty
                            ? AppTheme.successColor
                            : AppTheme.textSecondary.withOpacity(0.3),
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      controller: _otpControllers[index],
                      focusNode: _focusNodes[index],
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      maxLength: 1,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: InputDecoration(
                        counterText: '',
                        border: InputBorder.none,
                      ),
                      onChanged: (value) => _onOTPChanged(value, index),
                    ),
                  );
                }),
              ),
              SizedBox(height: 20),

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
                      Icons.mic,
                      color: AppTheme.accentColor,
                      size: 24,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _currentLanguage == 'hindi'
                            ? 'वॉइस बटन दबाकर OTP बोल सकते हैं'
                            : 'Press voice button to speak OTP',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.accentColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 30),

              // Verify Button
              SeniorButton(
                text: _currentLanguage == 'hindi' ? 'सत्यापित करें' : 'Verify OTP',
                icon: Icons.verified,
                onPressed: _enteredOTP.length == 6 ? _verifyOTP : null,
                isLoading: _isLoading,
                backgroundColor: AppTheme.successColor,
                voiceText: _currentLanguage == 'hindi'
                    ? 'OTP सत्यापित करने के लिए दबाएं'
                    : 'Press to verify OTP',
                language: _currentLanguage,
              ),
              SizedBox(height: 16),

              // Clear OTP Button
              SeniorButton(
                text: _currentLanguage == 'hindi' ? 'OTP साफ़ करें' : 'Clear OTP',
                icon: Icons.clear,
                onPressed: _clearOTP,
                backgroundColor: Colors.grey[300],
                textColor: Colors.black87,
                voiceText: _currentLanguage == 'hindi'
                    ? 'OTP साफ़ करने के लिए दबाएं'
                    : 'Press to clear OTP',
                language: _currentLanguage,
              ),
              SizedBox(height: 30),

              // Resend OTP Section
              Center(
                child: Column(
                  children: [
                    if (_resendCountdown > 0)
                      Text(
                        _currentLanguage == 'hindi'
                            ? '$_resendCountdown सेकंड में दोबारा भेज सकते हैं'
                            : 'Resend OTP in $_resendCountdown seconds',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      )
                    else
                      SeniorButton(
                        text: _currentLanguage == 'hindi' ? 'OTP दोबारा भेजें' : 'Resend OTP',
                        icon: Icons.refresh,
                        onPressed: _resendOTP,
                        isLoading: _isResending,
                        backgroundColor: AppTheme.accentColor,
                        voiceText: _currentLanguage == 'hindi'
                            ? 'OTP दोबारा भेजने के लिए दबाएं'
                            : 'Press to resend OTP',
                        language: _currentLanguage,
                      ),
                  ],
                ),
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
            title: _currentLanguage == 'hindi' ? 'OTP बोलें' : 'Speak OTP',
            prompt: _currentLanguage == 'hindi'
                ? 'कृपया अपना 6 अंकों का OTP बोलें'
                : 'Please speak your 6-digit OTP',
            language: _currentLanguage,
            listenDuration: 8,
          );

          if (result != null) {
            _onVoiceOTP(result);
          }
        },
        language: _currentLanguage,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }
}