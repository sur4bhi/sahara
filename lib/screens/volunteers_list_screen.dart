import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/speech_service.dart';
import '../providers/auth_provider.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';

class VolunteersListScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<VolunteersListScreen> createState() => _VolunteersListScreenState();
}

class _VolunteersListScreenState extends ConsumerState<VolunteersListScreen> {
  final SpeechService _speechService = SpeechService();
  String _currentLanguage = 'hindi';
  bool _isEmergency = false;

  // Mock volunteer data
  final List<VolunteerInfo> _volunteers = [
    VolunteerInfo(
      id: '1',
      name: 'Dr. Priya Sharma',
      nameHindi: 'डॉ. प्रिया शर्मा',
      specialization: 'Medical Emergency',
      specializationHindi: 'चिकित्सा आपातकाल',
      phone: '+91-98765-43210',
      whatsapp: '+919876543210',
      available: true,
      rating: 4.8,
      responseTime: '5-10 min',
      icon: Icons.medical_services,
      color: Colors.red,
    ),
    VolunteerInfo(
      id: '2',
      name: 'Rajesh Kumar',
      nameHindi: 'राजेश कुमार',
      specialization: 'General Help',
      specializationHindi: 'सामान्य सहायता',
      phone: '+91-98765-43211',
      whatsapp: '+919876543211',
      available: true,
      rating: 4.5,
      responseTime: '10-15 min',
      icon: Icons.help,
      color: Colors.blue,
    ),
    VolunteerInfo(
      id: '3',
      name: 'Sister Mary',
      nameHindi: 'सिस्टर मैरी',
      specialization: 'Emotional Support',
      specializationHindi: 'भावनात्मक सहारा',
      phone: '+91-98765-43212',
      whatsapp: '+919876543212',
      available: false,
      rating: 4.9,
      responseTime: '15-20 min',
      icon: Icons.favorite,
      color: Colors.pink,
    ),
    VolunteerInfo(
      id: '4',
      name: 'Amit Patel',
      nameHindi: 'अमित पटेल',
      specialization: 'Technical Support',
      specializationHindi: 'तकनीकी सहायता',
      phone: '+91-98765-43213',
      whatsapp: '+919876543213',
      available: true,
      rating: 4.2,
      responseTime: '20-30 min',
      icon: Icons.settings,
      color: Colors.purple,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadUserLanguage();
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
          ? 'सहायता केंद्र में आपका स्वागत है। यहाँ आप तुरंत सहायता प्राप्त कर सकते हैं।'
          : 'Welcome to Help Center. Here you can get immediate assistance.',
      language: _currentLanguage,
    );
  }

  void _declareEmergency() async {
    final confirmed = await SeniorDialogs.showConfirmation(
      context,
      title: _currentLanguage == 'hindi' ? 'आपातकाल!' : 'Emergency!',
      message: _currentLanguage == 'hindi'
          ? 'क्या यह वास्तव में आपातकाल है? हम तुरंत सभी उपलब्ध स्वयंसेवकों को सूचित करेंगे।'
          : 'Is this really an emergency? We will immediately notify all available volunteers.',
      confirmText: _currentLanguage == 'hindi' ? 'हाँ, आपातकाल है' : 'Yes, Emergency',
      cancelText: _currentLanguage == 'hindi' ? 'रद्द करें' : 'Cancel',
      language: _currentLanguage,
    );

    if (confirmed) {
      setState(() {
        _isEmergency = true;
      });
      
      await _speechService.speak(
        _currentLanguage == 'hindi'
            ? 'आपातकाल की सूचना भेजी जा रही है। कृपया शांत रहें।'
            : 'Emergency notification is being sent. Please stay calm.',
        language: _currentLanguage,
      );

      // Simulate emergency notification
      await Future.delayed(Duration(seconds: 2));
      
      SeniorDialogs.showSuccess(
        context,
        title: _currentLanguage == 'hindi' ? 'सूचना भेजी गई' : 'Notification Sent',
        message: _currentLanguage == 'hindi'
            ? 'सभी उपलब्ध स्वयंसेवकों को आपातकाल की सूचना भेजी गई है। जल्द ही कोई आपसे संपर्क करेगा।'
            : 'Emergency notification sent to all available volunteers. Someone will contact you soon.',
        language: _currentLanguage,
      );
    }
  }

