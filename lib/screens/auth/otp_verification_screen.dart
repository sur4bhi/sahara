import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:async';
import '../../providers/auth_provider.dart';
import '../../services/speech_service.dart';
import '../../utils/theme.dart';

class OtpVerificationScreen extends ConsumerStatefulWidget {
  final String phoneNumber;

  const OtpVerificationScreen({
    Key? key,
    required this.phoneNumber,
  }) : super(key: key);

  @override
  ConsumerState<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  final List<TextEditingController> _otpControllers = List.generate(6, (index) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());
  final SpeechService _speechService = SpeechService();
  
  Timer? _timer;
  int _remainingTime = 60;
  bool _isResending = false;
  bool _isListening = false;
  String _selectedLanguage = 'hindi';

  @override
  void initState() {
    super.initState();
    _initializeSpeech();
    _announceScreen();
    _startTimer();
  }

  Future<void> _initializeSpeech() async {
    await _speechService.initialize(language: _selectedLanguage);
  }

  Future<void> _announceScreen() async {
    await Future.delayed(Duration(milliseconds: 500));
    await _speechService.speak(
      'OTP verification screen। ${widget.phoneNumber} पर भेजे गए 6 अंकों का कोड दर्ज करें।',
      language: _selectedLanguage,
    );
  }

