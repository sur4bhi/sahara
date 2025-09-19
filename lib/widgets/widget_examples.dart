import 'package:flutter/material.dart';
import 'widgets.dart';

/// Example usage of all senior-friendly widgets
/// This file demonstrates how to use the reusable widgets in your screens

class WidgetExamplesScreen extends StatefulWidget {
  @override
  State<WidgetExamplesScreen> createState() => _WidgetExamplesScreenState();
}

class _WidgetExamplesScreenState extends State<WidgetExamplesScreen> {
  final TextEditingController _textController = TextEditingController();
  bool _isListening = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Widget Examples'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Senior Button Examples
            Text(
              'Senior Buttons',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            SizedBox(height: 16),
            
            SeniorButton(
              text: 'Primary Button',
              onPressed: () => _showExampleDialog(),
              voiceText: 'Primary button pressed',
            ),
            SizedBox(height: 12),
            
            SeniorButton(
              text: 'Button with Icon',
              icon: Icons.home,
              onPressed: () => _showSuccessDialog(),
              voiceText: 'Home button pressed',
            ),
            SizedBox(height: 12),
            
            SeniorButton(
              text: 'Loading Button',
              isLoading: true,
              onPressed: null,
            ),
            SizedBox(height: 32),

            // Senior Card Examples
            Text(
              'Senior Cards',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            SizedBox(height: 16),
            
            SeniorCard(
              onTap: () => _showConfirmationDialog(),
              child: Column(
                children: [
                  Icon(Icons.event, size: 40),
                  SizedBox(height: 12),
                  Text(
                    'Event Card',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text('Tap to interact'),
                ],
              ),
            ),

            // Quick Action Cards
            Text(
              'Quick Action Cards',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: QuickActionCard(
                    icon: Icons.people,
                    titleHindi: 'समुदाय',
                    titleEnglish: 'Community',
                    color: Colors.blue,
                    onTap: () => _showLoadingDialog(),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: QuickActionCard(
                    icon: Icons.event,
                    titleHindi: 'कार्यक्रम',
                    titleEnglish: 'Events',
                    color: Colors.green,
                    onTap: () => _showVoiceInputDialog(),
                  ),
                ),
              ],
            ),
            SizedBox(height: 32),

            // Voice Text Field
            Text(
              'Voice Text Field',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            SizedBox(height: 16),
            
            SeniorVoiceTextField(
              controller: _textController,
              labelText: 'Your Name / आपका नाम',
              hintText: 'Enter your name',
              prefixIcon: Icons.person,
              onVoiceResult: (text) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Voice input: $text')),
                );
              },
            ),
            SizedBox(height: 32),

            // List Tiles
            Text(
              'Senior List Tiles',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            SizedBox(height: 16),
            
            SeniorListTile(
              leadingIcon: Icons.settings,
              title: 'Settings',
              subtitle: 'App configuration',
              onTap: () => _showErrorDialog(),
              voiceText: 'Settings option selected',
            ),
            
            SeniorListTile(
              leadingIcon: Icons.help,
              title: 'Help & Support',
              subtitle: 'Get assistance',
              iconColor: Colors.orange,
              onTap: () => _showExampleDialog(),
              voiceText: 'Help section opened',
            ),
            SizedBox(height: 32),

            // Loading and Empty States
            Text(
              'State Widgets',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            SizedBox(height: 16),
            
            SizedBox(
              height: 200,
              child: SeniorEmptyState(
                icon: Icons.event_note,
                title: 'No Events Found',
                message: 'You haven\'t joined any events yet. Start exploring!',
                actionText: 'Browse Events',
                onAction: () => _showSuccessDialog(),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: VoiceAssistantButton(
        onPressed: () {
          setState(() {
            _isListening = !_isListening;
          });
          Future.delayed(Duration(seconds: 3), () {
            setState(() {
              _isListening = false;
            });
          });
        },
        isListening: _isListening,
      ),
    );
  }

  void _showExampleDialog() {
    SeniorDialogs.showError(
      context,
      title: 'Example Error',
      message: 'This is an example error message for demonstration.',
      onRetry: () => print('Retry pressed'),
    );
  }

  void _showSuccessDialog() {
    SeniorDialogs.showSuccess(
      context,
      title: 'Success!',
      message: 'This action was completed successfully.',
      onPressed: () => print('Success acknowledged'),
    );
  }

  void _showConfirmationDialog() async {
    final confirmed = await SeniorDialogs.showConfirmation(
      context,
      title: 'Confirm Action',
      message: 'Are you sure you want to proceed with this action?',
      confirmText: 'Yes, Continue',
      cancelText: 'Cancel',
    );
    
    if (confirmed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Action confirmed!')),
      );
    }
  }

  void _showLoadingDialog() {
    SeniorDialogs.showLoading(
      context,
      message: 'Processing your request...',
    );
    
    // Simulate loading
    Future.delayed(Duration(seconds: 3), () {
      Navigator.of(context).pop(); // Close loading dialog
      _showSuccessDialog();
    });
  }

  void _showVoiceInputDialog() async {
    final result = await SeniorDialogs.showVoiceInput(
      context,
      title: 'Voice Input',
      prompt: 'Please speak your message now',
      listenDuration: 8,
    );
    
    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('You said: $result')),
      );
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }
}

/// Example of using error widget directly in build method
class ErrorExampleScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Error Example')),
      body: SeniorErrorWidget(
        title: 'Connection Error',
        message: 'Unable to connect to the server. Please check your internet connection.',
        onRetry: () {
          // Retry logic here
          print('Retrying connection...');
        },
      ),
    );
  }
}

/// Example of using loading indicator
class LoadingExampleScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Loading Example')),
      body: SeniorLoadingIndicator(
        message: 'Loading your events...',
      ),
    );
  }
}