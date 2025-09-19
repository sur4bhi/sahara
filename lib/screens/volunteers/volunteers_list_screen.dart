import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../utils/theme.dart';
import '../../services/speech_service.dart';

class VolunteersListScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<VolunteersListScreen> createState() => _VolunteersListScreenState();
}

class _VolunteersListScreenState extends ConsumerState<VolunteersListScreen> {
  final SpeechService _speechService = SpeechService();

  @override
  void initState() {
    super.initState();
    _speechService.speak('स्वयंसेवक सूची पृष्ठ', language: 'hindi');
  }

  Future<void> _callEmergency() async {
    const emergencyNumber = 'tel:102'; // Elder helpline in India
    if (await canLaunchUrl(Uri.parse(emergencyNumber))) {
      await launchUrl(Uri.parse(emergencyNumber));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to make emergency call'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('स्वयंसेवक / Volunteers'),
        backgroundColor: AppTheme.primaryColor,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: 28),
          onPressed: () => context.go('/home'),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.support_agent, size: 80, color: AppTheme.accentColor),
            SizedBox(height: 24),
            Text(
              'Volunteers List Screen',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16),
            Text(
              'This screen will show available volunteers\nand allow calling them for help.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _callEmergency,
              icon: Icon(Icons.emergency, color: Colors.white),
              label: Text('Emergency Call (102)'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorColor,
                minimumSize: Size(200, 56),
              ),
            ),
          ],
        ),
      ),
    );
  }
}