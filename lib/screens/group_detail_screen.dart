import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/group.dart';
import '../services/speech_service.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';

class GroupDetailScreen extends ConsumerStatefulWidget {
  final Group group;

  const GroupDetailScreen({Key? key, required this.group}) : super(key: key);

  @override
  ConsumerState<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends ConsumerState<GroupDetailScreen> {
  final SpeechService _speechService = SpeechService();
  String _currentLanguage = 'hindi';

  @override
  void initState() {
    super.initState();
    _speakWelcomeMessage();
  }

  void _speakWelcomeMessage() async {
    await _speechService.speak(
      '${widget.group.name} समूह का विवरण',
      language: _currentLanguage,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.group.name,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            SeniorCard(
              child: SeniorEmptyState(
                icon: Icons.construction,
                title: _currentLanguage == 'hindi' ? 'जल्द आ रहा है' : 'Coming Soon',
                message: _currentLanguage == 'hindi'
                    ? 'समूह विवरण पेज जल्द ही उपलब्ध होगा।'
                    : 'Group details page will be available soon.',
                iconColor: Colors.blue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}