  void _callVolunteer(VolunteerInfo volunteer) async {
    final confirmed = await SeniorDialogs.showConfirmation(
      context,
      title: _currentLanguage == 'hindi' ? 'कॉल करें' : 'Make Call',
      message: _currentLanguage == 'hindi'
          ? '${volunteer.nameHindi} को कॉल करना चाहते हैं?'
          : 'Do you want to call ${volunteer.name}?',
      confirmText: _currentLanguage == 'hindi' ? 'हाँ, कॉल करें' : 'Yes, Call',
      cancelText: _currentLanguage == 'hindi' ? 'रद्द करें' : 'Cancel',
      language: _currentLanguage,
    );

    if (confirmed) {
      try {
        final Uri phoneUri = Uri(scheme: 'tel', path: volunteer.phone);
        if (await canLaunchUrl(phoneUri)) {
          await launchUrl(phoneUri);
          _speechService.speak(
            _currentLanguage == 'hindi'
                ? '${volunteer.nameHindi} को कॉल कर रहे हैं।'
                : 'Calling ${volunteer.name}.',
            language: _currentLanguage,
          );
        }
      } catch (e) {
        SeniorDialogs.showError(
          context,
          title: _currentLanguage == 'hindi' ? 'कॉल नहीं हो सका' : 'Cannot Make Call',
          message: _currentLanguage == 'hindi'
              ? 'कॉल करने में समस्या हुई। कृपया व्हाट्सऐप का उपयोग करें।'
              : 'Failed to make call. Please try WhatsApp.',
          language: _currentLanguage,
        );
      }
    }
  }