  void _startTimer() {
    _remainingTime = 60;
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_remainingTime > 0) {
        setState(() {
          _remainingTime--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  String get _timerText {
    int minutes = _remainingTime ~/ 60;
    int seconds = _remainingTime % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String get _otpValue {
    return _otpControllers.map((controller) => controller.text).join();
  }

  Future<void> _startVoiceInput() async {
    if (_isListening) return;
    
    setState(() {
      _isListening = true;
    });

    try {
      await _speechService.speak('6 अंकों का OTP बोलें', language: _selectedLanguage);
      await Future.delayed(Duration(seconds: 2));
      
      await _speechService.startListening(
        onResult: (recognizedText) {
          // Extract numbers from recognized text
          String numbers = recognizedText.replaceAll(RegExp(r'\D'), '');
          if (numbers.length == 6) {
            _fillOtpFields(numbers);
            _speechService.speak('OTP दर्ज किया गया', language: _selectedLanguage);
          } else {
            _speechService.speak('कृपया 6 अंकों का OTP बोलें', language: _selectedLanguage);
          }
          setState(() {
            _isListening = false;
          });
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

  void _fillOtpFields(String otp) {
    for (int i = 0; i < 6 && i < otp.length; i++) {
      _otpControllers[i].text = otp[i];
    }
    if (otp.length == 6) {
      _focusNodes[5].requestFocus();
    }
  }

  Future<void> _verifyOtp() async {
    final otp = _otpValue;
    if (otp.length != 6) {
      await _speechService.speak('कृपया 6 अंकों का पूरा OTP दर्ज करें', language: _selectedLanguage);
      return;
    }

    try {
      await _speechService.speak('OTP verify हो रहा है...', language: _selectedLanguage);
      await ref.read(authControllerProvider.notifier).verifyOTP(otp);
      
      final authState = ref.read(authControllerProvider);
      if (authState.status == AuthStatus.error) {
        throw Exception(authState.error);
      }
      
      await _speechService.speak('सफलतापूर्वक लॉगिन हो गए हैं', language: _selectedLanguage);
      
      // Navigate to onboarding or home based on profile existence
      context.go('/onboarding');
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('OTP verification failed: ${e.toString()}'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      await _speechService.speak('OTP गलत है। कृपया दोबारा कोशिश करें।', 
                               language: _selectedLanguage);
    }
  }

  Future<void> _resendOtp() async {
    if (_isResending || _remainingTime > 0) return;
    
    setState(() {
      _isResending = true;
    });

    try {
      await _speechService.speak('नया OTP भेजा जा रहा है...', language: _selectedLanguage);
      await ref.read(authControllerProvider.notifier).resendOTP('+91${widget.phoneNumber}');
      
      await _speechService.speak('नया OTP भेजा गया है', language: _selectedLanguage);
      _startTimer();
      
      // Clear OTP fields
      for (var controller in _otpControllers) {
        controller.clear();
      }
      _focusNodes[0].requestFocus();
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to resend OTP: ${e.toString()}'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    } finally {
      setState(() {
        _isResending = false;
      });
    }
  }

  void _onOtpChanged(String value, int index) {
    if (value.isNotEmpty) {
      // Move to next field
      if (index < 5) {
        _focusNodes[index + 1].requestFocus();
      } else {
        // All fields filled, try to verify
        FocusScope.of(context).unfocus();
        if (_otpValue.length == 6) {
          _verifyOtp();
        }
      }
    } else {
      // Move to previous field
      if (index > 0) {
        _focusNodes[index - 1].requestFocus();
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: Text('OTP Verification'),
        backgroundColor: AppTheme.primaryColor,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: 28),
          onPressed: () => context.go('/auth/phone'),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 20),
              
              // Header
              Text(
                'OTP सत्यापन\nOTP Verification',
                style: Theme.of(context).textTheme.headlineLarge,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16),
              
              Text(
                'हमने आपके फोन नंबर पर 6 अंकों का कोड भेजा है\n${widget.phoneNumber}',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 48),
              
              // OTP Input Section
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
                      'OTP दर्ज करें / Enter OTP',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    SizedBox(height: 24),
                    
                    // OTP Input Fields
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(6, (index) {
                        return SizedBox(
                          width: 50,
                          height: 60,
                          child: TextFormField(
                            controller: _otpControllers[index],
                            focusNode: _focusNodes[index],
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleLarge,
                            maxLength: 1,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            decoration: InputDecoration(
                              counterText: '',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: AppTheme.divider, width: 2),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: AppTheme.primaryColor, width: 3),
                              ),
                            ),
                            onChanged: (value) => _onOtpChanged(value, index),
                          ),
                        );
                      }),
                    ),
                    SizedBox(height: 24),
                    
                    // Voice input button
                    OutlinedButton.icon(
                      onPressed: _startVoiceInput,
                      icon: Icon(
                        _isListening ? Icons.mic : Icons.mic_none,
                        color: _isListening ? AppTheme.accentColor : AppTheme.primaryColor,
                      ),
                      label: Text(
                        _isListening ? 'सुन रहे हैं...' : 'Voice से OTP बोलें',
                        style: TextStyle(
                          color: _isListening ? AppTheme.accentColor : AppTheme.primaryColor,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: Size(double.infinity, 48),
                        side: BorderSide(
                          color: _isListening ? AppTheme.accentColor : AppTheme.primaryColor,
                          width: 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 32),
              
              // Verify Button
              ElevatedButton(
                onPressed: authState.status == AuthStatus.loading ? null : _verifyOtp,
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
                          Text('Verify हो रहा है...'),
                        ],
                      )
                    : Text('OTP Verify करें'),
              ),
              
              SizedBox(height: 24),
              
              // Timer and Resend
              if (_remainingTime > 0)
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.warningColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.warningColor.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.timer, color: AppTheme.warningColor),
                      SizedBox(width: 8),
                      Text(
                        'नया OTP $_timerText में मांग सकते हैं',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              else
                OutlinedButton(
                  onPressed: _isResending ? null : _resendOtp,
                  style: SeniorButtonStyles.secondaryLarge.copyWith(
                    minimumSize: MaterialStateProperty.all(Size(double.infinity, 56)),
                  ),
                  child: _isResending
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 12),
                            Text('भेजा जा रहा है...'),
                          ],
                        )
                      : Text('नया OTP भेजें / Resend OTP'),
                ),
              
              Spacer(),
              
              // Help text
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.successColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(Icons.info_outline, color: AppTheme.successColor),
                    SizedBox(height: 8),
                    Text(
                      'OTP प्राप्त नहीं हुआ? SMS messages check करें\nया voice button का उपयोग करें',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}