  void _sendWhatsApp(VolunteerInfo volunteer) async {
    final senior = ref.read(seniorProfileProvider);
    String senderName = senior?.name ?? 'Senior Citizen';
    
    String message = _currentLanguage == 'hindi'
        ? 'नमस्कार, मैं $senderName हूं। मुझे सहायता की आवश्यकता है।'
        : 'Hello, I am $senderName. I need assistance.';
    
    if (_isEmergency) {
      message += _currentLanguage == 'hindi'
          ? ' यह आपातकाल है।'
          : ' This is an emergency.';
    }

    try {
      final String url = 'https://wa.me/${volunteer.whatsapp.replaceAll(RegExp(r'[^0-9]'), '')}?text=${Uri.encodeComponent(message)}';
      final Uri whatsappUri = Uri.parse(url);
      
      if (await canLaunchUrl(whatsappUri)) {
        await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
        _speechService.speak(
          _currentLanguage == 'hindi'
              ? '${volunteer.nameHindi} को व्हाट्सऐप संदेश भेज रहे हैं।'
              : 'Sending WhatsApp message to ${volunteer.name}.',
          language: _currentLanguage,
        );
      }
    } catch (e) {
      SeniorDialogs.showError(
        context,
        title: _currentLanguage == 'hindi' ? 'व्हाट्सऐप नहीं खुला' : 'Cannot Open WhatsApp',
        message: _currentLanguage == 'hindi'
            ? 'व्हाट्सऐप खोलने में समस्या हुई।'
            : 'Failed to open WhatsApp.',
        language: _currentLanguage,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final availableVolunteers = _volunteers.where((v) => v.available).toList();
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentLanguage == 'hindi' ? 'सहायता केंद्र' : 'Help Center',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_isEmergency)
            Container(
              margin: EdgeInsets.all(8),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.emergency, size: 16),
                  SizedBox(width: 4),
                  Text(
                    _currentLanguage == 'hindi' ? 'आपातकाल' : 'EMERGENCY',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Emergency Button
            SeniorCard(
              backgroundColor: Colors.red.withOpacity(0.1),
              child: Column(
                children: [
                  Icon(
                    Icons.emergency,
                    size: 60,
                    color: Colors.red,
                  ),
                  SizedBox(height: 16),
                  Text(
                    _currentLanguage == 'hindi' ? 'आपातकाल' : 'Emergency',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    _currentLanguage == 'hindi'
                        ? 'तुरंत सहायता के लिए यहाँ दबाएं'
                        : 'Press here for immediate help',
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16),
                  SeniorButton(
                    text: _currentLanguage == 'hindi' ? 'आपातकालीन सहायता' : 'Emergency Help',
                    icon: Icons.emergency,
                    onPressed: _declareEmergency,
                    backgroundColor: Colors.red,
                    voiceText: _currentLanguage == 'hindi'
                        ? 'आपातकालीन सहायता के लिए दबाएं'
                        : 'Press for emergency help',
                    language: _currentLanguage,
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),

            // Available Volunteers Section
            Row(
              children: [
                Icon(Icons.volunteer_activism, color: Colors.orange, size: 28),
                SizedBox(width: 12),
                Text(
                  _currentLanguage == 'hindi' 
                      ? 'उपलब्ध स्वयंसेवक (${availableVolunteers.length})'
                      : 'Available Volunteers (${availableVolunteers.length})',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),

            if (availableVolunteers.isEmpty)
              SeniorEmptyState(
                icon: Icons.volunteer_activism,
                title: _currentLanguage == 'hindi' ? 'कोई स्वयंसेवक उपलब्ध नहीं' : 'No Volunteers Available',
                message: _currentLanguage == 'hindi'
                    ? 'अभी कोई स्वयंसेवक ऑनलाइन नहीं है। कृपया बाद में कोशिश करें।'
                    : 'No volunteers are online right now. Please try again later.',
                iconColor: Colors.orange,
              )
            else
              ...availableVolunteers.map((volunteer) => VolunteerCard(
                volunteer: volunteer,
                language: _currentLanguage,
                isEmergency: _isEmergency,
                onCall: () => _callVolunteer(volunteer),
                onWhatsApp: () => _sendWhatsApp(volunteer),
              )).toList(),
            
            SizedBox(height: 24),
            
            // All Volunteers Section
            Text(
              _currentLanguage == 'hindi' ? 'सभी स्वयंसेवक' : 'All Volunteers',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 16),

            ..._volunteers.map((volunteer) => VolunteerCard(
              volunteer: volunteer,
              language: _currentLanguage,
              isEmergency: _isEmergency,
              onCall: volunteer.available ? () => _callVolunteer(volunteer) : null,
              onWhatsApp: volunteer.available ? () => _sendWhatsApp(volunteer) : null,
            )).toList(),

            SizedBox(height: 100),
          ],
        ),
      ),
      floatingActionButton: VoiceAssistantButton(
        onPressed: () async {
          final result = await SeniorDialogs.showVoiceInput(
            context,
            title: _currentLanguage == 'hindi' ? 'वॉइस कमांड' : 'Voice Command',
            prompt: _currentLanguage == 'hindi'
                ? 'आपको किस प्रकार की सहायता चाहिए? आपातकाल, डॉक्टर, या सामान्य सहायता?'
                : 'What kind of help do you need? Emergency, doctor, or general help?',
            language: _currentLanguage,
          );

          if (result != null) {
            String command = result.toLowerCase();
            if (command.contains('emergency') || command.contains('आपातकाल')) {
              _declareEmergency();
            } else if (command.contains('doctor') || command.contains('डॉक्टर')) {
              final doctor = _volunteers.firstWhere((v) => v.specialization.contains('Medical'));
              if (doctor.available) {
                _callVolunteer(doctor);
              }
            }
          }
        },
        language: _currentLanguage,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

class VolunteerInfo {
  final String id;
  final String name;
  final String nameHindi;
  final String specialization;
  final String specializationHindi;
  final String phone;
  final String whatsapp;
  final bool available;
  final double rating;
  final String responseTime;
  final IconData icon;
  final Color color;

  VolunteerInfo({
    required this.id,
    required this.name,
    required this.nameHindi,
    required this.specialization,
    required this.specializationHindi,
    required this.phone,
    required this.whatsapp,
    required this.available,
    required this.rating,
    required this.responseTime,
    required this.icon,
    required this.color,
  });
}

class VolunteerCard extends StatelessWidget {
  final VolunteerInfo volunteer;
  final String language;
  final bool isEmergency;
  final VoidCallback? onCall;
  final VoidCallback? onWhatsApp;

  const VolunteerCard({
    Key? key,
    required this.volunteer,
    required this.language,
    required this.isEmergency,
    this.onCall,
    this.onWhatsApp,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SeniorCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: volunteer.color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  volunteer.icon,
                  size: 30,
                  color: volunteer.color,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            language == 'hindi' ? volunteer.nameHindi : volunteer.name,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: volunteer.available ? Colors.green : Colors.grey,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            volunteer.available 
                                ? (language == 'hindi' ? 'उपलब्ध' : 'Available')
                                : (language == 'hindi' ? 'व्यस्त' : 'Busy'),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Text(
                      language == 'hindi' ? volunteer.specializationHindi : volunteer.specialization,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: volunteer.color,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.star, size: 16, color: Colors.amber),
                        SizedBox(width: 4),
                        Text(
                          volunteer.rating.toString(),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        SizedBox(width: 16),
                        Icon(Icons.access_time, size: 16, color: AppTheme.textSecondary),
                        SizedBox(width: 4),
                        Text(
                          volunteer.responseTime,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SeniorButton(
                  text: language == 'hindi' ? 'कॉल करें' : 'Call',
                  icon: Icons.phone,
                  onPressed: onCall,
                  backgroundColor: volunteer.available ? Colors.green : Colors.grey,
                  voiceText: language == 'hindi' 
                      ? '${volunteer.nameHindi} को कॉल करने के लिए दबाएं'
                      : 'Press to call ${volunteer.name}',
                  language: language,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: SeniorButton(
                  text: language == 'hindi' ? 'व्हाट्सऐप' : 'WhatsApp',
                  icon: Icons.chat,
                  onPressed: onWhatsApp,
                  backgroundColor: volunteer.available ? Colors.green.shade600 : Colors.grey,
                  voiceText: language == 'hindi' 
                      ? '${volunteer.nameHindi} को व्हाट्सऐप करने के लिए दबाएं'
                      : 'Press to WhatsApp ${volunteer.name}',
                  language: language,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
